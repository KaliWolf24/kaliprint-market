import SwiftUI

@main
struct KaliPrintMarketApp: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(store)
                .kpScreen()
        }
    }
}
