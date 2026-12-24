import SwiftUI

struct MarketView: View {
    @EnvironmentObject private var store: AppStore
    @State private var search = ""
    @State private var category: ProductCategory = .all
    @State private var selectedProduct: ProductBase?

    private var filteredProducts: [ProductBase] {
        ProductBase.allCases.filter { product in
            let matchesCategory = category == .all || product.category == category
            let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
            let matchesSearch = query.isEmpty
                || product.name.localizedCaseInsensitiveContains(query)
                || product.blurb.localizedCaseInsensitiveContains(query)
            return matchesCategory && matchesSearch
        }
    }

    private var filteredDrops: [CreatorDrop] {
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return store.drops.filter { drop in
            query.isEmpty
                || drop.title.localizedCaseInsensitiveContains(query)
                || drop.details.localizedCaseInsensitiveContains(query)
                || drop.category.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    searchBar
                    categoryPills
                    dropsSection
                    catalogSection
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
                Text("Print-on-demand studio")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(KPTheme.gold)
                    .textCase(.uppercase)
                Text("Physical merch, custom drops, and made-to-order prints.")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(KPTheme.textPrimary)
                Text("Choose a product base, customize it in Design Studio, then check out physical goods with a shipping address.")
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
                ForEach(ProductCategory.allCases) { item in
                    Button {
                        category = item
                        Haptics.selection()
                    } label: {
                        Text(item.rawValue)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(category == item ? KPTheme.obsidian : KPTheme.textPrimary)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(category == item ? KPTheme.gold : KPTheme.elevated))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var dropsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                title: "Creator Drops & Custom Content",
                subtitle: "Designs published from the Creator Hub appear here."
            )
            if filteredDrops.isEmpty {
                GlassCard {
                    EmptyStateView(
                        icon: "sparkles",
                        title: "No drops published yet",
                        message: "When Katie publishes a print-on-demand design or custom content listing from Creator Hub, it will show up here."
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
                title: "Product Bases",
                subtitle: "Ten physical print-on-demand products ready to customize."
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
}

struct ProductCard: View {
    let product: ProductBase

    var body: some View {
        GlassCard(padding: 12) {
            VStack(alignment: .leading, spacing: 10) {
                ProductMockupView(product: product, swatch: product.defaultColor, compact: true)
                    .frame(height: 150)
                Text(product.name)
                    .font(.headline)
                    .foregroundStyle(KPTheme.textPrimary)
                    .lineLimit(2)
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

                    StatusChip(text: drop.kind.rawValue, tint: drop.isPhysical ? KPTheme.gold : KPTheme.violet)
                    Text(drop.title)
                        .font(.headline)
                        .foregroundStyle(KPTheme.textPrimary)
                        .lineLimit(2)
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
