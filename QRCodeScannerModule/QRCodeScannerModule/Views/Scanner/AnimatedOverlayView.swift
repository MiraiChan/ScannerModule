//
//  AnimatedOverlayView.swift
//  QRCodeScannerModule
//
//  Created by Almira Khafizova on 22.12.25.
//

import SwiftUI

struct AnimatedOverlayView: View {
  @Binding var isScanning: Bool
  let containerHeight: CGFloat
  
  var body: some View {
    Rectangle()
      .fill(Styles.Surfaces.lightPurple)
      .frame(width: FrameSize.customFrame.width, height: FrameSize.customFrame.height)
      .cornerRadius(CornerRadius.ultraTiny)
      .offset(y: isScanning ? (containerHeight - AnimationOffsets.scanningOffset) : AnimationOffsets.scanningOffset)
      .onAppear {
        withAnimation(
          .easeInOut(duration: ErrorAnimation.Durations.scannerAnimation)
          .repeatForever(autoreverses: true)
        ) {
          isScanning.toggle()
        }
      }
  }
}
