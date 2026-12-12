/*
 See the LICENSE.txt file for this sample’s licensing information.

 Abstract:
 A view that displays controls to capture, switch cameras, and view the last captured media item.
 */

import PhotosUI
import SwiftUI

/// A view that displays controls to capture, switch cameras, and view the last captured media item.
struct MainToolbar<CameraModel: Camera>: View {
    @State var camera: CameraModel

    var body: some View {
        HStack {
            Spacer()
            ThumbnailButton(camera: camera)
                .frame(width: 30)
            Spacer()
            CaptureButton(camera: camera)
                .frame(width: 30)

            Spacer()
            SettingsButton()
                .frame(width: 30)

            Spacer()
        }
        .ignoresSafeArea()
        .foregroundStyle(.white)
        .font(.title)
        .frame(height: 130)
        .padding(.horizontal)
    }
}
