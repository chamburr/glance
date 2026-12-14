import Foundation

enum FileError: Error {
	case fileAttributeError(path: String, message: String)
	case fileNotFoundError(path: String)
	case fileReadError(path: String, message: String)
}

extension FileError: LocalizedError {
	var errorDescription: String? {
		switch self {
			case let .fileAttributeError(path, message):
				return NSLocalizedString(
					"Could not get attributes for file at path \(path): \(message)",
					comment: ""
				)
			case let .fileNotFoundError(path):
				return NSLocalizedString("Could not find file at path \(path)", comment: "")
			case let .fileReadError(path, message):
				return NSLocalizedString(
					"Could not read file at path \(path): \(message)",
					comment: ""
				)
		}
	}
}

/// Utility class for reading the content and metadata of the corresponding file.
class File {
	let archiveExtensions = ["7z", "tar", "tar.gz", "tgz", "zip"]
	let transportStreamExtensions = ["m2ts", "mts", "ts"]
	let fileManager = FileManager.default

	var attributes: [FileAttributeKey: Any]
	var isDirectory: Bool
	var path: String
	var url: URL

	var isArchive: Bool { archiveExtensions.contains(url.pathExtension) }
	var size: Int { attributes[.size] as? Int ?? 0 }

	/// Whether the file is an MPEG transport stream video rather than TypeScript source code, which
	/// uses the same file extensions
	lazy var isTransportStream = transportStreamExtensions
		.contains(url.pathExtension.lowercased()) && hasTransportStreamPackets()

	/// Looks for a file at the provided URL and saves its metadata as object properties.
	init(url: URL) throws {
		self.url = url
		path = url.path

		// Check whether the provided URL points to a directory
		var isDirectoryObjC: ObjCBool = false
		guard fileManager.fileExists(atPath: path, isDirectory: &isDirectoryObjC) else {
			throw FileError.fileNotFoundError(path: path)
		}
		isDirectory = isDirectoryObjC.boolValue

		// Read file attributes (e.g. file size)
		do {
			attributes = try fileManager.attributesOfItem(atPath: path)
		} catch let error as NSError {
			throw FileError.fileAttributeError(path: path, message: error.localizedDescription)
		}
	}

	/// Checks whether the file starts with MPEG transport stream packets. Each packet begins with
	/// the sync byte `0x47` and is 188 bytes long, or 192 bytes with a 4-byte timestamp prefix
	/// (M2TS).
	private func hasTransportStreamPackets() -> Bool {
		let packetCount = 3
		guard let handle = try? FileHandle(forReadingFrom: url),
		      let header = try? handle.read(upToCount: packetCount * 192)
		else {
			return false
		}
		let bytes = [UInt8](header)
		return [(offset: 0, size: 188), (offset: 4, size: 192)].contains { layout in
			(0 ..< packetCount).allSatisfy { packet in
				let index = layout.offset + packet * layout.size
				return index < bytes.count && bytes[index] == 0x47
			}
		}
	}

	/// Reads and returns the file's content as an UTF-8 string.
	func read() throws -> String {
		do {
			return try String(contentsOf: url, encoding: .utf8)
		} catch {
			throw FileError.fileReadError(path: path, message: error.localizedDescription)
		}
	}
}
