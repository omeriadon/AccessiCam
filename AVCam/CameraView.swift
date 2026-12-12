/*
 See the LICENSE.txt file for this sample’s licensing information.

 Abstract:
 The main user interface for the sample app.
 */

import AVFoundation
import AVKit
import SwiftUI

@MainActor
struct CameraView<CameraModel: Camera>: View {
	@Environment(\.verticalSizeClass) var verticalSizeClass
	@Environment(\.horizontalSizeClass) var horizontalSizeClass

	@State var camera: CameraModel

	var body: some View {
		NavigationStack {
			ZStack {
				#if DEBUG
					// Background: Blurred/dimmed version
					CameraPreviewWrapper(
						source: camera.previewSource,
						isBackground: true
					)
					.ignoresSafeArea()
				#else
					CameraPreview(source: camera.previewSource, isBackground: true)
						.ignoresSafeArea()
				#endif

				VStack(spacing: 0) {
					ZStack {
						#if DEBUG
							ZStack {
								// Foreground: Clear version
								CameraPreviewWrapper(
									source: camera.previewSource,
									isBackground: false
								)
								.onTapGesture { location in
									Task { await camera.focusAndExpose(at: location) }
								}
							}
						#else
							ZStack {
								CameraPreview(source: camera.previewSource)
									// Handle capture events from device hardware buttons.
									.onCameraCaptureEvent(defaultSoundDisabled: true) { event in
										if event.phase == .ended {
											let sound: AVCaptureEventSound

											sound = .cameraShutter
											// Capture a photo when pressing a hardware button.
											await camera.capturePhoto()

											// Play a sound when capturing by clicking an AirPods stem.
											if event.shouldPlaySound {
												event.play(sound)
											}
										}
									}
									// Focus and expose at the tapped point.
									.onTapGesture { location in
										Task { await camera.focusAndExpose(at: location) }
									}
							}
						#endif
					}

					ZStack(alignment: .bottom) {
						Spacer() // fills space above
						MainToolbar(camera: camera)
							.glassEffect(
								.clear,
								in: RoundedRectangle(cornerRadius: 90)
							)
					}
					.ignoresSafeArea(edges: .bottom)
				}
			}
		}
	}
}

#Preview {
	CameraView(camera: PreviewCameraModel())
		.statusBarHidden(true)
}
