import SwiftUI

struct ScanReviewView: View {
    @EnvironmentObject private var store: ClosetStore
    @Environment(\.dismiss) private var dismiss
    let scan: ScanResult
    @State private var draft: GarmentDraft
    @State private var color: Color

    init(scan: ScanResult) {
        self.scan = scan
        let draft = GarmentDraft(scan: scan)
        _draft = State(initialValue: draft)
        _color = State(initialValue: Color(hex: draft.colorHex))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Image(uiImage: scan.cutout)
                        .resizable().scaledToFit()
                        .frame(maxHeight: 260)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                } footer: {
                    if !scan.backgroundRemoved {
                        Text("Background removal was not available, so the whole photo is used.")
                    }
                }
                Section("Details") {
                    TextField("Name (optional)", text: $draft.name)
                    Picker("Kind", selection: $draft.kind) {
                        ForEach(Garment.Kind.allCases) { Text($0.label).tag($0) }
                    }
                    ColorPicker("Color", selection: $color, supportsOpacity: false)
                }
                Section {
                    Text("The kind and color are guesses from the photo. Change them if they are off.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            
            
            .navigationTitle("New garment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.add(cutout: scan.cutout, name: draft.finalName,
                                  kind: draft.kind, colorHex: UIColor(color).hexString)
                        dismiss()
                    }
                }
            }
        }
    }
}
