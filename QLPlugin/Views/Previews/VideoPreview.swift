import Foundation

class VideoPreview: Preview {
	required init() {}

	func createPreviewVC(file: File) throws -> PreviewVC {
		VideoPreviewVC(url: file.url)
	}
}
