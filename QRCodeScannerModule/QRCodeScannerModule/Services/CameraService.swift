//
//  CameraService.swift
//  QRCodeScannerModule
//
//  Created by Almira Khafizova on 20.12.25.
//

import AVFoundation
import SwiftUI

final class CameraService {
  var onSessionStarted: (() -> Void)?
  var session: AVCaptureSession = .init()
  private var qrOutput: AVCaptureMetadataOutput = .init()
  private var qrDelegate: QRScannerDelegate
  private var currentDevice: AVCaptureDevice?
  
  var onError: ((String) -> Void)?
  var onDetectingCodeChanged: ((Bool) -> Void)?
  var onScannedCodeChanged: ((String) -> Void)?
  
  init(delegate: QRScannerDelegate) {
    self.qrDelegate = delegate
  }
  
  func setupCamera() {
    Logger.console.info("Setting up camera...")
    
    let discoverySession = AVCaptureDevice.DiscoverySession(
      deviceTypes: [.builtInWideAngleCamera, .builtInDualCamera, .builtInTripleCamera],
      mediaType: .video,
      position: .back
    )
    
    let devices = discoverySession.devices
    Logger.console.info("Found devices: \(devices)")
    
    guard let device = devices.first else {
      Logger.console.error("❌ No camera devices available!")
      return
    }
    self.currentDevice = device
    
    do {
      let input = try AVCaptureDeviceInput(device: device)
      
      session.beginConfiguration()
      
      if session.canAddInput(input) {
        session.addInput(input)
        Logger.console.info("✅ Input added successfully")
      } else {
        Logger.console.error("❌ Failed to add input")
      }
      
      if session.canAddOutput(qrOutput) {
        session.addOutput(qrOutput)
      } else {
        Logger.console.error("❌ Failed to add output")
      }
      
      qrOutput.metadataObjectTypes = qrOutput.availableMetadataObjectTypes
      qrOutput.setMetadataObjectsDelegate(qrDelegate, queue: .main)
      
      session.commitConfiguration()
      Logger.console.info("✅ Session configured successfully!")
      
      DispatchQueue.global(qos: .userInitiated).async {
        self.session.startRunning()
        
        DispatchQueue.main.async {
          Logger.console.info("Session running: \(self.session.isRunning)")
          self.onSessionStarted?()
        }
      }
    } catch {
      Logger.console.error("❌ Unexpected error: \(error)")
    }
  }
  
  func checkCameraPermission(completion: @escaping (Bool) -> Void) {
    
    let status = AVCaptureDevice.authorizationStatus(for: .video)
    Logger.console.info("Camera permission status: \(status.rawValue)")
    
    switch status {
    case .authorized:
      setupCamera()
      completion(true)
    case .notDetermined:
      AVCaptureDevice.requestAccess(for: .video) { granted in
        DispatchQueue.main.async {
          if granted {
            Logger.console.info("✅ Camera access granted")
            self.setupCamera()
          } else {
            Logger.console.error("❌ Camera access denied")
          }
          completion(granted)
        }
      }
    case .restricted, .denied:
      completion(false)
    default:
      completion(false)
    }
  }
  
  func openAppSettings() {
    if let url = URL(string: UIApplication.openSettingsURLString) {
      UIApplication.shared.open(url)
    }
  }
  
  func toggleTorch() {
    guard let device = currentDevice ?? AVCaptureDevice.default(for: .video),
          device.hasTorch else {
      Logger.console.error("❌ Torch is not available")
      return
    }
    currentDevice = device
    do {
      try device.lockForConfiguration()
      device.torchMode = device.torchMode == .on ? .off : .on
      device.unlockForConfiguration()
      Logger.console.info("Torch toggled to \(device.torchMode == .on ? "ON" : "OFF")")
    } catch {
      Logger.console.error("❌ Failed to toggle torch: \(error)")
    }
  }
}
