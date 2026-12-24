import SwiftUI

struct ProductDetailView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let product: ProductBase
    @State private var color: ProductSwatch
    @State private var size: String
    @State private var added = false

    init(product: ProductBase) {
        self.product = product
        _color = State(initialValue: product.defaultColor)
        _size = State(initialValue: product.defaultSize)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ProductMockupView(product: product, swatch: color)
                        .frame(maxWidth: 520)
                        .frame(maxWidth: .infinity)

                    Text(product.name)
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(KPTheme.textPrimary)
                    Text(product.price.currencyString)
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(KPTheme.gold)
                    Text(product.blurb)
                        .font(.body)
                        .foregroundStyle(KPTheme.textSecondary)

                    GlassCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Color")
                                .font(.headline)
                                .foregroundStyle(KPTheme.textPrimary)
                            ColorSwatchRow(swatches: product.colors, selection: $color)
                            Text("Size / Variant")
                                .font(.headline)
                                .foregroundStyle(KPTheme.textPrimary)
                            SizeSelector(sizes: product.sizes, selection: $size)
                        }
                    }

                    Button("Open in Design Studio") {
                        store.openStudio(product: product, color: color, size: size)
                        dismiss()
                    }
                    .buttonStyle(GoldButtonStyle())

                    Button(added ? "Added to Cart" : "Add Configured Item to Cart") {
                        store.addToCart(product: product, color: color, size: size)
                        added = true
                    }
                    .buttonStyle(GoldButtonStyle(filled: false))
                }
                .padding(18)
            }
            .navigationTitle(product.category.rawValue)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .kpScreen()
        }
    }
}

struct DropDetailView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let drop: CreatorDrop
    @State private var selectedBase: ProductBase
    @State private var color: ProductSwatch
    @State private var size: String

    init(drop: CreatorDrop) {
        self.drop = drop
        let base = drop.baseProducts.first ?? .heavyweightTee
        _selectedBase = State(initialValue: base)
        _color = State(initialValue: base.defaultColor)
        _size = State(initialValue: base.defaultSize)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if drop.artworkFileName != nil {
                        StoredImageView(fileName: drop.artworkFileName, contentMode: .fit)
                            .frame(maxHeight: 280)
                            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    } else {
                        ProductMockupView(product: selectedBase, swatch: color)
                    }

                    StatusChip(text: drop.kind.rawValue, tint: drop.isPhysical ? KPTheme.gold : KPTheme.violet)
                    Text(drop.title)
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(KPTheme.textPrimary)
                    Text(drop.details)
                        .foregroundStyle(KPTheme.textSecondary)

                    if drop.isPhysical {
                        Text(drop.price.currencyString)
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(KPTheme.gold)

                        if !drop.baseProducts.isEmpty {
                            GlassCard {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Product base")
                                        .font(.headline)
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack {
                                            ForEach(drop.baseProducts) { base in
                                                Button(base.name) {
                                                    selectedBase = base
                                                    color = base.defaultColor
                                                    size = base.defaultSize
                                                    Haptics.selection()
                                                }
                                                .font(.subheadline.weight(.semibold))
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 8)
                                                .background(Capsule().fill(selectedBase == base ? KPTheme.gold : KPTheme.elevated))
                                                .foregroundStyle(selectedBase == base ? KPTheme.obsidian : KPTheme.textPrimary)
                                            }
                                        }
                                    }
                                    ColorSwatchRow(swatches: selectedBase.colors, selection: $color)
                                    SizeSelector(sizes: selectedBase.sizes, selection: $size)
                                }
                            }

                            Button("Customize in Design Studio") {
                                store.openStudio(product: selectedBase, color: color, size: size, drop: drop)
                                dismiss()
                            }
                            .buttonStyle(GoldButtonStyle())

                            Button("Add to Cart") {
                                store.addToCart(
                                    product: selectedBase,
                                    color: color,
                                    size: size,
                                    drop: drop,
                                    unitPrice: drop.price
                                )
                            }
                            .buttonStyle(GoldButtonStyle(filled: false))
                        }
                    } else {
                        GlassCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Custom content stays in Ask & Request")
                                    .font(.headline)
                                    .foregroundStyle(KPTheme.textPrimary)
                                Text("This listing is a custom content request, so there is no in-app digital checkout. Send Katie a question or commission from the Ask tab.")
                                    .font(.subheadline)
                                    .foregroundStyle(KPTheme.textSecondary)
                            }
                        }
                        Button("Ask about this drop") {
                            store.selectedTab = .ask
                            dismiss()
                        }
                        .buttonStyle(VioletButtonStyle())
                    }
                }
                .padding(18)
            }
            .navigationTitle("Creator Drop")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .kpScreen()
        }
    }
}
