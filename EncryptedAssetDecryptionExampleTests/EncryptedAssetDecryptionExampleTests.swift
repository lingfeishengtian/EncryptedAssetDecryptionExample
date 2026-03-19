//
//  EncryptedAssetDecryptionExampleTests.swift
//  EncryptedAssetDecryptionExampleTests
//
//  Created by Hunter Han on 3/17/26.
//

import Testing
@testable import EncryptedAssetDecryptionExample

struct EncryptedAssetDecryptionExampleTests {
    @Test func testSecureEncryption() async throws {
        // Test basic encryption and decryption
        let originalText = "19545446a0aa3e088788b5f2d785a4f2345bd01412d05945783edf19fbe9ae1c"
//        let encryptedText = "y}|}||~©x©©{­x\u{7F}ª}®z¬\u{7F}}©|®z{|}ª¬xy|yz¬x}|}\u{7F}{­¬®y®ª­©­y«"
        
        let encrypted = originalText.secure_encrypt()
        let decrypted = encrypted?.secure_decrypt()
        
        print(encrypted)
        
//        #expect(encrypted == encryptedText, "Encrypted text should match expected")
        #expect(decrypted == originalText, "Decrypted text should match original")
    }

    @Test func testSecureEncryptionWithUnicode() async throws {
        // Test with Unicode characters
        let originalText = "Hello 世界 🌍 123"
        let encrypted = originalText.secure_encrypt()
        let decrypted = encrypted?.secure_decrypt()
        
        #expect(decrypted == originalText, "Decrypted Unicode text should match original")
    }

    @Test func testSecureEncryptionEmptyString() async throws {
        // Test with empty string
        let originalText = ""
        let encrypted = originalText.secure_encrypt()
        let decrypted = encrypted?.secure_decrypt()
        
        #expect(decrypted == originalText, "Decrypted empty string should match original")
    }

    @Test func testSecureEncryptionConsistency() async throws {
        // Test that encrypting the same string gives the same result
        let originalText = "Test String"
        let encrypted1 = originalText.secure_encrypt()
        let encrypted2 = originalText.secure_encrypt()
        
        #expect(encrypted1 == encrypted2, "Encrypting same string should give same result")
    }

    @Test func testSecureEncryptionLengthBasedShift() async throws {
        // Test that different length strings produce different encryptions
        let text1 = "Hi"
        let text2 = "Hello"
        
        let encrypted1 = text1.secure_encrypt()
        let encrypted2 = text2.secure_encrypt()
        
        // They should be different since they have different shift values (length 2 vs 5)
        #expect(encrypted1 != encrypted2, "Different length strings should produce different encryptions")
    }
}
