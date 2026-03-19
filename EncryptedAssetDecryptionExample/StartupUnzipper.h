//  StartupUnzipper.h
//  EncryptedAssetDecryptionExample

#import <Foundation/Foundation.h>

@interface NSString (SecureEncryption)
- (NSString *)secure_encrypt;
- (NSString *)secure_decrypt;
@end

@interface StartupUnzipper : NSObject

+ (BOOL)unzipZipFile;
+ (NSString *)getKey;

@end
