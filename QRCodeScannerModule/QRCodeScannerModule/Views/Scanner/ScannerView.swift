//
//  ScannerView.swift
//  QRCodeScannerModule
//
//  Created by Almira Khafizova on 22.12.25.
//

import SwiftUI

struct ScannerView: View {
  
  @StateObject private var viewModel = ScannerViewModel()
  @AppStorage("isCameraAuthorized") var isCameraAuthorized = false
  
  @Environment(\.scenePhase) private var scenePhase
  @EnvironmentObject var mainCoordinator: MainCoordinator
  
  var body: some View {
    ZStack(alignment: .top) {
      Styles.Surfaces.black
        .ignoresSafeArea()
      VStack {
        headerView
        Spacer()
        qrImageView
        subtitleView
        Spacer()
        settingButtonView(action: { viewModel.openAppSettings() })
      }
      .padding(.horizontal, Space.small)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    .onAppear {
      viewModel.checkAndSetupCameraIfNeeded()
    }
    .onChange(of: scenePhase) { _, newPhase in
      guard newPhase == .active else { return }
      
      // After returning to settings
      viewModel.checkAndSetupCameraIfNeeded { authorized in
        if authorized {
          mainCoordinator.present(sheet: .qrCodeScanner, size: .large)
        }
      }
    }
  }
}

private extension ScannerView {
  var headerView: some View {
    Text(ConstantsString.qrCodeTitle)
      .font(Styles.Typography.titleMedium)
      .foregroundStyle(Styles.Colors.bright)
      .frame(maxWidth: .infinity, alignment: .center)
      .padding(.top, Space.xMedium)
  }
  
  var qrImageView: some View {
    Image(.qrCode)
      .resizable()
      .scaledToFit()
      .frame(width: FrameSize.ultraBig.width, height: FrameSize.ultraBig.height)
  }
  
  var subtitleView: some View {
    Text(ConstantsString.qrCodeSubtitle)
      .font(Styles.Typography.labelMedium)
      .foregroundStyle(Styles.Colors.secondary)
      .frame(maxWidth: .infinity)
      .multilineTextAlignment(.center)
      .padding(Space.small)
      .background(Styles.Surfaces.graySecondary)
      .cornerRadius(CornerRadius.intermediate)
      .padding(.top, Space.nearlyBig)
  }
  
  func settingButtonView(action: @escaping () -> Void) -> some View {
    CustomButton(
      buttonText: ConstantsString.qrCodeGoToSettings,
      isWide: true,
      action: action
    )
    .padding(.bottom, Space.xMedium)
  }
}

#Preview {
  ScannerView()
}
