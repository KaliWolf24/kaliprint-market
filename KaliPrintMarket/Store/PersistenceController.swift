import CryptoKit
import Foundation
import UIKit

final class PersistenceController {
    static let shared = PersistenceController()

    private let fileManager = FileManager.default
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    private init() {
        encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        try? ensureDirectories()
    }

    var rootURL: URL {
        let support = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        return support.appendingPathComponent("KaliPrintMarket", isDirectory: true)
    }

    var mediaURL: URL {
        rootURL.appendingPathComponent("Media", isDirectory: true)
    }

    var storeURL: URL {
        rootURL.appendingPathComponent("store.json")
    }

    func ensureDirectories() throws {
        try fileManager.createDirectory(at: mediaURL, withIntermediateDirectories: true)
    }

    func loadSnapshot() -> StoreSnapshot {
        guard fileManager.fileExists(atPath: storeURL.path) else { return .empty }
        do {
            let data = try Data(contentsOf: storeURL)
            return try decoder.decode(StoreSnapshot.self, from: data)
        } catch {
            return .empty
        }
    }

    func saveSnapshot(_ snapshot: StoreSnapshot) {
        do {
            try ensureDirectories()
            let data = try encoder.encode(snapshot)
            try data.write(to: storeURL, options: [.atomic])
        } catch {
            // Persistence failures should never crash the storefront.
        }
    }

    func exportSnapshotData(_ snapshot: StoreSnapshot) throws -> Data {
        try encoder.encode(snapshot)
    }

    func importSnapshotData(_ data: Data) throws -> StoreSnapshot {
        try decoder.decode(StoreSnapshot.self, from: data)
    }

    @discardableResult
    func saveImage(_ image: UIImage, prefix: String) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.9) else { return nil }
        let name = "\(prefix)-\(UUID().uuidString).jpg"
        let url = mediaURL.appendingPathComponent(name)
        do {
            try ensureDirectories()
            try data.write(to: url, options: [.atomic])
            return name
        } catch {
            return nil
        }
    }

    @discardableResult
    func savePNG(_ image: UIImage, prefix: String) -> String? {
        guard let data = image.pngData() else { return nil }
        let name = "\(prefix)-\(UUID().uuidString).png"
        let url = mediaURL.appendingPathComponent(name)
        do {
            try ensureDirectories()
            try data.write(to: url, options: [.atomic])
            return name
        } catch {
            return nil
        }
    }

    func image(named fileName: String?) -> UIImage? {
        guard let fileName, !fileName.isEmpty else { return nil }
        let url = mediaURL.appendingPathComponent(fileName)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    func fileURL(named fileName: String) -> URL {
        mediaURL.appendingPathComponent(fileName)
    }

    static func hashPIN(_ pin: String) -> String {
        let digest = SHA256.hash(data: Data(pin.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}
