import PhotosUI
import SwiftUI
import UIKit

struct DesignStudioView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.horizontalSizeClass) private var sizeClass

    @State private var product: ProductBase = .heavyweightTee
    @State private var color: ProductSwatch = ProductBase.heavyweightTee.defaultColor
    @State private var size: String = ProductBase.heavyweightTee.defaultSize
    @State private var layers: [DesignLayer] = []
    @State private var selectedLayerID: UUID?
    @State private var drop: CreatorDrop?
    @State private var designName = "Untitled Design"
    @State private var pickerItem: PhotosPickerItem?
    @State private var textDraft = "KALIPRINT"
    @State private var showLocker = false
    @State private var exportMessage: String?
    @State private var attachedToAsk = false

    var body: some View {
        NavigationStack {
            Group {
                if sizeClass == .regular {
                    HStack(alignment: .top, spacing: 18) {
                        mockupPane
                        ScrollView { controls }
                            .frame(maxWidth: 420)
                    }
                    .padding(18)
                } else {
                    ScrollView {
                        VStack(spacing: 18) {
                            mockupPane
                            controls
                        }
                        .padding(18)
                    }
                }
            }
            .navigationTitle("Design Studio")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Locker") { showLocker = true }
                }
            }
            .sheet(isPresented: $showLocker) {
                DesignLockerView { design in
                    load(design)
                    showLocker = false
                }
                .environmentObject(store)
            }
            .onAppear(perform: applyLaunchIfNeeded)
            .onChange(of: store.studioLaunch) { _ in
                applyLaunchIfNeeded()
            }
            .onChange(of: pickerItem) { newItem in
                Task { await importArtwork(newItem) }
            }
            .alert("Mockup", isPresented: Binding(
                get: { exportMessage != nil },
                set: { if !$0 { exportMessage = nil } }
            )) {
                Button("OK", role: .cancel) { exportMessage = nil }
            } message: {
                Text(exportMessage ?? "")
            }
        }
        .kpScreen()
    }

    private var mockupPane: some View {
        VStack(spacing: 12) {
            InteractiveMockupCanvas(
                product: product,
                swatch: color,
                layers: $layers,
                selectedLayerID: $selectedLayerID
            )
            .frame(maxWidth: 560)
            Text("Drag, pinch, and rotate layers inside the printable zone.")
                .font(.caption)
                .foregroundStyle(KPTheme.textMuted)
        }
        .frame(maxWidth: .infinity)
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: 16) {
            GlassCard {
                VStack(alignment: .leading, spacing: 12) {
                    TextField("Design name", text: $designName)
                        .textFieldStyle(.roundedBorder)
                    Picker("Product", selection: $product) {
                        ForEach(ProductBase.allCases) { base in
                            Text(base.name).tag(base)
                        }
                    }
                    Text(product.optionLabel)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(KPTheme.textSecondary)
                    .onChange(of: product) { newValue in
                        color = newValue.defaultColor
                        size = newValue.defaultSize
                    }
                    ColorSwatchRow(swatches: product.colors, selection: $color)
                    Text(product.variantLabel)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(KPTheme.textSecondary)
                    SizeSelector(sizes: product.sizes, selection: $size)
                }
            }

            GlassCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Artwork & Layers")
                        .font(.headline)
                        .foregroundStyle(KPTheme.textPrimary)
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        Label("Import artwork from Photos", systemImage: "photo.on.rectangle")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(GoldButtonStyle(filled: false))

                    TextField("Custom text", text: $textDraft)
                        .textFieldStyle(.roundedBorder)
                    Button("Add text layer") {
                        let layer = DesignLayer.text(textDraft.isEmpty ? "KALIPRINT" : textDraft)
                        layers.append(layer)
                        selectedLayerID = layer.id
                        Haptics.light()
                    }
                    .buttonStyle(GoldButtonStyle())

                    Text("Emblem stamps")
                        .font(.subheadline.weight(.semibold))
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 72), spacing: 8)], spacing: 8) {
                        ForEach(StampEmblem.allCases) { stamp in
                            Button {
                                let layer = DesignLayer.stamp(stamp)
                                layers.append(layer)
                                selectedLayerID = layer.id
                                Haptics.light()
                            } label: {
                                VStack(spacing: 4) {
                                    Image(systemName: stamp.systemImage)
                                    Text(stamp.title)
                                        .font(.caption2)
                                }
                                .foregroundStyle(KPTheme.gold)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(RoundedRectangle(cornerRadius: 12).fill(KPTheme.elevated))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            if let selected = selectedLayer {
                layerEditor(selected)
            }

            GlassCard {
                VStack(spacing: 10) {
                    Button("Save to Design Locker") { saveDesign() }
                        .buttonStyle(GoldButtonStyle())
                    Button("Export Mockup PNG") { exportMockup(saveToPhotos: true) }
                        .buttonStyle(GoldButtonStyle(filled: false))
                    Button("Add Customized Product to Cart") { addToCart() }
                        .buttonStyle(GoldButtonStyle())
                    Button(attachedToAsk ? "Mockup attached to Ask & Request" : "Attach Mockup to Ask & Request") {
                        attachToAsk()
                    }
                    .buttonStyle(VioletButtonStyle())
                }
            }
        }
    }

    private var selectedLayer: DesignLayer? {
        layers.first(where: { $0.id == selectedLayerID })
    }

    @ViewBuilder
    private func layerEditor(_ layer: DesignLayer) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Selected layer")
                        .font(.headline)
                    Spacer()
                    Button("Delete", role: .destructive) {
                        layers.removeAll { $0.id == layer.id }
                        selectedLayerID = layers.last?.id
                    }
                }
                if layer.kind == .text {
                    TextField("Text", text: binding(for: layer).text)
                    Picker("Font", selection: binding(for: layer).font) {
                        ForEach(StudioFont.allCases) { font in
                            Text(font.rawValue).tag(font)
                        }
                    }
                    Toggle("Bold", isOn: binding(for: layer).isBold)
                    Toggle("Uppercase", isOn: binding(for: layer).isUppercase)
                }
                if layer.kind == .text || layer.kind == .stamp {
                    ColorPicker("Layer color", selection: colorBinding(for: layer))
                }
                Slider(value: binding(for: layer).scale, in: 0.35...3.2) {
                    Text("Scale")
                }
                Slider(value: binding(for: layer).rotationDegrees, in: -180...180) {
                    Text("Rotation")
                }
            }
        }
    }

    private func binding(for layer: DesignLayer) -> Binding<DesignLayer> {
        Binding(
            get: { layers.first(where: { $0.id == layer.id }) ?? layer },
            set: { updated in
                if let index = layers.firstIndex(where: { $0.id == updated.id }) {
                    layers[index] = updated
                }
            }
        )
    }

    private func colorBinding(for layer: DesignLayer) -> Binding<Color> {
        Binding(
            get: { Color(hex: (layers.first(where: { $0.id == layer.id }) ?? layer).colorHex) },
            set: { newColor in
                guard let index = layers.firstIndex(where: { $0.id == layer.id }) else { return }
                layers[index].colorHex = newColor.hexString
            }
        )
    }

    private func applyLaunchIfNeeded() {
        guard let launch = store.studioLaunch else { return }
        product = launch.productBase
        color = launch.color
        size = launch.size
        drop = launch.drop
        if let design = launch.existingDesign {
            load(design)
        } else if let drop, let file = drop.artworkFileName {
            let layer = DesignLayer.artwork(fileName: file)
            layers = [layer]
            selectedLayerID = layer.id
            designName = drop.title
        }
        store.studioLaunch = nil
    }

    private func load(_ design: SavedDesign) {
        product = design.productBase
        color = design.color
        size = design.size
        layers = design.layers
        designName = design.name
        selectedLayerID = design.layers.last?.id
        drop = nil
    }

    private func importArtwork(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        if let data = try? await item.loadTransferable(type: Data.self),
           let image = UIImage(data: data),
           let fileName = store.saveImportedImage(image, prefix: "artwork") {
            await MainActor.run {
                let layer = DesignLayer.artwork(fileName: fileName)
                layers.append(layer)
                selectedLayerID = layer.id
                Haptics.success()
            }
        }
    }

    private func currentDesign(mockup: String?) -> SavedDesign {
        SavedDesign(
            id: UUID(),
            name: designName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? product.name : designName,
            productBase: product,
            color: color,
            size: size,
            layers: layers,
            mockupFileName: mockup,
            createdAt: Date()
        )
    }

    private func renderMockup() -> UIImage? {
        MockupRenderer.render(product: product, swatch: color, layers: layers, store: store)
    }

    private func saveDesign() {
        let mockupName = renderMockup().flatMap { store.saveMockup($0) }
        store.saveDesign(currentDesign(mockup: mockupName))
        Haptics.success()
        exportMessage = "Design saved to your Design Locker."
    }

    private func exportMockup(saveToPhotos: Bool) {
        guard let image = renderMockup() else {
            exportMessage = "The mockup could not be rendered."
            return
        }
        _ = store.saveMockup(image)
        if saveToPhotos {
            PhotoLibrarySaver.save(image) { _ in }
        }
        Haptics.success()
        exportMessage = "High-resolution mockup exported. If Photos access is allowed, it was also saved to your library."
    }

    private func addToCart() {
        let mockupName = renderMockup().flatMap { store.saveMockup($0) }
        let design = currentDesign(mockup: mockupName)
        store.saveDesign(design)
        store.addToCart(
            product: product,
            color: color,
            size: size,
            drop: drop,
            design: design,
            mockupFileName: mockupName,
            unitPrice: drop?.price ?? product.price
        )
        exportMessage = "Customized physical product added to Cart."
    }

    private func attachToAsk() {
        let mockupName = renderMockup().flatMap { store.saveMockup($0) }
        store.pendingAskMockupFileName = mockupName
        store.selectedTab = .ask
        attachedToAsk = true
        Haptics.success()
    }
}

struct InteractiveMockupCanvas: View {
    let product: ProductBase
    let swatch: ProductSwatch
    @Binding var layers: [DesignLayer]
    @Binding var selectedLayerID: UUID?

    var body: some View {
        ProductMockupView(
            product: product,
            swatch: swatch,
            layers: layers,
            compact: false,
            interactive: false
        )
        .overlay {
            GeometryReader { geo in
                let side = min(geo.size.width, geo.size.height)
                let zone = zoneSize(side: side)
                ZStack {
                    ForEach(layers) { layer in
                        InteractiveLayerHandle(
                            layer: binding(for: layer),
                            isSelected: selectedLayerID == layer.id,
                            zone: zone,
                            onSelect: { selectedLayerID = layer.id }
                        )
                    }
                }
                .frame(width: zone.width, height: zone.height)
                .position(x: geo.size.width / 2 + zoneOffset(side: side).width,
                          y: geo.size.height / 2 + zoneOffset(side: side).height)
            }
        }
    }

    private func binding(for layer: DesignLayer) -> Binding<DesignLayer> {
        Binding(
            get: { layers.first(where: { $0.id == layer.id }) ?? layer },
            set: { updated in
                if let index = layers.firstIndex(where: { $0.id == updated.id }) {
                    layers[index] = updated
                }
            }
        )
    }

    private func zoneSize(side: CGFloat) -> CGSize {
        switch product.mockupStyle {
        case .hoodie, .tee, .crew:
            return CGSize(width: side * 0.34, height: side * 0.34)
        case .sticker, .holoSticker:
            return CGSize(width: side * 0.46, height: side * 0.46)
        case .tote:
            return CGSize(width: side * 0.38, height: side * 0.36)
        case .phone:
            return CGSize(width: side * 0.34, height: side * 0.58)
        case .mug:
            return CGSize(width: side * 0.32, height: side * 0.34)
        case .poster, .canvas:
            return CGSize(width: side * 0.46, height: side * 0.62)
        case .hat:
            return CGSize(width: side * 0.28, height: side * 0.18)
        case .print3D, .deskGear, .lampDecor, .keychain, .resin, .giftSet:
            return CGSize(width: side * 0.34, height: side * 0.28)
        }
    }

    private func zoneOffset(side: CGFloat) -> CGSize {
        switch product.mockupStyle {
        case .hoodie: return CGSize(width: 0, height: side * 0.04)
        case .tee, .crew: return CGSize(width: 0, height: side * 0.02)
        case .tote: return CGSize(width: 0, height: side * 0.08)
        case .phone: return CGSize(width: 0, height: side * 0.04)
        case .mug: return CGSize(width: -side * 0.06, height: 0)
        case .hat: return CGSize(width: 0, height: -side * 0.02)
        case .print3D, .deskGear, .lampDecor, .keychain, .resin, .giftSet:
            return CGSize(width: 0, height: side * 0.02)
        case .sticker, .holoSticker, .poster, .canvas:
            return .zero
        }
    }
}

struct InteractiveLayerHandle: View {
    @Binding var layer: DesignLayer
    let isSelected: Bool
    let zone: CGSize
    let onSelect: () -> Void

    @State private var dragStart: CGSize = .zero
    @State private var scaleStart: Double = 1
    @State private var rotationStart: Double = 0
    @State private var dragging = false
    @State private var scaling = false
    @State private var rotating = false

    var body: some View {
        Color.clear
            .frame(width: max(zone.width * 0.72, 44), height: max(zone.height * 0.72, 44))
            .contentShape(Rectangle())
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(KPTheme.gold.opacity(0.9), lineWidth: 1.5)
                }
            }
            .scaleEffect(layer.scale)
            .rotationEffect(.degrees(layer.rotationDegrees))
            .offset(x: layer.offsetX, y: layer.offsetY)
            .gesture(dragGesture)
            .simultaneousGesture(magnifyGesture)
            .simultaneousGesture(rotateGesture)
            .onTapGesture {
                onSelect()
                Haptics.selection()
            }
    }

    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                if !dragging {
                    dragging = true
                    dragStart = CGSize(width: layer.offsetX, height: layer.offsetY)
                    onSelect()
                }
                layer.offsetX = dragStart.width + value.translation.width
                layer.offsetY = dragStart.height + value.translation.height
            }
            .onEnded { _ in dragging = false }
    }

    private var magnifyGesture: some Gesture {
        MagnificationGesture()
            .onChanged { value in
                if !scaling {
                    scaling = true
                    scaleStart = layer.scale
                    onSelect()
                }
                layer.scale = min(max(scaleStart * value, 0.35), 3.2)
            }
            .onEnded { _ in scaling = false }
    }

    private var rotateGesture: some Gesture {
        RotationGesture()
            .onChanged { value in
                if !rotating {
                    rotating = true
                    rotationStart = layer.rotationDegrees
                    onSelect()
                }
                layer.rotationDegrees = rotationStart + value.degrees
            }
            .onEnded { _ in rotating = false }
    }
}

extension Color {
    var hexString: String {
        let ui = UIColor(self)
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        return String(format: "%02X%02X%02X", Int(r * 255), Int(g * 255), Int(b * 255))
    }
}
