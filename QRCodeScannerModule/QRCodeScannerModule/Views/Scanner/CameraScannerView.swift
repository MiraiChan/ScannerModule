//
//  Untitled.swift
//  QRCodeScannerModule
//
//  Created by Almira Khafizova on 20.12.25.
//

import SwiftUI
import AVKit

struct CameraScannerView: View {
  enum ScannerState {
    case idle
    case scanning
    case failed
  }
  @State private var scannerState: ScannerState = .idle
  
  @State private var isScanning = false
  @State private var showImagePicker = false
  @State private var showCustomSheet = false
  @State private var selectedImage: UIImage?
  @State private var sourceType: UIImagePickerController.SourceType = .photoLibrary
  
  @State private var showDocumentPicker = false
  @State private var selectedFileURL: URL?
  
  @EnvironmentObject private var mainCoordinator: MainCoordinator
  @EnvironmentObject var reportingDataModel: ReportingDataModel
  
  // to avoid checking the permission again
  let isCameraAuthorised: Bool
  
  @StateObject private var qrDelegate = QRScannerDelegate()
  @StateObject private var viewModel = ScannerViewModel()
  
  var body: some View {
    ZStack(alignment: .top) {
      ZStack {
        if let image = selectedImage {
          ZoomableScrollView(
            onZoomEnd: {
              scannerState = .scanning
              viewModel.activateScannerAnimation()
              DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                viewModel.processSelectedImage(image)
              }
            },
            content: {
              Image(uiImage: image)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
          )
        } else {
          // Full screen camera view
          CameraView(frameSize: UIScreen.main.bounds.size, session: viewModel.session)
        }
        GeometryReader { geometry in
          let maskSize = min(geometry.size.width * ScreenConfig.halfRatio, geometry.size.width)
          Color.black.opacity(Opacity.oSeven)
            .mask(
              ZStack {
                Color.black.opacity(Opacity.full)
                Rectangle()
                  .frame(width: maskSize, height: maskSize)
                  .cornerRadius(CornerRadius.ultraTiny)
                  .blendMode(.destinationOut) // Crop the window
                  .offset(y: dynamicMaskOffset(in: geometry, maskSize: maskSize))
              }
                .compositingGroup()
            )
            .allowsHitTesting(false)
        }
      }
      .ignoresSafeArea()
      VStack {
        headerView
        subtitleView
        caption
        Spacer()
        scanner
        buttonsSection
        if scannerState == .failed {
          hiddenButtonsSection
        }
      }
      .blur(radius: showCustomSheet || viewModel.shouldShowPermissionAlert ? Opacity.fullTwo : Opacity.clear)
      .animation(.easeInOut, value: showCustomSheet)
      .padding(.horizontal, Space.small)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    .handleOnAppear(viewModel)
    .handleOnChangeOfDetectedCode(viewModel, scannerState: $scannerState)
    .handlePhotoLibraryAuthorization(viewModel, showImagePicker: $showImagePicker)
    .handleScanFailure(viewModel, scannerState: $scannerState)
    .handleParsedData(viewModel, reportingDataModel: reportingDataModel, mainCoordinator: mainCoordinator)
    
    .alert(isPresented: $viewModel.shouldShowPermissionAlert) {
      Alert(
        title: Text(ConstantsString.alertTitleGalleryAccess),
        message: Text(ConstantsString.alertMessageGalleryAccess),
        primaryButton: .default(Text(ConstantsString.settings)) {
          if let appSettings = URL(string: UIApplication.openSettingsURLString),
             UIApplication.shared.canOpenURL(appSettings) {
            UIApplication.shared.open(appSettings)
          }
        },
        secondaryButton: .cancel()
      )
    }
    
    .sheet(isPresented: $showCustomSheet) {
      ScanFilesActionSheet(
        show: $showCustomSheet,
        onGallerySelected: {
          viewModel.checkPhotoLibraryPermission()
          
          if viewModel.isPhotoLibraryAuthorized {
            sourceType = .photoLibrary
            showImagePicker = true
          }
        },
        onFileSelected: {
          showDocumentPicker = true
        },
        onCancelSelected: { }
      )
      .presentationDetents([.height(Screen.height * ScreenConfig.fractionalRatio)])
    }
    .sheet(isPresented: $showImagePicker) {
      ImagePicker(
        selectedImage: $selectedImage,
        sourceType: sourceType
      )
    }
    
    .sheet(isPresented: $showDocumentPicker) {
      DocumentPicker { url in
        selectedFileURL = url
        
        switch FileToImageConverter.convertToImages(from: url) {
        case .singleImage(let image):
          DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            selectedImage = image
          }
          
        case .multipleImages(let images):
          if let first = images.first {
            selectedImage = first
          }
          
        case .failure:
          viewModel.scanFailed = true
        }
      }
    }
  }
}

private extension CameraScannerView {
  var headerView: some View {
    Text(ConstantsString.qrCodeTitle)
      .font(Styles.Typography.titleMedium)
      .foregroundStyle(Styles.Colors.bright)
      .frame(maxWidth: .infinity, alignment: .center)
      .padding(.top, Space.xMedium)
  }
  
  var subtitleView: some View {
    Text(subtitleText)
      .font(Styles.Typography.titleSmall)
      .foregroundStyle(Styles.Colors.bright)
      .multilineTextAlignment(.center)
      .padding(.top, Space.extraBig)
  }
  
  private var subtitleText: String {
    switch scannerState {
    case.idle:
      return ConstantsString.qrCodeSubtitleString
    case .scanning:
      return ConstantsString.qrCodeProcessIsGoingOn
    case .failed:
      return ConstantsString.qrCodeFailedRecognize
    }
  }
  
  var caption: some View {
    Text(captionText)
      .font(Styles.Typography.labelSmall)
      .foregroundColor(scannerState == .scanning ? Color.clear : Styles.Colors.disabled)
      .padding(.top, Space.tiny)
      .frame(maxWidth: .infinity, alignment: .center)
      .multilineTextAlignment(.center)
  }
  
  private var captionText: String {
    switch scannerState {
    case .idle, .scanning:
      return ConstantsString.qrCodeCaptionString
    case.failed:
      return ConstantsString.qrCodeScanningFailed
    }
  }
  
  var scanner: some View {
    GeometryReader {
      let size = $0.size
      ZStack {
        CornerMarkersView(
          scannerState: scannerState,
          isDetectingCode: viewModel.isDetectingCode,
          isScanning: viewModel.isScanning
        )
      }
      .frame(width: size.width, height: size.width)
      
      .overlay(alignment: .top, content: {
        if (viewModel.isDetectingCode || viewModel.isScanning) && scannerState != .failed {
          AnimatedOverlayView(
            isScanning: $isScanning,
            containerHeight: size.height
          )
        }
      })
    }
    .padding(.top, Space.big)
    .padding(.horizontal, Space.superBig)
  }
  
  var buttonsSection: some View {
    ZStack {
      RoundedRectangle(cornerRadius: CornerRadius.intermediate)
        .fill(Styles.Surfaces.purpleMain)
        .frame(
          width: FrameSize.uniqueSize.width,
          height: FrameSize.uniqueSize.height
        )
      HStack(spacing: Space.zero) {
        CustomButton(
          customIcon: .imageFolder,
          iconSize: IconSize.small,
          isCapsule: false,
          isWide: false,
          foregroundColor: Styles.Colors.bright,
          backgroundColor: Styles.Surfaces.purpleMain,
          cornerRadius: CornerRadius.intermediate,
          customWidth: CustomButtonSizes.smallWidth,
          customHeight: CustomButtonSizes.smallHeight,
          action: {
            showCustomSheet = true
          }
        )
        
        CustomButton(
          customIcon: .cameraFlash,
          iconSize: IconSize.small,
          isCapsule: false,
          isWide: false,
          foregroundColor: Styles.Colors.bright,
          backgroundColor: Styles.Surfaces.purpleMain,
          cornerRadius: CornerRadius.intermediate,
          customWidth: CustomButtonSizes.smallWidth,
          customHeight: CustomButtonSizes.smallHeight,
          action: {
            viewModel.toggleTorch()
          }
        )
      }
    }
    .padding(.top, Space.grandBig)
    .padding(.bottom, scannerState == .failed ? Space.big : Space.megaBig)
  }
  
  var hiddenButtonsSection: some View {
    VStack(spacing: Space.small) {
      CustomButton(
        buttonText: ConstantsString.tryAgainScanning,
        isWide: true,
        withBorder: Styles.Surfaces.purpleSecondary,
        foregroundColor: Styles.Surfaces.purpleSecondary,
        backgroundColor: .clear,
        action: { scannerState = .idle }
      )
      CustomButton(
        buttonText: ConstantsString.enterManually,
        isWide: true,
        action: {
          mainCoordinator.present(sheet: .reporting, size: .large)
        }
      )
    }
    .padding(.bottom, Space.xMedium)
  }
  
  private func dynamicMaskOffset(in geometry: GeometryProxy, maskSize: CGFloat) -> CGFloat {
    let screenMidY = UIScreen.main.bounds.midY
    let maskMidYInSheet = geometry.frame(in: .global).minY + (geometry.size.height - maskSize) / 2 + maskSize / 2
    let visualAdjustment = screenMidY - maskMidYInSheet
    
    var offsetAdjustment: CGFloat = UIScreen.main.bounds.height * OffsetConstants.maskVisualCorrection
    
    if UIScreen.main.bounds.height > ScreenThresholds.tallScreenHeight {
      offsetAdjustment = UIScreen.main.bounds.height * OffsetConstants.maskVisualCorrectionLargeScreen
    }
    return visualAdjustment + offsetAdjustment
  }
}

extension View {
  func handleOnAppear(_ viewModel: ScannerViewModel) -> some View {
    self.onAppear {
      Logger.console.info("onAppear triggered")
      viewModel.checkAndSetupCameraIfNeeded()
    }
  }
  
  func handleOnChangeOfDetectedCode(
    _ viewModel: ScannerViewModel,
    scannerState: Binding<CameraScannerView.ScannerState>
  ) -> some View {
    self.onChange(of: viewModel.isDetectingCode) { _, newValue in
      scannerState.wrappedValue = newValue ? .scanning : .idle
      if newValue {
        // Animation is on
        viewModel.activateScannerAnimation()
      } else {
        // Stop animation if no code is detected
        viewModel.activateScannerAnimation()
      }
      Logger.console.info("Обнаружен новый QR-код: \(newValue ? "Да" : "Нет")")
    }
  }
  
  func handlePhotoLibraryAuthorization(
    _ viewModel: ScannerViewModel,
    showImagePicker: Binding<Bool>
  ) -> some View {
    self.onReceive(viewModel.$isPhotoLibraryAuthorized) { isAuthorized in
      if isAuthorized {
        showImagePicker.wrappedValue = true
      }
    }
  }
  
  func handleScanFailure(
    _ viewModel: ScannerViewModel,
    scannerState: Binding<CameraScannerView.ScannerState>
  ) -> some View {
    self.onReceive(viewModel.$scanFailed) { failed in
      if failed {
        scannerState.wrappedValue = .failed
      }
    }
  }
  
  func handleParsedData(
    _ viewModel: ScannerViewModel,
    reportingDataModel: ReportingDataModel,
    mainCoordinator: MainCoordinator
  ) -> some View {
    self.onReceive(viewModel.$parsedData.compactMap { $0 }) { data in
      reportingDataModel.dateInput = data.date
      reportingDataModel.amountInput = data.sum
      mainCoordinator.present(sheet: .reporting, size: .large)
      
      // Zeroing out the parsedData so as not to trigger the transition again
      DispatchQueue.main.async {
        viewModel.parsedData = nil
      }
    }
  }
}
#Preview {
  CameraScannerView(isCameraAuthorised: true)
}
