import SwiftUI
import UIKit

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 34, weight: .semibold))
                .foregroundStyle(KPTheme.gold)
                .padding(16)
                .background(Circle().fill(KPTheme.gold.opacity(0.12)))
            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundStyle(KPTheme.textPrimary)
                .multilineTextAlignment(.center)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(KPTheme.textSecondary)
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(GoldButtonStyle())
                    .padding(.top, 6)
            }
        }
        .padding(24)
        .frame(maxWidth: 460)
    }
}

struct SectionHeader: View {
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundStyle(KPTheme.textPrimary)
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(KPTheme.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct StatusChip: View {
    let text: String
    var tint: Color = KPTheme.gold

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .foregroundStyle(tint)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().fill(tint.opacity(0.14)))
            .overlay(Capsule().stroke(tint.opacity(0.35), lineWidth: 1))
    }
}

struct ColorSwatchRow: View {
    let swatches: [ProductSwatch]
    @Binding var selection: ProductSwatch

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(swatches) { swatch in
                    Button {
                        selection = swatch
                        Haptics.selection()
                    } label: {
                        VStack(spacing: 6) {
                            Circle()
                                .fill(swatch.color)
                                .frame(width: 28, height: 28)
                                .overlay(
                                    Circle()
                                        .stroke(selection.id == swatch.id ? KPTheme.gold : Color.white.opacity(0.2), lineWidth: selection.id == swatch.id ? 2.5 : 1)
                                )
                            Text(swatch.name)
                                .font(.caption2)
                                .foregroundStyle(selection.id == swatch.id ? KPTheme.gold : KPTheme.textMuted)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

struct SizeSelector: View {
    let sizes: [String]
    @Binding var selection: String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(sizes, id: \.self) { size in
                    Button {
                        selection = size
                        Haptics.selection()
                    } label: {
                        Text(size)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(selection == size ? KPTheme.obsidian : KPTheme.textPrimary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                Capsule().fill(selection == size ? KPTheme.gold : KPTheme.elevated)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

struct StoredImageView: View {
    let fileName: String?
    var contentMode: ContentMode = .fill

    @EnvironmentObject private var store: AppStore

    var body: some View {
        Group {
            if let image = store.image(named: fileName) {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
            } else {
                ZStack {
                    KPTheme.elevated
                    Image(systemName: "photo")
                        .foregroundStyle(KPTheme.textMuted)
                }
            }
        }
    }
}

struct AdaptiveGrid<Content: View>: View {
    @Environment(\.horizontalSizeClass) private var sizeClass
    let minWidth: CGFloat
    @ViewBuilder var content: () -> Content

    var body: some View {
        let columns = [GridItem(.adaptive(minimum: sizeClass == .regular ? minWidth : minWidth * 0.86), spacing: 14)]
        LazyVGrid(columns: columns, spacing: 14) {
            content()
        }
    }
}

enum PhotoLibrarySaver {
    static func save(_ image: UIImage, completion: @escaping (Bool) -> Void) {
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        completion(true)
    }
}
