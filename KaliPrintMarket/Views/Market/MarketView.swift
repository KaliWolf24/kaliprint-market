import SwiftUI

struct MarketView: View {
    @EnvironmentObject private var store: AppStore
    @State private var search = ""
    @State private var filter: StorefrontFilter = .all
    @State private var selectedProduct: ProductBase?

    private var filteredProducts: [ProductBase] {
        ProductBase.allCases.filter { product in
            let matchesFilter: Bool = {
                switch filter {
                case .all: return true
                case .creatorDrops: return false
                default: return product.storefrontFilter == filter
                }
            }()
            let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
            let matchesSearch = query.isEmpty
                || product.name.localizedCaseInsensitiveContains(query)
                || product.blurb.localizedCaseInsensitiveContains(query)
                || product.optionSummary.localizedCaseInsensitiveContains(query)
            return matchesFilter && matchesSearch
        }
    }

    private var filteredDrops: [CreatorDrop] {
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return store.drops.filter { drop in
            let matchesSearch = query.isEmpty
                || drop.title.localizedCaseInsensitiveContains(query)
                || drop.details.localizedCaseInsensitiveContains(query)
                || drop.category.localizedCaseInsensitiveContains(query)
                || drop.materialDetails.localizedCaseInsensitiveContains(query)
            let matchesFilter: Bool = {
                switch filter {
                case .all, .creatorDrops:
                    return true
                case .print3D:
                    return drop.kind == .print3D
                case .artsCrafts:
                    return drop.kind == .artsCrafts
                case .apparel:
                    return drop.kind == .podMerch || drop.kind == .printOnDemand
                        ? drop.baseProducts.contains(where: { $0.category == .apparel }) || drop.category.localizedCaseInsensitiveContains("apparel") || drop.category.localizedCaseInsensitiveContains("shirt")
                        : false
                case .stickersMerch:
                    return drop.kind == .podMerch || drop.kind == .printOnDemand
                        ? drop.baseProducts.contains(where: { $0.category == .stickersMerch }) || drop.category.localizedCaseInsensitiveContains("sticker")
                        : false
                }
            }()
            return matchesSearch && matchesFilter
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    searchBar
                    categoryPills
                    if filter != .creatorDrops {
                        catalogSection
                    }
                    if filter == .all || filter == .creatorDrops || !filteredDrops.isEmpty {
                        dropsSection
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 28)
            }
            .navigationTitle("KaliPrint Market")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(KPTheme.obsidian.opacity(0.9), for: .navigationBar)
            .sheet(item: $selectedProduct) { product in
                ProductDetailView(product: product)
                    .environmentObject(store)
            }
        }
        .kpScreen()
    }

    private var header: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Three physical product lines")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(KPTheme.gold)
                    .textCase(.uppercase)
                Text("Bambu Lab 3D prints, handmade crafts, and customizable merch.")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(KPTheme.textPrimary)
                Text("Choose filament, material, or garment options, then check out physical goods with a shipping address.")
                    .font(.subheadline)
                    .foregroundStyle(KPTheme.textSecondary)
            }
        }
        .padding(.top, 8)
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(KPTheme.textMuted)
            TextField("Search products and drops", text: $search)
                .textInputAutocapitalization(.never)
                .foregroundStyle(KPTheme.textPrimary)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(KPTheme.elevated)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(KPTheme.stroke, lineWidth: 1)
                )
        )
    }

    private var categoryPills: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(StorefrontFilter.allCases) { item in
                    Button {
                        filter = item
                        Haptics.selection()
                    } label: {
                        Text(item.rawValue)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(filter == item ? KPTheme.obsidian : KPTheme.textPrimary)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(filter == item ? KPTheme.gold : KPTheme.elevated))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var dropsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                title: "Creator Drops",
                subtitle: "Finished 3D prints, crafts, and merch published from Creator Hub."
            )
            if filteredDrops.isEmpty {
                GlassCard {
                    EmptyStateView(
                        icon: "sparkles",
                        title: "No drops published yet",
                        message: "When Katie publishes a finished 3D print, handmade piece, or merch listing from Creator Hub, it will show up here."
                    )
                    .frame(maxWidth: .infinity)
                }
            } else {
                AdaptiveGrid(minWidth: 220) {
                    ForEach(filteredDrops) { drop in
                        DropCard(drop: drop)
                    }
                }
            }
        }
    }

    private var catalogSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                title: catalogTitle,
                subtitle: catalogSubtitle
            )
            if filteredProducts.isEmpty {
                GlassCard {
                    EmptyStateView(
                        icon: "magnifyingglass",
                        title: "No matching products",
                        message: "Try another search or category."
                    )
                    .frame(maxWidth: .infinity)
                }
            } else {
                AdaptiveGrid(minWidth: 170) {
                    ForEach(filteredProducts) { product in
                        Button {
                            selectedProduct = product
                            Haptics.light()
                        } label: {
                            ProductCard(product: product)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var catalogTitle: String {
        switch filter {
        case .all: return "Shop the catalog"
        case .print3D: return "3D Printed Products"
        case .artsCrafts: return "Handmade Arts & Crafts"
        case .apparel: return "Shirts & Apparel"
        case .stickersMerch: return "Stickers & Merch"
        case .creatorDrops: return "Creator Drops"
        }
    }

    private var catalogSubtitle: String {
        switch filter {
        case .print3D:
            return "Printed on Bambu Lab printers with studio filament finishes."
        case .artsCrafts:
            return "Painted canvas, resin pieces, and handmade gift sets."
        case .apparel:
            return "Tees, hoodies, crewnecks, and hats ready for Design Studio."
        case .stickersMerch:
            return "Stickers, totes, cases, mugs, and posters ready to customize."
        default:
            return "Physical goods with filament, material, or garment options."
        }
    }
}

struct ProductCard: View {
    let product: ProductBase

    var body: some View {
        GlassCard(padding: 12) {
            VStack(alignment: .leading, spacing: 10) {
                ProductMockupView(product: product, swatch: product.defaultColor, compact: true)
                    .frame(height: 150)
                StatusChip(text: product.line.rawValue, tint: product.line == .print3D ? KPTheme.violet : KPTheme.gold)
                Text(product.name)
                    .font(.headline)
                    .foregroundStyle(KPTheme.textPrimary)
                    .lineLimit(2)
                Text(product.optionSummary)
                    .font(.caption)
                    .foregroundStyle(KPTheme.textSecondary)
                    .lineLimit(2)
                Text(product.sizes.prefix(3).joined(separator: " · "))
                    .font(.caption2)
                    .foregroundStyle(KPTheme.textMuted)
                    .lineLimit(1)
                Text(product.price.currencyString)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(KPTheme.gold)
            }
        }
    }
}

struct DropCard: View {
    @EnvironmentObject private var store: AppStore
    let drop: CreatorDrop
    @State private var showDetail = false

    var body: some View {
        Button {
            showDetail = true
            Haptics.light()
        } label: {
            GlassCard(padding: 12) {
                VStack(alignment: .leading, spacing: 10) {
                    ZStack {
                        if drop.artworkFileName != nil {
                            StoredImageView(fileName: drop.artworkFileName)
                        } else if let base = drop.baseProducts.first {
                            ProductMockupView(product: base, swatch: base.defaultColor, compact: true)
                        } else {
                            KPTheme.elevated
                        }
                    }
                    .frame(height: 150)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                    HStack {
                        StatusChip(text: drop.kind.rawValue, tint: drop.isPhysical ? KPTheme.gold : KPTheme.violet)
                        StatusChip(text: drop.fulfillment.rawValue, tint: drop.fulfillment == .readyToShip ? KPTheme.success : KPTheme.ice)
                    }
                    Text(drop.title)
                        .font(.headline)
                        .foregroundStyle(KPTheme.textPrimary)
                        .lineLimit(2)
                    if !drop.materialDetails.isEmpty {
                        Text(drop.materialDetails)
                            .font(.caption)
                            .foregroundStyle(KPTheme.textSecondary)
                            .lineLimit(2)
                    }
                    Text(drop.isPhysical ? drop.price.currencyString : "Request in Ask & Request")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(drop.isPhysical ? KPTheme.gold : KPTheme.ice)
                }
            }
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showDetail) {
            DropDetailView(drop: drop)
                .environmentObject(store)
        }
    }
}
