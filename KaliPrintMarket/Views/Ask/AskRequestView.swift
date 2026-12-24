import PhotosUI
import SwiftUI
import UIKit

struct AskRequestView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showComposer = false
    @State private var selectedTicket: AskTicket?
    @State private var composerCategory: RequestCategory = .print3D

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    GlassCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Ask & Request Desk")
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(KPTheme.textPrimary)
                            Text("Ask about a custom 3D print, handmade art, a shirt or hoodie, stickers, or custom content. This desk is a free Q&A thread with Katie — digital custom content is never checked out in the app.")
                                .font(.subheadline)
                                .foregroundStyle(KPTheme.textSecondary)
                            promptChips
                        }
                    }

                    Button("New question or request") {
                        composerCategory = .general
                        showComposer = true
                        Haptics.light()
                    }
                    .buttonStyle(GoldButtonStyle())

                    if store.tickets.isEmpty {
                        GlassCard {
                            EmptyStateView(
                                icon: "bubble.left.and.bubble.right",
                                title: "No questions yet",
                                message: "Start a thread when you want a quote, a design consult, or a custom content request. Your conversation with Katie will live here."
                            )
                            .frame(maxWidth: .infinity)
                        }
                    } else {
                        ForEach(store.tickets) { ticket in
                            Button {
                                selectedTicket = ticket
                            } label: {
                                ticketRow(ticket)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(18)
            }
            .navigationTitle("Ask & Request")
            .sheet(isPresented: $showComposer) {
                AskComposerView(initialCategory: composerCategory)
                    .environmentObject(store)
            }
            .onAppear {
                if let pending = store.pendingAskCategory {
                    composerCategory = pending
                    store.pendingAskCategory = nil
                    showComposer = true
                }
            }
            .sheet(item: $selectedTicket) { ticket in
                RequestThreadView(ticketID: ticket.id, asCreator: false)
                    .environmentObject(store)
            }
        }
        .kpScreen()
    }

    private var promptChips: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Quick picks")
                .font(.caption.weight(.semibold))
                .foregroundStyle(KPTheme.gold)
            FlexibleChipRow(chips: [
                ("Custom 3D Print", RequestCategory.print3D),
                ("Handmade Art / Craft", RequestCategory.handmadeCraft),
                ("Custom Shirt / Hoodie", RequestCategory.customShirt),
                ("Custom Stickers", RequestCategory.customStickers)
            ]) { category in
                composerCategory = category
                showComposer = true
                Haptics.selection()
            }
        }
        .padding(.top, 4)
    }

    private func ticketRow(_ ticket: AskTicket) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    StatusChip(text: ticket.status.rawValue, tint: KPTheme.violet)
                    Spacer()
                    Text(ticket.createdAt.formatted(date: .abbreviated, time: .omitted))
                        .font(.caption)
                        .foregroundStyle(KPTheme.textMuted)
                }
                Text(ticket.category.rawValue)
                    .font(.headline)
                    .foregroundStyle(KPTheme.textPrimary)
                Text(ticket.details)
                    .font(.subheadline)
                    .foregroundStyle(KPTheme.textSecondary)
                    .lineLimit(3)
                if let quote = ticket.quotedPrice {
                    Text("Quoted \(quote.currencyString)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(KPTheme.gold)
                }
            }
        }
    }
}

struct FlexibleChipRow: View {
    let chips: [(String, RequestCategory)]
    var onTap: (RequestCategory) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(chips, id: \.0) { chip in
                Button {
                    onTap(chip.1)
                } label: {
                    Text(chip.0)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(KPTheme.obsidian)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(KPTheme.gold))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct AskComposerView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    var initialCategory: RequestCategory = .print3D
    @State private var category: RequestCategory = .print3D
    @State private var details = ""
    @State private var budget = ""
    @State private var timeline = ""
    @State private var pickerItem: PhotosPickerItem?
    @State private var photo: UIImage?
    @State private var mockupFileName: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("What do you need?") {
                    Picker("Category", selection: $category) {
                        ForEach(RequestCategory.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    TextEditor(text: $details)
                        .frame(minHeight: 120)
                }
                Section("Optional details") {
                    TextField("Target budget", text: $budget)
                    TextField("Timeline", text: $timeline)
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        Label(photo == nil ? "Attach a reference photo" : "Reference photo attached", systemImage: "photo")
                    }
                    if let photo {
                        Image(uiImage: photo)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 160)
                    }
                    if mockupFileName != nil {
                        Label("Design Studio mockup attached", systemImage: "checkmark.seal")
                            .foregroundStyle(KPTheme.gold)
                    }
                }
                Section {
                    Text("Custom content and design questions stay in this free Q&A desk. Physical merch is ordered separately from Cart.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .scrollContentBackground(.hidden)
            .background(KPTheme.obsidian)
            .navigationTitle("New Request")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Send") { submit() }
                        .disabled(details.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                category = initialCategory
                mockupFileName = store.pendingAskMockupFileName
            }
            .onChange(of: pickerItem) { newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                        photo = UIImage(data: data)
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func submit() {
        _ = store.createTicket(
            category: category,
            details: details.trimmingCharacters(in: .whitespacesAndNewlines),
            photo: photo,
            mockupFileName: mockupFileName,
            budget: budget,
            timeline: timeline
        )
        store.pendingAskMockupFileName = nil
        dismiss()
    }
}

struct RequestThreadView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let ticketID: UUID
    var asCreator: Bool
    @State private var draft = ""
    @State private var quoteText = ""

    private var ticket: AskTicket? {
        store.tickets.first(where: { $0.id == ticketID })
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if let ticket {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 14) {
                            header(ticket)
                            if ticket.referencePhotoFileName != nil {
                                StoredImageView(fileName: ticket.referencePhotoFileName, contentMode: .fit)
                                    .frame(maxHeight: 180)
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            }
                            if ticket.mockupFileName != nil {
                                StoredImageView(fileName: ticket.mockupFileName, contentMode: .fit)
                                    .frame(maxHeight: 180)
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            }
                            ForEach(ticket.messages) { message in
                                messageBubble(message)
                            }
                        }
                        .padding(18)
                    }

                    if asCreator {
                        creatorTools(ticket)
                    }

                    HStack {
                        TextField(asCreator ? "Reply as Creator" : "Write a message", text: $draft)
                            .textFieldStyle(.roundedBorder)
                        Button("Send") {
                            store.appendMessage(
                                to: ticketID,
                                author: asCreator ? .creator : .customer,
                                text: draft
                            )
                            draft = ""
                        }
                        .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    .padding(12)
                    .background(KPTheme.charcoal)
                } else {
                    EmptyStateView(
                        icon: "exclamationmark.bubble",
                        title: "Request unavailable",
                        message: "This thread is no longer on this device."
                    )
                }
            }
            .navigationTitle("Q&A Thread")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .kpScreen()
        }
    }

    private func header(_ ticket: AskTicket) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                StatusChip(text: ticket.status.rawValue, tint: KPTheme.violet)
                Text(ticket.category.rawValue)
                    .font(.headline)
                    .foregroundStyle(KPTheme.textPrimary)
                if !ticket.budget.isEmpty {
                    Text("Budget: \(ticket.budget)")
                        .foregroundStyle(KPTheme.textSecondary)
                }
                if !ticket.timeline.isEmpty {
                    Text("Timeline: \(ticket.timeline)")
                        .foregroundStyle(KPTheme.textSecondary)
                }
                if let quote = ticket.quotedPrice {
                    Text("Quoted price: \(quote.currencyString)")
                        .font(.headline)
                        .foregroundStyle(KPTheme.gold)
                }
            }
        }
    }

    private func messageBubble(_ message: ThreadMessage) -> some View {
        HStack {
            if message.author == .customer { Spacer(minLength: 40) }
            VStack(alignment: .leading, spacing: 4) {
                Text(message.author == .creator ? "Katie" : "You")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(message.author == .creator ? KPTheme.gold : KPTheme.ice)
                Text(message.text)
                    .foregroundStyle(KPTheme.textPrimary)
                Text(message.createdAt.formatted(date: .omitted, time: .shortened))
                    .font(.caption2)
                    .foregroundStyle(KPTheme.textMuted)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(message.author == .creator ? KPTheme.gold.opacity(0.12) : KPTheme.violet.opacity(0.16))
            )
            if message.author == .creator { Spacer(minLength: 40) }
        }
    }

    private func creatorTools(_ ticket: AskTicket) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Picker("Status", selection: Binding(
                get: { ticket.status },
                set: { newStatus in
                    var updated = ticket
                    updated.status = newStatus
                    store.updateTicket(updated)
                }
            )) {
                ForEach(RequestStatus.allCases) { status in
                    Text(status.rawValue).tag(status)
                }
            }
            HStack {
                TextField("Quote amount", text: $quoteText)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)
                Button("Set Quote") {
                    guard let value = Decimal(string: quoteText) else { return }
                    var updated = ticket
                    updated.quotedPrice = value
                    updated.status = .quoted
                    store.updateTicket(updated)
                    store.appendMessage(to: ticket.id, author: .creator, text: "Quoted \(value.currencyString).")
                    quoteText = ""
                    Haptics.success()
                }
            }
        }
        .padding(12)
        .background(KPTheme.elevated)
    }
}
