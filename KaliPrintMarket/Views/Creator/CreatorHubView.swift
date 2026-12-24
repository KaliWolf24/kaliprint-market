import SwiftUI
import UniformTypeIdentifiers

struct CreatorHubView: View {
    @EnvironmentObject private var store: AppStore
    @State private var pin = ""
    @State private var confirmPIN = ""
    @State private var pinError: String?
    @State private var showPublisher = false
    @State private var selectedTicket: AskTicket?
    @State private var exportURL: URL?
    @State private var showImporter = false
    @State private var backupMessage: String?

    var body: some View {
        NavigationStack {
            Group {
                if !store.hasCreatorPIN {
                    pinSetup
                } else if !store.creatorUnlocked {
                    pinUnlock
                } else {
                    adminStudio
                }
            }
            .navigationTitle("Creator Hub")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    if store.creatorUnlocked {
                        Button("Lock") { store.lockCreator() }
                    }
                }
            }
            .sheet(isPresented: $showPublisher) {
                PublishDropView()
                    .environmentObject(store)
            }
            .sheet(item: $selectedTicket) { ticket in
                RequestThreadView(ticketID: ticket.id, asCreator: true)
                    .environmentObject(store)
            }
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.json]) { result in
                importBackup(result)
            }
            .alert("Backup", isPresented: Binding(
                get: { backupMessage != nil },
                set: { if !$0 { backupMessage = nil } }
            )) {
                Button("OK", role: .cancel) { backupMessage = nil }
            } message: {
                Text(backupMessage ?? "")
            }
        }
        .kpScreen()
    }

    private var pinSetup: some View {
        VStack(spacing: 16) {
            EmptyStateView(
                icon: "lock.shield",
                title: "Set your Creator PIN",
                message: "Choose a 4-digit PIN to protect Katie’s mobile admin studio on this iPhone. The PIN is stored only on this device."
            )
            SecureField("4-digit PIN", text: $pin)
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal, 32)
            SecureField("Confirm PIN", text: $confirmPIN)
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal, 32)
            if let pinError {
                Text(pinError)
                    .foregroundStyle(KPTheme.danger)
                    .font(.footnote)
            }
            Button("Save PIN") {
                savePIN()
            }
            .buttonStyle(GoldButtonStyle())
            .padding(.horizontal, 32)
        }
        .padding()
    }

    private var pinUnlock: some View {
        VStack(spacing: 16) {
            EmptyStateView(
                icon: "lock.fill",
                title: "Creator Hub locked",
                message: "Enter the 4-digit PIN you created for this device."
            )
            SecureField("PIN", text: $pin)
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal, 32)
            if let pinError {
                Text(pinError)
                    .foregroundStyle(KPTheme.danger)
                    .font(.footnote)
            }
            Button("Unlock") {
                if store.unlockCreator(pin: pin) {
                    pin = ""
                    pinError = nil
                } else {
                    pinError = "That PIN does not match."
                }
            }
            .buttonStyle(GoldButtonStyle())
            .padding(.horizontal, 32)
        }
        .padding()
    }

    private var adminStudio: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                GlassCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Katie’s mobile admin studio")
                            .font(.title3.weight(.semibold))
                        Text("Publish finished 3D prints, handmade crafts, or POD merch from Camera Roll, answer Ask & Request threads, advance physical orders, and back up store data from this iPhone.")
                            .font(.subheadline)
                            .foregroundStyle(KPTheme.textSecondary)
                    }
                }

                Button("Publish 3D Print, Craft, or Merch") {
                    showPublisher = true
                    Haptics.light()
                }
                .buttonStyle(GoldButtonStyle())

                publishedDrops
                requestsSection
                ordersSection
                backupSection
            }
            .padding(18)
        }
    }

    private var publishedDrops: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Published Drops")
            if store.drops.isEmpty {
                GlassCard {
                    EmptyStateView(
                        icon: "square.stack.3d.up",
                        title: "Nothing published yet",
                        message: "Publish a finished 3D printed product, arts and crafts piece, or POD merch item to show it on Market."
                    )
                    .frame(maxWidth: .infinity)
                }
            } else {
                ForEach(store.drops) { drop in
                    GlassCard {
                        HStack(alignment: .top, spacing: 12) {
                            StoredImageView(fileName: drop.artworkFileName)
                                .frame(width: 64, height: 64)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            VStack(alignment: .leading, spacing: 4) {
                                Text(drop.title).font(.headline)
                                Text("\(drop.kind.rawValue) · \(drop.fulfillment.rawValue)")
                                    .font(.caption)
                                    .foregroundStyle(KPTheme.gold)
                                if !drop.materialDetails.isEmpty {
                                    Text(drop.materialDetails)
                                        .font(.caption2)
                                        .foregroundStyle(KPTheme.textMuted)
                                        .lineLimit(2)
                                }
                                Text(drop.isPhysical ? drop.price.currencyString : "Ask & Request listing")
                                    .font(.subheadline)
                                    .foregroundStyle(KPTheme.textSecondary)
                            }
                            Spacer()
                            Button("Delete", role: .destructive) {
                                store.deleteDrop(drop)
                            }
                            .font(.caption)
                        }
                    }
                }
            }
        }
    }

    private var requestsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Questions & Requests")
            if store.tickets.isEmpty {
                GlassCard {
                    EmptyStateView(
                        icon: "tray",
                        title: "Inbox is clear",
                        message: "Incoming Ask & Request threads will appear here so you can reply, quote, and update status."
                    )
                    .frame(maxWidth: .infinity)
                }
            } else {
                ForEach(store.tickets) { ticket in
                    Button {
                        selectedTicket = ticket
                    } label: {
                        GlassCard {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(ticket.category.rawValue).font(.headline)
                                    Spacer()
                                    StatusChip(text: ticket.status.rawValue, tint: KPTheme.violet)
                                }
                                Text(ticket.details)
                                    .font(.subheadline)
                                    .foregroundStyle(KPTheme.textSecondary)
                                    .lineLimit(2)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var ordersSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Manage Orders")
            if store.orders.isEmpty {
                GlassCard {
                    EmptyStateView(
                        icon: "shippingbox",
                        title: "No physical orders yet",
                        message: "When a customer places a merch or 3D print order, you can confirm payment, add tracking, and advance status here."
                    )
                    .frame(maxWidth: .infinity)
                }
            } else {
                ForEach(store.orders) { order in
                    CreatorOrderCard(order: order)
                }
            }
        }
    }

    private var backupSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Backup / Share", subtitle: "Export or import store data as JSON.")
            GlassCard {
                VStack(spacing: 10) {
                    if let exportURL {
                        ShareLink(item: exportURL) {
                            Label("Share store JSON", systemImage: "square.and.arrow.up")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(GoldButtonStyle())
                    }
                    Button("Prepare JSON export") {
                        prepareExport()
                    }
                    .buttonStyle(GoldButtonStyle(filled: false))
                    Button("Import store JSON") {
                        showImporter = true
                    }
                    .buttonStyle(VioletButtonStyle())
                }
            }
        }
    }

    private func savePIN() {
        let digits = CharacterSet.decimalDigits
        guard pin.count == 4, pin.unicodeScalars.allSatisfy({ digits.contains($0) }) else {
            pinError = "Use exactly 4 digits."
            return
        }
        guard pin == confirmPIN else {
            pinError = "PIN confirmation does not match."
            return
        }
        store.setCreatorPIN(pin)
        pin = ""
        confirmPIN = ""
        pinError = nil
        Haptics.success()
    }

    private func prepareExport() {
        do {
            let data = try store.exportBackupData()
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("KaliPrintMarket-backup.json")
            try data.write(to: url, options: [.atomic])
            exportURL = url
            backupMessage = "Backup file is ready to share."
        } catch {
            backupMessage = "The backup could not be created."
        }
    }

    private func importBackup(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            let accessed = url.startAccessingSecurityScopedResource()
            defer { if accessed { url.stopAccessingSecurityScopedResource() } }
            do {
                let data = try Data(contentsOf: url)
                try store.importBackupData(data)
                backupMessage = "Store data imported."
                Haptics.success()
            } catch {
                backupMessage = "That JSON file could not be imported."
            }
        case .failure:
            backupMessage = "Import was cancelled or failed."
        }
    }
}

struct CreatorOrderCard: View {
    @EnvironmentObject private var store: AppStore
    let order: PhysicalOrder
    @State private var tracking = ""

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(order.reference).font(.headline).foregroundStyle(KPTheme.gold)
                    Spacer()
                    StatusChip(text: order.status.rawValue)
                }
                Text(order.address.fullName)
                    .foregroundStyle(KPTheme.textSecondary)
                Text(order.total.currencyString)
                TextField("Tracking number", text: $tracking)
                    .textFieldStyle(.roundedBorder)
                HStack {
                    Button("Save tracking") {
                        var updated = order
                        updated.trackingNumber = tracking
                        store.updateOrder(updated)
                        Haptics.success()
                    }
                    .buttonStyle(GoldButtonStyle(filled: false))
                    if let next = order.status.next {
                        Button("Mark \(next.rawValue)") {
                            var updated = order
                            updated.status = next
                            if !tracking.isEmpty { updated.trackingNumber = tracking }
                            store.updateOrder(updated)
                            Haptics.medium()
                        }
                        .buttonStyle(GoldButtonStyle())
                    }
                }
            }
        }
        .onAppear { tracking = order.trackingNumber }
    }
}
