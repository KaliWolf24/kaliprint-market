import PhotosUI
import SwiftUI
import UIKit

struct PublishDropView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var details = ""
    @State private var category = "Apparel"
    @State private var kind: DropKind = .printOnDemand
    @State private var selectedBases: Set<ProductBase> = [.heavyweightTee]
    @State private var priceText = "28"
    @State private var pickerItem: PhotosPickerItem?
    @State private var artwork: UIImage?

    var body: some View {
        NavigationStack {
            Form {
                Section("Listing") {
                    TextField("Title", text: $title)
                    TextField("Category", text: $category)
                    Picker("Type", selection: $kind) {
                        ForEach(DropKind.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    TextEditor(text: $details)
                        .frame(minHeight: 110)
                }

                Section("Artwork") {
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        Label(artwork == nil ? "Choose artwork from Photos" : "Artwork selected", systemImage: "photo")
                    }
                    if let artwork {
                        Image(uiImage: artwork)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 180)
                    }
                }

                if kind == .printOnDemand {
                    Section("Physical product bases") {
                        ForEach(ProductBase.allCases) { base in
                            Toggle(base.name, isOn: Binding(
                                get: { selectedBases.contains(base) },
                                set: { isOn in
                                    if isOn { selectedBases.insert(base) } else { selectedBases.remove(base) }
                                }
                            ))
                        }
                        TextField("Price (USD)", text: $priceText)
                            .keyboardType(.decimalPad)
                    }
                } else {
                    Section {
                        Text("Custom content listings appear on Market and send customers to the free Ask & Request desk. They are not sold through Cart.")
                            .font(.footnote)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(KPTheme.obsidian)
            .navigationTitle("Publish Drop")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Publish") { publish() }
                        .disabled(!canPublish)
                }
            }
            .onChange(of: pickerItem) { newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                        artwork = UIImage(data: data)
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var canPublish: Bool {
        let hasTitle = !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let hasDetails = !details.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        if kind == .printOnDemand {
            return hasTitle && hasDetails && !selectedBases.isEmpty && Decimal(string: priceText) != nil
        }
        return hasTitle && hasDetails
    }

    private func publish() {
        var fileName: String?
        if let artwork {
            fileName = store.saveImportedImage(artwork, prefix: "drop")
        }
        let drop = CreatorDrop(
            id: UUID(),
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            details: details.trimmingCharacters(in: .whitespacesAndNewlines),
            category: category.trimmingCharacters(in: .whitespacesAndNewlines),
            kind: kind,
            baseProducts: kind == .printOnDemand ? Array(selectedBases) : [],
            price: kind == .printOnDemand ? (Decimal(string: priceText) ?? 0) : 0,
            artworkFileName: fileName,
            createdAt: Date()
        )
        store.publishDrop(drop)
        dismiss()
    }
}
