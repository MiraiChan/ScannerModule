//
//  ScanFilesActionSheet.swift
//  QRCodeScannerModule
//
//  Created by Almira Khafizova on 22.12.25.
//

import SwiftUI

struct ScanFilesActionSheet: View {
  @Binding var show: Bool
  var onGallerySelected: () -> Void
  var onFileSelected: () -> Void
  var onCancelSelected: () -> Void
  
  var body: some View {
    ZStack {
      if show {
        Color.blackSurface
          .ignoresSafeArea()
          .onTapGesture { show = false }
      }
      actionSheetContent
    }
    .opacity(show ? Opacity.full : Opacity.clear)
    .transition(.move(edge: .bottom))
  }
}

#Preview(traits: .sizeThatFitsLayout) {
  struct ScanFilesActionSheetPreview: View {
    @State private var show = true
    
    var body: some View {
      ScanFilesActionSheet(
        show: $show,
        onGallerySelected: { Logger.console.info("Gallery selected") },
        onFileSelected: { Logger.console.info("File selected") },
        onCancelSelected: { Logger.console.info("Cancel selected") }
      )
      .presentationDetents([.height(Screen.height * ScreenConfig.fractionalRatio)])
    }
  }
  return ScanFilesActionSheetPreview()
    .padding()
}

extension ScanFilesActionSheet {
  private var actionSheetContent: some View {
    VStack(spacing: Space.mMedium) {
      Button(action: {
        onGallerySelected()
        show = false }, label: {
          Text(ConstantsString.chooseGallery)
            .foregroundColor(.purpleSecondarySurface)
            .font(Styles.Typography.titleSmall)
        })
      Divider()
        .background(.gray)
      Button(action: {
        onFileSelected()
        show = false }, label: {
          Text(ConstantsString.chooseFiles)
            .foregroundColor(.purpleSecondarySurface)
            .font(Styles.Typography.titleSmall)
        })
      Divider()
        .background(.gray)
      Button(action: {
        onCancelSelected()
        show = false }, label: {
          Text(ConstantsString.cancel)
            .foregroundColor(.purpleSecondarySurface)
            .font(Styles.Typography.titleSmall)
        })
    }
    .frame(maxWidth: .infinity)
    .frame(height: Screen.height * ScreenConfig.fractionalRatio)
    .background(Color.grayAction)
    .cornerRadius(CornerRadius.mIntermediate)
    .shadow(radius: CornerRadius.mSmall)
    .padding(.horizontal, Space.small)
    .animation(.easeInOut, value: show)
  }
}
