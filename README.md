# iOS App With Encrypted Asset

This is a playground iOS app for educational purposes demonstrating extracting encrypted assets from an iOS app bundle with the obfuscated encryption key.

## Introduction to iOS Reverse Engineering and App Bundling

iOS apps are distributed as IPA (iOS App Store Package) files, which are essentially ZIP archives containing the app's binary and resources. When an app is built, Xcode compiles the source code into a Mach-O executable and bundles it with assets (images, storyboards, configuration files, etc.) and metadata (Info.plist) into a structured directory called an app bundle. The typical structure of an iOS app bundle includes:

- **Payload/**: Contains the actual `.app` directory with the executable and resources.
- **.app directory**: The main folder for the app, containing:
  - The Mach-O binary (the compiled executable)
  - Resource files (images, sounds, etc.)
  - Frameworks and dynamic libraries
  - Info.plist (metadata about the app)
  - Code signature and provisioning profile

This mini-writeup will focus on encrypted assets inside the app bundle, which are often used to protect sensitive data or intellectual property. We will be exploring how to identify and extract these encrypted assets for analysis.

## IPA Decryption

The first step to reverse engineering an iOS app is to actually obtain the decrypted IPA file. When an app is downloaded from the App Store, it is encrypted using Apple's FairPlay DRM with a key stored in the secure enclave (SEP). This means that the IPA file you get from the App Store cannot be directly analyzed or extracted for its contents. To access the contents of the app bundle, you need to decrypt the IPA file.

With a handy dandy jailbroken iOS device, you can use tools like `TrollDecrypt` or `frida-ios-dump` to dump the decrypted IPA from the device. These tools work by hooking into the app's process and extracting the decrypted binary and resources while the app is running (since the decryption happens in memory).

There are a million guides on how to use these tools, so I won't go into the details here. The key takeaway is that you need to have a decrypted IPA file to proceed with reverse engineering the app's assets. Once you have the decrypted IPA, you can unzip it to access the app bundle and its contents for further analysis.

## Objective-C Runtime and Swift Swizzling

### Objective-C Runtime

The Objective-C runtime is the system that makes Objective-C work. It allows programs to inspect and change classes, methods, and properties while the app is running. This means you can look up or even add new methods to classes on the fly, which is very powerful for reverse engineering and debugging.

One of the most important functions in the Objective-C runtime is `objc_msgSend`. This function is used to call methods on objects. When you write `[object doSomething]` in Objective-C, it actually gets translated to a call to `objc_msgSend(object, @selector(doSomething))`.

### Swift Swizzling

"Swizzling" is a technique where you swap one method's implementation with another at runtime. In Objective-C, this is common and easy because of the dynamic runtime. In Swift, it's trickier but still possible for classes that inherit from Objective-C (like most UIKit classes). Swizzling is often used to change how a method behaves without changing the original source code.

**Example:**

- You could swizzle a method so that every time a button is tapped, your custom code runs instead of (or in addition to) the original code.

#### Example: Swift Method Swizzling

Here is a simple example of swizzling the `viewDidAppear(_:)` method in a `UIViewController` subclass:

```swift
import UIKit
import ObjectiveC

extension UIViewController {
 static let swizzleViewDidAppear: Void = {
  let originalSelector = #selector(viewDidAppear(_:))
  let swizzledSelector = #selector(swizzled_viewDidAppear(_:))

  guard let originalMethod = class_getInstanceMethod(UIViewController.self, originalSelector),
     let swizzledMethod = class_getInstanceMethod(UIViewController.self, swizzledSelector) else { return }

  method_exchangeImplementations(originalMethod, swizzledMethod)
 }()

 @objc func swizzled_viewDidAppear(_ animated: Bool) {
  // Custom code runs here
  print("View did appear swizzled!")
  // Call the original implementation
  swizzled_viewDidAppear(animated)
 }
}
```

This swaps the original `viewDidAppear(_:)` with your custom version, letting your run code whenever any view controller appears.

## Decompilation

In this repository is source code for a simple iOS app that has an encrypted asset. The encryption key is obfuscated in the binary, and the app uses Swift and Objective-C runtime features to load and decrypt the asset at runtime. The goal of this project is to demonstrate how to reverse engineer such an app, extract the encrypted asset, and understand the techniques used for obfuscation and encryption.

*If you're looking to attempt this yourself, try to not look at the source code beforehand.*

I'm personally using Binary Ninja, although use whatever tool you fancy. Some tools like Ghidra will have more trouble recovering function names and types (more explanation on this later).

After taking the binary file into Binary Ninja, we immediately can differenciate what functions are Swift and which are Objective-C. The Swift functions will have their names mangled, while the Objective-C functions will have their names intact (unless they were obfuscated). This is because Swift uses name mangling to encode additional information about the function's parameters and return type, while Objective-C does not.

![Binary Ninja Function List](Assets/Symbols.png)

There are many ways you can find the function that does the decryption, I ended up finding the SSZipArchive function being referenced called `+[SSZipArchive unzipFileAtPath:toDestination:preserveAttributes:overwrite:password:error:delegate:]`.

![SSZipArchive Function Reference](Assets/UnzipWithPasswordReference.png)

Going up the reference tree, we end up finding the line:

```c
char result = +[_TtC31EncryptedAssetDe...leUnzipper unzipZipFileWithPassword:](self: &cls__TtC31EncryptedAssetDecryptionExample12FileUnzipper, sel: "unzipZipFileWithPassword:", unzipZipFileWithPassword: _objc_claimAutoreleasedReturnValue(obj: -[NSString (SecureEncryption) secure_decrypt](self: _objc_claimAutoreleasedReturnValue(obj: +[StartupUnzipper getKey](self, sel: "getKey")), sel: "secure_decrypt")))
```

You can see a very suspicious call to `+[StartupUnzipper getKey]` which is then passed to `-[NSString (SecureEncryption) secure_decrypt]`. This is a strong indication that the encryption key is being retrieved and decrypted at runtime, which is a common technique for obfuscating sensitive information in an app.

When we take a look at `getKey`:

![GetKey Function](Assets/getKey.png)

We see three strings being loaded, and then passed to `objc_msgSend` with the selector `stsringWithFormat:`. Essentially, it just concatenates the three strings together to form the encryption key.

These strings are `cfstr` types. This means they, internally, are `CFString` types. `CFString` is a Core Foundation type that represents strings in C. They are stored in the `__cfstring` section of the binary. 

![CFString Section](Assets/cfstr.png)

Take note of the flags, some strings are UTF16 and some are UTF8. This is a deliberate decision by the compiler to save space in the binary, since UTF16 strings take up more space than UTF8 strings. The compiler will choose the encoding based on the characters in the string.

![String Literals Section](Assets/stringLiterals.png)

Following the references, we see the UTF16 strings referenced as `ustring` with UTF8 strings referenced as `cstring`. AKA: Unicode string and C string, respectively.

Note them down. See lines 1 to 3 in [decryptor.py](decryptor.py).

Going back to the `unzipZipFile` function, another function is being called: `-[NSString (SecureEncryption) secure_decrypt]`. This is a category on `NSString` that adds a new method called `secure_decrypt`. This method is likely where the actual decryption logic is implemented.

![Analyzed Decryption Algorithm](Assets/analyzedDecryptAlgorithm.png)

With the correct function naming and variable names, we can see that the function takes in the obfuscated key, and performs some operations on it to produce the decrypted key. Looking closer, it's just a ceasar cipher with a shift of 0x46 (70 in decimal). Each character in the string is shifted back by 70 to produce the original key. This is a very simple obfuscation technique, but it serves the purpose of hiding the key from casual inspection of the binary.

We can reimplement this decryption logic [in Python](decryptor.py) to retrieve the original encryption key, which can then be used to decrypt the encrypted asset in the app bundle.

## Objective-C Functions: Une ruse fonctionnelle

At compile time, most Objective-C method calls are not hard-linked like in C/C++. Instead, they are dispatched at runtime through objc_msgSend.

This means that a call like:

```objc
[result doSomething];
```

becomes:

```c
objc_msgSend(result, @selector(doSomething));
```

### Why This Matters for Reverse Engineering

From a reverse engineering perspective, this creates two key challenges:

- Loss of direct call graph clarity
- Instead of explicit function calls, you see generic objc_msgSend calls with selectors as arguments. This makes it harder to statically trace execution flow.

Selectors are indirect identifiers. The real “function name” becomes the selector string ("doSomething"), which may or may not be easily visible depending on stripping or obfuscation.

Furthemore, these resolution to these selectors don't have to appear in the binary at all if the app is using dynamic features to construct selectors at runtime (e.g., using NSSelectorFromString). It could also be linked from a dynamic library (`Frameworks` folder), making it even more opaque.

If anything, you can say Objective-C functions are a ruse to actual functions.

## Swift Mangling in a Compiled Binary: Technical Details

Unlike Objective-C, Swift is largely statically dispatched and strongly typed. To support this, Swift encodes extensive type and scope information directly into symbol names through name mangling.

This is why Swift functions look like this in a disassembler:

`_TtC31EncryptedAssetDecryptionExample12FileUnzipper`

At first glance, this looks unreadable—but it’s actually structured.

### Anatomy of a Mangled Swift Symbol

Take:

`_TtC31EncryptedAssetDecryptionExample12FileUnzipper`

This breaks down into:

- _TtC → Swift class symbol
- 31 → length of module name
- EncryptedAssetDecryptionExample → module name
- 12 → length of class name
- FileUnzipper → class name

Swift encodes:

- Module names
- Class names
- Function names
- Parameter types
- Return types
- All into a single symbol.

#### Why Swift Uses Mangling

- Function overloading
- Multiple functions with the same name but different signatures
- Strong typing
- Type information must be preserved at the symbol level
- Namespaces (modules)
- Prevent symbol collisions across libraries