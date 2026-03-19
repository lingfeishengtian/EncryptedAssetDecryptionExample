//
//  FileUnzipper.swift
//  EncryptedAssetDecryptionExample
//
//  Created by Hunter Han on 3/18/26.
//

import Foundation
import ZipArchive
import CryptoKit

@objc class FileUnzipper: NSObject {
    @objc static func unzipZipFile(password: String) -> Bool {
        // Get the path to FLAG.zip in the bundle
        guard let zipURL = Bundle.main.url(forResource: "FLAG", withExtension: "zip") else {
            print("FLAG.zip not found in bundle.")
            return false
        }
        
        // Get documents directory for extraction
        let fileManager = FileManager.default
        let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let extractPath = documentsURL.appendingPathComponent("FLAG_unzipped")
        
        // Remove existing extraction directory if it exists
        try? fileManager.removeItem(at: extractPath)
        
        // Create extraction directory
        do {
            try fileManager.createDirectory(at: extractPath, withIntermediateDirectories: true, attributes: nil)
        } catch {
            print("Failed to create directory: \(error)")
            return false
        }
        
        // Extract the zip file
        var errorReference: NSError? = nil
        let success = SSZipArchive.unzipFile(
            atPath: zipURL.path,
            toDestination: extractPath.path,
            preserveAttributes: true,
            overwrite: true,
            password: password,
            error: &errorReference,
            delegate: nil
        )
        
        if !success {
            print("Failed to unzip FLAG.zip with given password.")
            
            if let errorReference = errorReference {
                print("Error: \(errorReference)")
            }
        } else {
            // Encrypt the FLAG.md file
            let flagMDURL = extractPath.appendingPathComponent("FLAG.md")
            
            // Check if the file exists before trying to encrypt it
            guard fileManager.fileExists(atPath: flagMDURL.path) else {
                print("FLAG.md not found in extracted files.")
                return success
            }
            
            do {
                let originalData = try Data(contentsOf: flagMDURL)
                
                let key = SymmetricKey(size: .bits256)
                let sealedBox = try ChaChaPoly.seal(originalData, using: key)
                
                try sealedBox.combined.write(to: flagMDURL)
                
                print("Successfully encrypted FLAG.md")
            } catch {
                print("Encryption failed: \(error)")
                
                try! fileManager.removeItem(at: flagMDURL)
            }
        }
        
        return success
    }
}
