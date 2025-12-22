//
//  ScannerViewModel.swift
//  QRCodeScannerModule
//
//  Created by Almira Khafizova on 20.12.25.
//

import SwiftUI
import AVFoundation
import PhotosUI
import Vision

class ScannerViewModel: ObservableObject {
  @Published var scanFailed = false
  @Published var parsedData: (date: String, sum: String)?
  
  @Published var scannedCode: String?
  @Published var isPhotoLibraryAuthorized = false
  @Published var shouldShowPermissionAlert = false
  @Published var isScanning = false
  
  @Published var errorMessage: String = ""
  @Published var showError = false
  @Published var isDetectingCode = false
  
  @AppStorage("isCameraAuthorized") var isCameraAuthorized = false
  
  let qrDelegate = QRScannerDelegate()
  private var cameraService: CameraService
  
  var session: AVCaptureSession {
    cameraService.session
  }
  
  init() {
    cameraService = CameraService(delegate: qrDelegate)
    
    qrDelegate.onDetectingCodeChanged = { [weak self] isDetecting in
      self?.isDetectingCode = isDetecting
    }
    
    self.qrDelegate.onScannedCodeChanged = { [weak self] code in
      self?.handleScannedCode(code)
    }
    
    cameraService.onSessionStarted = { [weak self] in
      DispatchQueue.main.async {
        self?.activateScannerAnimation()
      }
    }
  }
  
  func activateScannerAnimation() {
    DispatchQueue.main.async {
      self.isScanning.toggle()
    }
  }
  
  func presentError(_ message: String) {
    errorMessage = message
    showError.toggle()
  }
  
  func checkAndSetupCameraIfNeeded(completion: ((Bool) -> Void)? = nil) {
    cameraService.checkCameraPermission { [weak self] granted in
      DispatchQueue.main.async {
        self?.isCameraAuthorized = granted
        if granted {
          self?.cameraService.setupCamera()
        } else {
          self?.shouldShowPermissionAlert = true
        }
        completion?(granted)
      }
    }
  }
  func openAppSettings() {
    cameraService.openAppSettings()
  }
  
  func checkPhotoLibraryPermission() {
    let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
    
    switch status {
    case .notDetermined:
      PHPhotoLibrary.requestAuthorization { [weak self] newStatus in
        DispatchQueue.main.async {
          if newStatus == .authorized {
            self?.isPhotoLibraryAuthorized = true
          } else {
            self?.shouldShowPermissionAlert = true
          }
        }
      }
    case .denied, .restricted:
      DispatchQueue.main.async {
        self.isPhotoLibraryAuthorized = false
        self.shouldShowPermissionAlert = true
      }
    case .authorized:
      DispatchQueue.main.async {
        self.isPhotoLibraryAuthorized = true
      }
    case .limited:
      // Для ситуации с ограниченным доступом
      DispatchQueue.main.async {
        self.isPhotoLibraryAuthorized = true
      }
      
    @unknown default:
      DispatchQueue.main.async {
        self.shouldShowPermissionAlert = true
      }
    }
  }
  func processSelectedImage(_ image: UIImage) {
    DispatchQueue.main.async {
      self.isScanning = true
    }
    QRCodeExtractor.extractQRCode(from: image) { [weak self] code in
      DispatchQueue.main.async {
        self?.handleExtractedCode(code)
      }
    }
  }
  
  func processFile(at url: URL) {
    Task(priority: .userInitiated) { [weak self] in
      guard let self = self else { return }
      let code = await QRCodeExtractor.extractQRCode(from: url)
      await MainActor.run {
        self.handleExtractedCode(code)
      }
    }
  }
  
  private func handleExtractedCode(_ code: String?) {
    if let code = code {
      handleScannedCode(code)
    } else {
      scanFailed = true
      isScanning = false
    }
  }
  
  func handleScannedCode(_ code: String) {
    Logger.console.info("Scanned code: \(code)")
    self.scannedCode = code
    
    let (date, sum) = parseScannedCode(code)
    Logger.console.info("Date: \(date ?? "Not defined"), Sum: \(sum ?? "Not defined")")
    
    if let date = date, !date.isEmpty,
       let sum = sum, !sum.isEmpty {
      Logger.console.info("A valid code has been detected, and we are stopping the scan.")
      DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
        withAnimation {
          self.isScanning = false
        }
        self.scanFailed = false
        self.parsedData = (date, sum)
      }
    } else {
      Logger.console.error("The date or amount could not be parsed — they are nil or empty.")
      self.scanFailed = true
      self.isScanning = false
    }
  }
  
  func parseScannedCode(_ code: String) -> (date: String?, sum: String?) {
    guard !code.starts(with: "http") else {
      Logger.console.info("This is the link, skip the parsing...: \(code)")
      return (nil, nil)
    }
    // Example: t=20240330T1530&s=352.00&fn=123456...
    let components = code.components(separatedBy: "&")
    var result: [String: String] = [:]
    
    for component in components {
      let pair = component.components(separatedBy: "=")
      if pair.count == 2 {
        result[pair[0]] = pair[1]
      }
    }
    let rawDate = result["t"] ?? ""
    let sum = result["s"]
    
    if rawDate.isEmpty || sum == nil {
      Logger.console.error("Couldn't extract data from the code: \(code)")
      return (nil, nil)
    }
    let formattedDate = parseFormattedDate(from: rawDate)
    return (formattedDate, sum)
  }
  
  func parseFormattedDate(from rawDate: String) -> String? {
    guard rawDate.count >= 8 else {
      Logger.console.error("The date is too short: \(rawDate)")
      return nil
    }
    
    let datePart = String(rawDate.prefix(8))
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyyMMdd"
    
    guard let date = formatter.date(from: datePart) else {
      Logger.console.error("Incorrect date format in the code: \(rawDate)")
      return nil
    }
    
    formatter.dateFormat = "d MMM"
    return DateFormatter.customFormattedDate(date)
  }
  
  func toggleTorch() {
    cameraService.toggleTorch()
  }
}
