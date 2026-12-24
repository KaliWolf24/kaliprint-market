import SwiftUI

struct DesignLockerView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    var onOpen: (SavedDesign) -> Void

    var body: some View {
        NavigationStack {
            Group {
                if store.designs.isEmpty {
                    EmptyStateView(
                        icon: "lock.rectangle.stack",
                        title: "Design Locker is empty",
                        message: "Save a mockup from Design Studio and it will stay here on this device."
                    )
                } else {
                    ScrollView {
                        AdaptiveGrid(minWidth: 180) {
                            ForEach(store.designs) { design in
                                GlassCard(padding: 12) {
                                    VStack(alignment: .leading, spacing: 8) {
                                        if design.mockupFileName != nil {
                                            StoredImageView(fileName: design.mockupFileName)
                                                .frame(height: 140)
                                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                        } else {
                                            ProductMockupView(
                                                product: design.productBase,
                                                swatch: design.color,
                                                layers: design.layers,
                                                compact: true
                                            )
                                            .frame(height: 140)
                                        }
                                        Text(design.name)
                                            .font(.headline)
                                            .foregroundStyle(KPTheme.textPrimary)
                                        Text(design.productBase.name)
                                            .font(.caption)
                                            .foregroundStyle(KPTheme.textSecondary)
                                        HStack {
                                            Button("Open") { onOpen(design) }
                                                .buttonStyle(GoldButtonStyle())
                                            Button("Delete", role: .destructive) {
                                                store.deleteDesign(design)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        .padding(18)
                    }
                }
            }
            .navigationTitle("Design Locker")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .kpScreen()
        }
    }
}
