import PhotosUI
import SwiftUI
import UIKit

struct PublishDropView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var details = ""
    @State private var category = "3D Prints"
    @State private var kind: DropKind = .print3D
    @State private var fulfillment: FulfillmentStatus = .madeToOrder
    @State private var materialDetails = "Matte Black, Snow White, Silk Gold, Galaxy Violet, Metallic Silver, Multi-Color AMS"
    @State private var selectedBases: Set<ProductBase> = [.gamingDeskGear]
    @State private var priceText = "32"
    @State private var pickerItem: PhotosPickerItem?
    @State private var artwork: UIImage?

    var body: some View {
        NavigationStack {
            Form {
                Section("What are you listing?") {
                    Picker("Product line", selection: $kind) {
                        ForEach(DropKind.publishableCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: kind) { newValue in
                        applyDefaults(for: newValue)
                    }
                }

                Section("Photos from Camera Roll") {
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        Label(artwork == nil ? "Choose photos from Camera Roll" : "Photo selected", systemImage: "photo.on.rectangle")
                    }
                    if let artwork {
                        Image(uiImage: artwork)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 180)
                    }
                }

                Section("Listing") {
                    TextField("Title", text: $title)
                    TextField("Category", text: $category)
                    TextEditor(text: $details)
                        .frame(minHeight: 110)
                    TextField("Price (USD)", text: $priceText)
                        .keyboardType(.decimalPad)
                    TextField(materialPlaceholder, text: $materialDetails)
                    Picker("Availability", selection: $fulfillment) {
                        ForEach(FulfillmentStatus.allCases) { status in
                            Text(status.rawValue).tag(status)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section(baseSectionTitle) {
                    ForEach(availableBases) { base in
                        Toggle(base.name, isOn: Binding(
                            get: { selectedBases.contains(base) },
                            set: { isOn in
                                if isOn { selectedBases.insert(base) } else { selectedBases.remove(base) }
                            }
                        ))
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(KPTheme.obsidian)
            .navigationTitle("Publish Listing")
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

    private var availableBases: [ProductBase] {
        ProductBase.bases(for: kind.line ?? .print3D)
    }

    private var baseSectionTitle: String {
        switch kind {
        case .print3D: return "3D print type"
        case .artsCrafts: return "Craft type"
        default: return "Merch bases"
        }
    }

    private var materialPlaceholder: String {
        switch kind {
        case .print3D: return "Filament / finish details"
        case .artsCrafts: return "Material details"
        default: return "Garment or print details"
        }
    }

    private var canPublish: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !details.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !selectedBases.isEmpty
            && Decimal(string: priceText) != nil
    }

    private func applyDefaults(for kind: DropKind) {
        switch kind {
        case .print3D:
            category = "3D Prints"
            selectedBases = [.gamingDeskGear]
            priceText = "32"
            materialDetails = "Matte Black, Snow White, Silk Gold, Galaxy Violet, Metallic Silver, Multi-Color AMS"
        case .artsCrafts:
            category = "Arts & Crafts"
            selectedBases = [.paintedCanvas]
            priceText = "48"
            materialDetails = "Handmade painted canvas, resin, and craft materials"
        default:
            category = "POD Merch"
            selectedBases = [.heavyweightTee]
            priceText = "28"
            materialDetails = "Customizable print-on-demand garment or merch"
        }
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
            baseProducts: Array(selectedBases),
            price: Decimal(string: priceText) ?? 0,
            artworkFileName: fileName,
            createdAt: Date(),
            fulfillment: fulfillment,
            materialDetails: materialDetails.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        store.publishDrop(drop)
        dismiss()
    }
}
