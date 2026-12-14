import AVKit
import Cocoa

/// Plays videos that Glance would otherwise mistake for code, e.g. MPEG transport streams (`.ts`)
class VideoPreviewVC: NSViewController, PreviewVC {
	private let url: URL

	init(url: URL) {
		self.url = url
		super.init(nibName: nil, bundle: nil)
	}

	@available(*, unavailable)
	required init?(coder _: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	override func loadView() {
		let playerView = AVPlayerView()
		playerView.player = AVPlayer(url: url)
		view = playerView
	}
}
