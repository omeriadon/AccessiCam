/*
 See the LICENSE.txt file for this sample’s licensing information.

 Abstract:
 Extensions and supporting SwiftUI types.
 */

import SwiftUI
import UIKit

extension Image {
    init(_ image: CGImage) {
        self.init(uiImage: UIImage(cgImage: image))
    }
}
