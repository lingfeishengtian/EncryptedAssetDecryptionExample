//
//  EncryptedAssetDecryptionExampleApp.swift
//  EncryptedAssetDecryptionExample
//
//  Created by Hunter Han on 3/17/26.
//

import Foundation
import SwiftUI

@main
struct EncryptedAssetDecryptionExampleApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    StartupUnzipper.unzipZipFile()
                }
        }
    }
}
