/*
 See the LICENSE.txt file for this sample’s licensing information.

 Abstract:
 A view that presents a video preview of the captured content.
 */

@preconcurrency import AVFoundation
import SwiftUI

struct CameraPreview: UIViewRepresentable {
    private let source: PreviewSource

    init(source: PreviewSource) {
        self.source = source
    }

    func makeUIView(context _: Context) -> PreviewView {
        let preview = PreviewView()
        // Connect the preview layer to the capture session.
        source.connect(to: preview)
        return preview
    }

    func updateUIView(_: PreviewView, context _: Context) {
        // No-op.
    }
}

#if DEBUG
    struct CameraPreviewWrapper: View {
        private let source: PreviewSource

        let isBackground: Bool

        init(source: PreviewSource, isBackground: Bool) {
            self.source = source
            self.isBackground = isBackground
        }

        var body: some View {
            if isBackground {
                if source is PreviewImageSource {
                    // Show blurred/dimmed placeholder image for background
                    Image("placeholder")
                        .resizable()
                        .aspectRatio(3 / 4, contentMode: .fill)
                        .blur(radius: 10)
                        .opacity(0.4)

                } else {
                    // Show real camera preview for background
                    CameraPreview(source: source)
                        .blur(radius: 3)
                        .opacity(0.4)
                }
            } else {
                if source is PreviewImageSource {
                    // Show clear placeholder image for foreground
                    Image("placeholder")
                        .resizable()
                        .aspectRatio(3 / 4, contentMode: .fit)
                } else {
                    // Show real camera preview for foreground
                    CameraPreview(source: source)
                }
            }
        }
    }
#endif // DEBUG

///
/// This class owns the `AVCaptureVideoPreviewLayer` that presents the captured content.
///
class PreviewView: UIView, PreviewTarget {
    init() {
        super.init(frame: .zero)
        #if targetEnvironment(simulator)
            /// The capture APIs require running on a real device. If running
            /// in Simulator, display a static background to represent the camera feed.
            let imageView = UIImageView(frame: UIScreen.main.bounds)
            imageView.backgroundColor = .black
            imageView.contentMode = .scaleAspectFill
            imageView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            addSubview(imageView)
        #endif // targetEnvironment(simulator)
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Use the preview layer as the view's backing layer.
    override class var layerClass: AnyClass {
        AVCaptureVideoPreviewLayer.self
    }

    var previewLayer: AVCaptureVideoPreviewLayer {
        layer as! AVCaptureVideoPreviewLayer
    }

    nonisolated func setSession(_ session: AVCaptureSession) {
        // Connects the session with the preview layer, which allows the layer
        // to provide a live view of the captured content.
        Task { @MainActor in
            previewLayer.session = session
        }
    }
}

/// A protocol that enables a preview source to connect to a preview target.
///
/// The app provides an instance of this type to the client tier so it can connect
/// the capture session to the `PreviewView` view. It uses these protocols
/// to prevent explicitly exposing the capture objects to the UI layer.
///
protocol PreviewSource: Sendable {
    /// Connects a preview destination to this source.
    func connect(to target: PreviewTarget)
}

/// A protocol that passes the app's capture session to the `CameraPreview` view.
protocol PreviewTarget {
    /// Sets the capture session on the destination.
    func setSession(_ session: AVCaptureSession)
}

/// The app's default `PreviewSource` implementation.
struct DefaultPreviewSource: PreviewSource {
    private let session: AVCaptureSession

    init(session: AVCaptureSession) {
        self.session = session
    }

    func connect(to target: PreviewTarget) {
        target.setSession(session)
    }
}

// A preview-only `PreviewSource` implementation that shows a placeholder image.
#if DEBUG
    struct PreviewImageSource: PreviewSource {
        func connect(to _: PreviewTarget) {
            // No-op for preview - we'll handle this in the preview view
        }
    }
#endif
