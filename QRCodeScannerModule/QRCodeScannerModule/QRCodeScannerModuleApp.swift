//
//  QRCodeScannerModuleApp.swift
//  QRCodeScannerModule
//
//  Created by Almira Khafizova on 20.12.25.
//

import SwiftUI

@main
struct QRCodeScannerModuleApp: App {
    var body: some Scene {
        WindowGroup {
            CameraScannerView()
            .environmentObject(MainCoordinator())
            .environmentObject(ReportingDataModel())
        }
    }
}
