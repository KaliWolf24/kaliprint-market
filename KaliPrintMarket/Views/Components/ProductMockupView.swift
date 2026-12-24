import SwiftUI
import UIKit

struct ProductMockupView: View {
    let product: ProductBase
    let swatch: ProductSwatch
    var layers: [DesignLayer] = []
    var compact: Bool = false
    var interactive: Bool = false
    var selectedLayerID: UUID? = nil
    var onSelectLayer: ((UUID) -> Void)? = nil
    var onUpdateLayer: ((DesignLayer) -> Void)? = nil

    @EnvironmentObject private var store: AppStore

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            ZStack {
                RoundedRectangle(cornerRadius: compact ? 18 : 28, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [KPTheme.elevated, KPTheme.charcoal],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                productBody(side: side)
                    .shadow(color: .black.opacity(0.35), radius: 18, y: 10)

                printZone(side: side)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    @ViewBuilder
    private func productBody(side: CGFloat) -> some View {
        let tint = swatch.color
        switch product {
        case .oversizedHoodie:
            HoodieShape()
                .fill(tint)
                .overlay(HoodieShape().stroke(Color.white.opacity(0.12), lineWidth: 1))
                .overlay(alignment: .top) {
                    Capsule()
                        .fill(tint.opacity(0.7))
                        .frame(width: side * 0.18, height: side * 0.08)
                        .offset(y: side * 0.10)
                }
                .frame(width: side * 0.78, height: side * 0.82)
        case .heavyweightTee:
            TeeShape()
                .fill(tint)
                .overlay(TeeShape().stroke(Color.white.opacity(0.12), lineWidth: 1))
                .frame(width: side * 0.78, height: side * 0.80)
        case .fleeceCrewneck:
            CrewShape()
                .fill(tint)
                .overlay(CrewShape().stroke(Color.white.opacity(0.12), lineWidth: 1))
                .frame(width: side * 0.78, height: side * 0.80)
        case .stickerPack:
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(tint)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color.white.opacity(0.35), lineWidth: 2)
                )
                .frame(width: side * 0.62, height: side * 0.62)
                .rotationEffect(.degrees(-6))
        case .toteBag:
            ToteShape()
                .fill(tint)
                .overlay(ToteShape().stroke(Color.white.opacity(0.14), lineWidth: 1))
                .frame(width: side * 0.62, height: side * 0.78)
        case .phoneCase:
            RoundedRectangle(cornerRadius: side * 0.08, style: .continuous)
                .fill(tint)
                .overlay(
                    RoundedRectangle(cornerRadius: side * 0.08, style: .continuous)
                        .stroke(Color.white.opacity(0.2), lineWidth: 3)
                )
                .overlay(alignment: .top) {
                    Capsule()
                        .fill(Color.black.opacity(0.35))
                        .frame(width: side * 0.16, height: side * 0.035)
                        .padding(.top, side * 0.05)
                }
                .frame(width: side * 0.46, height: side * 0.82)
        case .ceramicMug:
            MugShape()
                .fill(tint)
                .overlay(MugShape().stroke(Color.white.opacity(0.16), lineWidth: 1))
                .frame(width: side * 0.70, height: side * 0.62)
        case .artPoster:
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(tint)
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .stroke(KPTheme.gold.opacity(0.35), lineWidth: 8)
                )
                .frame(width: side * 0.58, height: side * 0.78)
        case .dadHat:
            HatShape()
                .fill(tint)
                .overlay(HatShape().stroke(Color.white.opacity(0.14), lineWidth: 1))
                .frame(width: side * 0.78, height: side * 0.52)
        case .custom3DPrint:
            Print3DShape()
                .fill(tint)
                .overlay(Print3DShape().stroke(Color.white.opacity(0.18), lineWidth: 1))
                .frame(width: side * 0.58, height: side * 0.62)
        }
    }

    private func printZone(side: CGFloat) -> some View {
        let zone = printZoneSize(side: side)
        return ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(interactive ? KPTheme.gold.opacity(0.35) : Color.clear, style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
            ForEach(layers) { layer in
                layerView(layer, zone: zone)
            }
        }
        .frame(width: zone.width, height: zone.height)
        .clipped()
        .offset(printZoneOffset(side: side))
    }

    @ViewBuilder
    private func layerView(_ layer: DesignLayer, zone: CGSize) -> some View {
        let content = layerContent(layer, zone: zone)
            .scaleEffect(layer.scale)
            .rotationEffect(.degrees(layer.rotationDegrees))
            .offset(x: layer.offsetX, y: layer.offsetY)
            .overlay {
                if interactive && selectedLayerID == layer.id {
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(KPTheme.gold, lineWidth: 1.5)
                        .scaleEffect(layer.scale)
                        .rotationEffect(.degrees(layer.rotationDegrees))
                        .offset(x: layer.offsetX, y: layer.offsetY)
                }
            }

        if interactive {
            content
                .gesture(layerGesture(layer))
                .onTapGesture {
                    onSelectLayer?(layer.id)
                    Haptics.selection()
                }
        } else {
            content
        }
    }

    @ViewBuilder
    private func layerContent(_ layer: DesignLayer, zone: CGSize) -> some View {
        switch layer.kind {
        case .artwork:
            if let image = store.image(named: layer.artworkFileName) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: zone.width * 0.72, height: zone.height * 0.72)
            } else {
                Image(systemName: "photo")
                    .font(.largeTitle)
                    .foregroundStyle(KPTheme.gold)
            }
        case .text:
            Text(layer.isUppercase ? layer.text.uppercased() : layer.text)
                .font(layer.font.font(size: 22, bold: layer.isBold))
                .foregroundStyle(Color(hex: layer.colorHex))
                .multilineTextAlignment(.center)
                .frame(maxWidth: zone.width * 0.86)
        case .stamp:
            Image(systemName: layer.stamp?.systemImage ?? "diamond.fill")
                .font(.system(size: 42, weight: .semibold))
                .foregroundStyle(Color(hex: layer.colorHex))
        }
    }

    private func layerGesture(_ layer: DesignLayer) -> some Gesture {
        let drag = DragGesture()
            .onChanged { value in
                var updated = layer
                updated.offsetX = layer.offsetX + value.translation.width
                updated.offsetY = layer.offsetY + value.translation.height
                onSelectLayer?(layer.id)
                onUpdateLayer?(updated)
            }
        let magnify = MagnificationGesture()
            .onChanged { value in
                var updated = layer
                updated.scale = min(max(layer.scale * value, 0.35), 3.2)
                onSelectLayer?(layer.id)
                onUpdateLayer?(updated)
            }
        let rotate = RotationGesture()
            .onChanged { value in
                var updated = layer
                updated.rotationDegrees = layer.rotationDegrees + value.degrees
                onSelectLayer?(layer.id)
                onUpdateLayer?(updated)
            }
        return drag.simultaneously(with: magnify).simultaneously(with: rotate)
    }

    private func printZoneSize(side: CGFloat) -> CGSize {
        switch product {
        case .oversizedHoodie, .heavyweightTee, .fleeceCrewneck:
            return CGSize(width: side * 0.34, height: side * 0.34)
        case .stickerPack:
            return CGSize(width: side * 0.46, height: side * 0.46)
        case .toteBag:
            return CGSize(width: side * 0.38, height: side * 0.36)
        case .phoneCase:
            return CGSize(width: side * 0.34, height: side * 0.58)
        case .ceramicMug:
            return CGSize(width: side * 0.32, height: side * 0.34)
        case .artPoster:
            return CGSize(width: side * 0.46, height: side * 0.62)
        case .dadHat:
            return CGSize(width: side * 0.28, height: side * 0.18)
        case .custom3DPrint:
            return CGSize(width: side * 0.34, height: side * 0.28)
        }
    }

    private func printZoneOffset(side: CGFloat) -> CGSize {
        switch product {
        case .oversizedHoodie:
            return CGSize(width: 0, height: side * 0.04)
        case .heavyweightTee, .fleeceCrewneck:
            return CGSize(width: 0, height: side * 0.02)
        case .stickerPack:
            return .zero
        case .toteBag:
            return CGSize(width: 0, height: side * 0.08)
        case .phoneCase:
            return CGSize(width: 0, height: side * 0.04)
        case .ceramicMug:
            return CGSize(width: -side * 0.06, height: 0)
        case .artPoster:
            return .zero
        case .dadHat:
            return CGSize(width: 0, height: -side * 0.02)
        case .custom3DPrint:
            return CGSize(width: 0, height: side * 0.02)
        }
    }
}

struct HoodieShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: w * 0.28, y: h * 0.16))
        path.addQuadCurve(to: CGPoint(x: w * 0.72, y: h * 0.16), control: CGPoint(x: w * 0.50, y: h * 0.02))
        path.addLine(to: CGPoint(x: w * 0.92, y: h * 0.28))
        path.addLine(to: CGPoint(x: w * 0.80, y: h * 0.38))
        path.addLine(to: CGPoint(x: w * 0.78, y: h * 0.92))
        path.addLine(to: CGPoint(x: w * 0.22, y: h * 0.92))
        path.addLine(to: CGPoint(x: w * 0.20, y: h * 0.38))
        path.addLine(to: CGPoint(x: w * 0.08, y: h * 0.28))
        path.closeSubpath()
        return path
    }
}

struct TeeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: w * 0.34, y: h * 0.12))
        path.addQuadCurve(to: CGPoint(x: w * 0.66, y: h * 0.12), control: CGPoint(x: w * 0.50, y: h * 0.20))
        path.addLine(to: CGPoint(x: w * 0.92, y: h * 0.22))
        path.addLine(to: CGPoint(x: w * 0.80, y: h * 0.36))
        path.addLine(to: CGPoint(x: w * 0.76, y: h * 0.92))
        path.addLine(to: CGPoint(x: w * 0.24, y: h * 0.92))
        path.addLine(to: CGPoint(x: w * 0.20, y: h * 0.36))
        path.addLine(to: CGPoint(x: w * 0.08, y: h * 0.22))
        path.closeSubpath()
        return path
    }
}

struct CrewShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: w * 0.32, y: h * 0.14))
        path.addQuadCurve(to: CGPoint(x: w * 0.68, y: h * 0.14), control: CGPoint(x: w * 0.50, y: h * 0.22))
        path.addLine(to: CGPoint(x: w * 0.90, y: h * 0.26))
        path.addLine(to: CGPoint(x: w * 0.78, y: h * 0.40))
        path.addLine(to: CGPoint(x: w * 0.76, y: h * 0.92))
        path.addLine(to: CGPoint(x: w * 0.24, y: h * 0.92))
        path.addLine(to: CGPoint(x: w * 0.22, y: h * 0.40))
        path.addLine(to: CGPoint(x: w * 0.10, y: h * 0.26))
        path.closeSubpath()
        return path
    }
}

struct ToteShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: w * 0.18, y: h * 0.28))
        path.addLine(to: CGPoint(x: w * 0.82, y: h * 0.28))
        path.addLine(to: CGPoint(x: w * 0.88, y: h * 0.92))
        path.addLine(to: CGPoint(x: w * 0.12, y: h * 0.92))
        path.closeSubpath()
        path.move(to: CGPoint(x: w * 0.32, y: h * 0.28))
        path.addQuadCurve(to: CGPoint(x: w * 0.68, y: h * 0.28), control: CGPoint(x: w * 0.50, y: h * 0.04))
        return path
    }
}

struct MugShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.addRoundedRect(in: CGRect(x: w * 0.12, y: h * 0.16, width: w * 0.58, height: h * 0.70), cornerSize: CGSize(width: 16, height: 16))
        path.addRoundedRect(in: CGRect(x: w * 0.66, y: h * 0.30, width: w * 0.22, height: h * 0.38), cornerSize: CGSize(width: 18, height: 18))
        return path
    }
}

struct HatShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.addEllipse(in: CGRect(x: w * 0.18, y: h * 0.18, width: w * 0.64, height: h * 0.58))
        path.addEllipse(in: CGRect(x: w * 0.08, y: h * 0.58, width: w * 0.84, height: h * 0.28))
        return path
    }
}

struct Print3DShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.08))
        path.addLine(to: CGPoint(x: w * 0.88, y: h * 0.28))
        path.addLine(to: CGPoint(x: w * 0.88, y: h * 0.70))
        path.addLine(to: CGPoint(x: w * 0.50, y: h * 0.92))
        path.addLine(to: CGPoint(x: w * 0.12, y: h * 0.70))
        path.addLine(to: CGPoint(x: w * 0.12, y: h * 0.28))
        path.closeSubpath()
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.08))
        path.addLine(to: CGPoint(x: w * 0.50, y: h * 0.50))
        path.addLine(to: CGPoint(x: w * 0.88, y: h * 0.28))
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.50))
        path.addLine(to: CGPoint(x: w * 0.12, y: h * 0.28))
        path.move(to: CGPoint(x: w * 0.50, y: h * 0.50))
        path.addLine(to: CGPoint(x: w * 0.50, y: h * 0.92))
        return path
    }
}

enum MockupRenderer {
    static func render(product: ProductBase, swatch: ProductSwatch, layers: [DesignLayer], store: AppStore) -> UIImage? {
        let view = ProductMockupView(product: product, swatch: swatch, layers: layers, compact: false, interactive: false)
            .environmentObject(store)
            .frame(width: 1024, height: 1024)
            .background(KPTheme.obsidian)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2
        return renderer.uiImage
    }
}
