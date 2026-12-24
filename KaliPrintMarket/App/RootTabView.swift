import SwiftUI

struct RootTabView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        TabView(selection: $store.selectedTab) {
            MarketView()
                .tabItem { Label("Market", systemImage: "bag.fill") }
                .tag(AppTab.market)

            DesignStudioView()
                .tabItem { Label("Studio", systemImage: "paintbrush.pointed.fill") }
                .tag(AppTab.studio)

            AskRequestView()
                .tabItem { Label("Ask", systemImage: "bubble.left.and.bubble.right.fill") }
                .tag(AppTab.ask)

            CartOrdersView()
                .tabItem { Label("Cart", systemImage: "cart.fill") }
                .badge(store.cartCount)
                .tag(AppTab.cart)

            CreatorHubView()
                .tabItem { Label("Creator", systemImage: "sparkles") }
                .tag(AppTab.creator)
        }
        .toolbarBackground(KPTheme.charcoal.opacity(0.94), for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
    }
}
