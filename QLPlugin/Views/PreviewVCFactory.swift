import Foundation

/// Returns a `PreviewVC` subclass that can be used to generate a preview of the provided file.
/// May return `nil` if the file is not supported.
class PreviewVCFactory {
	static func getPreviewInitializer(file: File) -> Preview.Type? {
		switch file.url.pathExtension.lowercased() {
			case "gz":
				// `gzip` is only supported for tarballs
				return file.path.hasSuffix(".tar.gz") ? TARPreview.self : nil
			case "md", "markdown", "mdown", "mkdn", "mkd", "rmd", "qmd":
				return MarkdownPreview.self
			case "ipynb":
				return JupyterPreview.self
			case "tar", "tgz":
				return TARPreview.self
			case "tab", "tsv":
				return TSVPreview.self
			case "m2ts", "mts", "ts":
				// Extensions shared by MPEG transport stream videos and TypeScript
				return file.isTransportStream ? VideoPreview.self : CodePreview.self
			case "7z":
				return SevenZipPreview.self
			case "ear", "jar", "war", "zip":
				return ZIPPreview.self
			default:
				return CodePreview.self
		}
	}
}
