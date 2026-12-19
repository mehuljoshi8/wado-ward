import SwiftUI

/// A flat mannequin figure with garment cut-outs layered on top.
/// It is a 2D dress-up view, not a 3D body fit.
struct MannequinView: View {
    @EnvironmentObject private var store: ClosetStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    MannequinFigure()
                        .frame(height: 440)
                    ForEach(Garment.Slot.allCases, id: \.self) { slot in
                        SlotPicker(slot: slot)
                    }
                }
                .padding()
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Mannequin")
        }
    }
}

private struct MannequinFigure: View {
    @EnvironmentObject private var store: ClosetStore
    private let skin = Color(hex: "#C9A683")

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                // Body, in units of figure width/height.
                Circle().fill(skin).frame(width: 0.22 * w, height: 0.22 * w).position(x: 0.5 * w, y: 0.075 * h)
                Capsule().fill(skin).frame(width: 0.08 * w, height: 0.05 * h).position(x: 0.5 * w, y: 0.145 * h)
                RoundedRectangle(cornerRadius: 0.08 * w).fill(skin)
                    .frame(width: 0.46 * w, height: 0.31 * h).position(x: 0.5 * w, y: 0.31 * h)
                Capsule().fill(skin).frame(width: 0.10 * w, height: 0.30 * h)
                    .rotationEffect(.degrees(4)).position(x: 0.2 * w, y: 0.32 * h)
                Capsule().fill(skin).frame(width: 0.10 * w, height: 0.30 * h)
                    .rotationEffect(.degrees(-4)).position(x: 0.8 * w, y: 0.32 * h)
                Capsule().fill(skin).frame(width: 0.19 * w, height: 0.43 * h).position(x: 0.39 * w, y: 0.69 * h)
                Capsule().fill(skin).frame(width: 0.19 * w, height: 0.43 * h).position(x: 0.61 * w, y: 0.69 * h)

                ForEach(MannequinLayout.drawOrder, id: \.self) { slot in
                    if let garment = store.worn(in: slot), let image = store.image(for: garment) {
                        let frame = MannequinLayout.garmentFrame(for: slot, in: geo.size)
                        Image(uiImage: image)
                            .resizable().scaledToFit()
                            .frame(width: frame.width, height: frame.height)
                            .position(x: frame.midX, y: frame.midY)
                    }
                }
            }
            .frame(width: w, height: h)
        }
        .aspectRatio(0.5, contentMode: .fit)
        .frame(maxWidth: .infinity)
    }
}

private struct SlotPicker: View {
    @EnvironmentObject private var store: ClosetStore
    let slot: Garment.Slot

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Rectangle().fill(Theme.accent(for: slot)).frame(width: 6, height: 20)
                Text(slot.title).font(.headline).foregroundStyle(Color.primary)
            }
            let items = store.garments(in: slot)
            if items.isEmpty {
                Text("Nothing here yet. Scan one in the Closet tab.")
                    .font(.footnote).foregroundStyle(Color.secondary)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        Button("None") { store.remove(slot: slot) }
                            .buttonStyle(BlockButtonStyle(fill: Theme.brown))
                        ForEach(items) { garment in
                            Button { store.wear(garment) } label: {
                                Group {
                                    if let image = store.image(for: garment) {
                                        Image(uiImage: image).resizable().scaledToFit().padding(4)
                                    }
                                }
                                .frame(width: 64, height: 64)
                                .background(Theme.surface)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(store.worn(in: slot)?.id == garment.id ? Color.primary : Color.secondary.opacity(0.3),
                                                lineWidth: store.worn(in: slot)?.id == garment.id ? 3 : 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
