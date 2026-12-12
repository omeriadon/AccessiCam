/*
 See the LICENSE.txt file for this sample’s licensing information.

 Abstract:
 A view that presents the main camera user interface.
 */

import AVFoundation
import SwiftUI

typealias AspectRatio = CGSize
let photoAspectRatio = AspectRatio(width: 3.0, height: 4.0)

/// A view that presents the main camera user interface.
struct CameraUI<CameraModel: Camera>: View {
    @State var camera: CameraModel

    var body: some View {
        MainToolbar(camera: camera)
            .overlay {
                StatusOverlayView(status: camera.status)
            }
    }
}
