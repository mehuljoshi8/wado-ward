import SwiftUI
import PhotosUI

struct ClosetView: View {
    @EnvironmentObject private var store: ClosetStore
    @State private var pickerItem: PhotosPickerItem?
    @State private var showCamera = false
    @State private var isScanning = false
    @State private var pendingScan: ScanResult?
    @State private var loadError: String?

    private let columns = [GridItem(.adaptive(minimum: 104), spacing: 12)]

    var body: some View {
        NavigationStack {
            ScrollView {
                if store.garments.isEmpty {
                    ContentUnavailableView("Your closet is empty",
                                           systemImage: "camera.viewfinder",
                                           description: Text("Scan a garment with the camera or choose a photo."))
                        .padding(.top, 80)
                } else {
                    VStack(alignment: .leading, spacing: 20) {
                        ForEach(Garment.Slot.allCases, id: \.self) { slot in
                            let items = store.garments(in: slot)
                            if !items.isEmpty {
                                HStack(spacing: 8) {
                                    Rectangle().fill(Theme.accent(for: slot)).frame(width: 6, height: 20)
                                    Text(slot.title).font(.headline).foregroundStyle(Color.primary)
                                }
                                LazyVGrid(columns: columns, spacing: 12) {
                                    ForEach(items) { GarmentTile(garment: $0) }
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle(store.userName.map { "\($0)'s closet" } ?? "Closet")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Sign out") { store.signOut() }
                }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    if CameraPicker.isAvailable {
                        Button { showCamera = true } label: { Image(systemName: "camera") }
                    }
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        Image(systemName: "photo.on.rectangle")
                    }
                }
            }
            .overlay {
                if isScanning {
                    ProgressView("Scanning…")
                        
                        .padding(24)
                        .background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
            .fullScreenCover(isPresented: $showCamera) {
                CameraPicker { scan($0) }.ignoresSafeArea()
            }
            .sheet(item: $pendingScan) { result in
                ScanReviewView(scan: result)
            }
            .onChange(of: pickerItem) { _, item in
                guard let item else { return }
                Task {
                    defer { pickerItem = nil }
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        await scanAsync(image)
                    } else {
                        loadError = "That photo could not be opened."
                    }
                }
            }
            .alert("Could not load photo", isPresented: Binding(get: { loadError != nil },
                                                                 set: { if !$0 { loadError = nil } })) {
                Button("OK", role: .cancel) {}
            } message: { Text(loadError ?? "") }
        }
    }

    private func scan(_ image: UIImage) {
        Task { await scanAsync(image) }
    }

    private func scanAsync(_ image: UIImage) async {
        isScanning = true
        let result = await GarmentScanner.scan(image)
        isScanning = false
        pendingScan = result
    }
}

private struct GarmentTile: View {
    @EnvironmentObject private var store: ClosetStore
    let garment: Garment

    var body: some View {
        Button { store.wear(garment) } label: {
            VStack(spacing: 6) {
                ZStack {
                    Theme.surface
                    if let image = store.image(for: garment) {
                        Image(uiImage: image).resizable().scaledToFit().padding(8)
                    }
                }
                .aspectRatio(1, contentMode: .fit)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.secondary.opacity(0.35), lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                HStack(spacing: 6) {
                    Circle().fill(Color(hex: garment.colorHex)).frame(width: 12, height: 12)
                        .overlay(Circle().stroke(Color.secondary.opacity(0.5)))
                    Text(garment.name).font(.caption).foregroundStyle(Color.primary).lineLimit(1)
                }
            }
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button("Wear on mannequin") { store.wear(garment) }
            Button("Delete", role: .destructive) { store.delete(garment) }
        }
    }
}
