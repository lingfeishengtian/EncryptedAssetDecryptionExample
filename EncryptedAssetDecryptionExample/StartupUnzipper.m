//  StartupUnzipper.m
//  EncryptedAssetDecryptionExample

#import "StartupUnzipper.h"
#import "EncryptedAssetDecryptionExample-Swift.h" // Bridging header for Swift
#import "ZipArchive.h"

// Constant shift value for Caesar cipher
static const NSInteger kCaesarCipherShift = 70;
static const NSString* obfuscated_00  = @"w\x7F{z{zz|§v§§y«v~~}~~¨{¬xª}~{§z¬xyz{¨ª";
static const NSString* obfuscated_01 = @"vwzwx";
static const NSString* obfuscated_02 = @"ªv{\x7Fz{}~y«ª¬w\x7F¬¨«\x7F§«w©";

NSString *mutate_string(NSString *inputString, BOOL encrypt) {
    if (!inputString || inputString.length == 0) {
        return @"";
    }
    
    NSMutableString *resultString = [[NSMutableString alloc] init];
    NSInteger shiftValue = encrypt ? kCaesarCipherShift : -kCaesarCipherShift;
    
    for (NSUInteger i = 0; i < [inputString length]; i++) {
        unichar character = [inputString characterAtIndex:i];
        // Apply Caesar cipher with constant shift
        unichar shiftedChar = character + shiftValue;
        [resultString appendFormat:@"%C", shiftedChar];
    }
    
    return resultString;
}

@implementation NSString (SecureEncryption)

- (NSString *)secure_encrypt {
    return mutate_string(self, YES);
}

- (NSString *)secure_decrypt {
    return mutate_string(self, NO);
}

@end

@implementation StartupUnzipper

+ (NSString *)getKey {
    NSString *key = [NSString stringWithFormat:@"%@%@%@", obfuscated_00, obfuscated_01, obfuscated_02];
    return key;
}

+ (BOOL)unzipZipFile {
    NSString *password_encrypted = [self getKey];
    NSString *password = [password_encrypted secure_decrypt];
    
    return [FileUnzipper unzipZipFileWithPassword:password];
}

@end

