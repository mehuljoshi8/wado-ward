import SwiftUI

/// Local-only closet storage. Each signed-in name gets its own folder in Documents.
/// There is no password: typing a name opens that closet on this phone.
@MainActor
final class ClosetStore: ObservableObject {
    @Published private(set) var userName: String?
    @Published private(set) var garments: [Garment] = []
    @Published private(set) var outfit: [Garment.Slot: UUID] = [:]

    private var userDir: URL?
    private let fm = FileManager.default
    private let imageCache = NSCache<NSString, UIImage>()
    private let reservedNames: Set<String> = ["admin", "root"]
    private let rootDirectory: URL

    /// `rootDirectory` is injectable so tests can use a temporary folder.
    init(rootDirectory: URL? = nil) {
        self.rootDirectory = rootDirectory
            ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("closets", isDirectory: true)
    }

    // MARK: Sign-in

    /// Returns an error message, or nil on success.
    func signIn(_ raw: String) -> String? {
        let display = raw.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
        guard !display.isEmpty else { return "Type your name to continue." }
        guard display.count <= 40 else { return "Use 40 characters or fewer." }
        let key = display.lowercased()
        guard !reservedNames.contains(key) else { return "That name is reserved." }

        let folder = Data(key.utf8).base64EncodedString()
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "=", with: "")
        let dir = rootDirectory.appendingPathComponent(folder, isDirectory: true)
        do {
            try fm.createDirectory(at: dir, withIntermediateDirectories: true)
        } catch {
            return "Could not open your closet: \(error.localizedDescription)"
        }
        userDir = dir
        userName = display
        outfit = [:]
        imageCache.removeAllObjects()
        loadGarments()
        return nil
    }

    func signOut() {
        userName = nil
        userDir = nil
        garments = []
        outfit = [:]
        imageCache.removeAllObjects()
    }

    // MARK: Garments

    func add(cutout: UIImage, name: String, kind: Garment.Kind, colorHex: String) {
        guard let dir = userDir, let png = cutout.pngData() else { return }
        let garment = Garment(name: name, kind: kind, colorHex: colorHex)
        do {
            try png.write(to: dir.appendingPathComponent("\(garment.id.uuidString).png"), options: .atomic)
        } catch {
            return
        }
        garments.insert(garment, at: 0)
        saveGarments()
    }

    func delete(_ garment: Garment) {
        guard let dir = userDir else { return }
        try? fm.removeItem(at: dir.appendingPathComponent("\(garment.id.uuidString).png"))
        imageCache.removeObject(forKey: garment.id.uuidString as NSString)
        garments.removeAll { $0.id == garment.id }
        for (slot, id) in outfit where id == garment.id { outfit[slot] = nil }
        saveGarments()
    }

    func image(for garment: Garment) -> UIImage? {
        let key = garment.id.uuidString as NSString
        if let cached = imageCache.object(forKey: key) { return cached }
        guard let dir = userDir,
              let image = UIImage(contentsOfFile: dir.appendingPathComponent("\(garment.id.uuidString).png").path)
        else { return nil }
        imageCache.setObject(image, forKey: key)
        return image
    }

    func garments(in slot: Garment.Slot) -> [Garment] {
        garments.filter { $0.slot == slot }
    }

    // MARK: Mannequin outfit

    func wear(_ garment: Garment) { outfit[garment.slot] = garment.id }
    func remove(slot: Garment.Slot) { outfit[slot] = nil }
    func worn(in slot: Garment.Slot) -> Garment? {
        guard let id = outfit[slot] else { return nil }
        return garments.first { $0.id == id }
    }

    // MARK: Persistence

    private var indexURL: URL? { userDir?.appendingPathComponent("garments.json") }

    private func loadGarments() {
        guard let url = indexURL,
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([Garment].self, from: data)
        else {
            garments = []
            return
        }
        garments = decoded
    }

    private func saveGarments() {
        guard let url = indexURL, let data = try? JSONEncoder().encode(garments) else { return }
        try? data.write(to: url, options: .atomic)
    }
}
