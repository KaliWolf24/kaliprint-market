import Combine
import Foundation
import SwiftUI
import UIKit

final class AppStore: ObservableObject {
    @Published var drops: [CreatorDrop] = []
    @Published var designs: [SavedDesign] = []
    @Published var cart: [CartItem] = []
    @Published var orders: [PhysicalOrder] = []
    @Published var tickets: [AskTicket] = []
    @Published var creatorPINHash: String?
    @Published var lastAddress: ShippingAddress?
    @Published var selectedTab: AppTab = .market
    @Published var studioLaunch: StudioLaunch?
    @Published var pendingAskMockupFileName: String?
    @Published var pendingAskCategory: RequestCategory?
    @Published var creatorUnlocked = false

    private let persistence = PersistenceController.shared

    init() {
        let snapshot = persistence.loadSnapshot()
        drops = snapshot.drops.sorted { $0.createdAt > $1.createdAt }
        designs = snapshot.designs.sorted { $0.createdAt > $1.createdAt }
        cart = snapshot.cart
        orders = snapshot.orders.sorted { $0.createdAt > $1.createdAt }
        tickets = snapshot.tickets.sorted { $0.createdAt > $1.createdAt }
        creatorPINHash = snapshot.creatorPINHash
        lastAddress = snapshot.lastAddress
    }

    var cartCount: Int {
        cart.reduce(0) { $0 + $1.quantity }
    }

    var cartTotal: Decimal {
        cart.reduce(Decimal.zero) { $0 + $1.lineTotal }
    }

    var hasCreatorPIN: Bool {
        !(creatorPINHash ?? "").isEmpty
    }

    func persist() {
        let snapshot = StoreSnapshot(
            drops: drops,
            designs: designs,
            cart: cart,
            orders: orders,
            tickets: tickets,
            creatorPINHash: creatorPINHash,
            lastAddress: lastAddress
        )
        persistence.saveSnapshot(snapshot)
    }

    func image(named fileName: String?) -> UIImage? {
        persistence.image(named: fileName)
    }

    func saveImportedImage(_ image: UIImage, prefix: String) -> String? {
        persistence.saveImage(image, prefix: prefix)
    }

    func saveMockup(_ image: UIImage) -> String? {
        persistence.savePNG(image, prefix: "mockup")
    }

    func openStudio(product: ProductBase, color: ProductSwatch? = nil, size: String? = nil, drop: CreatorDrop? = nil, design: SavedDesign? = nil) {
        studioLaunch = StudioLaunch(
            productBase: design?.productBase ?? drop?.baseProducts.first ?? product,
            color: design?.color ?? color ?? product.defaultColor,
            size: design?.size ?? size ?? product.defaultSize,
            drop: drop,
            existingDesign: design
        )
        selectedTab = .studio
    }

    func addToCart(
        product: ProductBase,
        color: ProductSwatch,
        size: String,
        quantity: Int = 1,
        drop: CreatorDrop? = nil,
        design: SavedDesign? = nil,
        mockupFileName: String? = nil,
        unitPrice: Decimal? = nil
    ) {
        let title = drop?.title ?? design?.name ?? product.name
        let price = unitPrice ?? drop?.price ?? product.price
        if let index = cart.firstIndex(where: {
            $0.productBase == product
                && $0.color.id == color.id
                && $0.size == size
                && $0.dropID == drop?.id
                && $0.designID == design?.id
        }) {
            cart[index].quantity += quantity
        } else {
            cart.append(
                CartItem(
                    id: UUID(),
                    productBase: product,
                    dropID: drop?.id,
                    designID: design?.id,
                    title: title,
                    color: color,
                    size: size,
                    quantity: quantity,
                    unitPrice: price,
                    mockupFileName: mockupFileName ?? design?.mockupFileName
                )
            )
        }
        persist()
        Haptics.success()
    }

    func updateQuantity(for item: CartItem, quantity: Int) {
        guard let index = cart.firstIndex(where: { $0.id == item.id }) else { return }
        if quantity <= 0 {
            cart.remove(at: index)
        } else {
            cart[index].quantity = quantity
        }
        persist()
    }

    func removeFromCart(_ item: CartItem) {
        cart.removeAll { $0.id == item.id }
        persist()
    }

    func placeOrder(address: ShippingAddress) -> PhysicalOrder? {
        guard !cart.isEmpty, address.isComplete else { return nil }
        lastAddress = address
        let order = PhysicalOrder(
            id: UUID(),
            reference: Self.makeOrderReference(),
            items: cart,
            address: address,
            status: .awaitingPayment,
            trackingNumber: "",
            createdAt: Date(),
            total: cartTotal
        )
        orders.insert(order, at: 0)
        cart.removeAll()
        persist()
        Haptics.success()
        return order
    }

    func updateOrder(_ order: PhysicalOrder) {
        guard let index = orders.firstIndex(where: { $0.id == order.id }) else { return }
        orders[index] = order
        persist()
    }

    func saveDesign(_ design: SavedDesign) {
        if let index = designs.firstIndex(where: { $0.id == design.id }) {
            designs[index] = design
        } else {
            designs.insert(design, at: 0)
        }
        persist()
    }

    func deleteDesign(_ design: SavedDesign) {
        designs.removeAll { $0.id == design.id }
        persist()
    }

    func publishDrop(_ drop: CreatorDrop) {
        if let index = drops.firstIndex(where: { $0.id == drop.id }) {
            drops[index] = drop
        } else {
            drops.insert(drop, at: 0)
        }
        persist()
        Haptics.success()
    }

    func deleteDrop(_ drop: CreatorDrop) {
        drops.removeAll { $0.id == drop.id }
        persist()
    }

    func createTicket(
        category: RequestCategory,
        details: String,
        photo: UIImage?,
        mockupFileName: String?,
        budget: String,
        timeline: String
    ) -> AskTicket {
        var photoName: String?
        if let photo {
            photoName = persistence.saveImage(photo, prefix: "reference")
        }
        let ticket = AskTicket(
            id: UUID(),
            category: category,
            details: details,
            referencePhotoFileName: photoName,
            mockupFileName: mockupFileName,
            budget: budget,
            timeline: timeline,
            status: .open,
            quotedPrice: nil,
            messages: [
                ThreadMessage(id: UUID(), author: .customer, text: details, createdAt: Date())
            ],
            createdAt: Date()
        )
        tickets.insert(ticket, at: 0)
        persist()
        Haptics.success()
        return ticket
    }

    func updateTicket(_ ticket: AskTicket) {
        guard let index = tickets.firstIndex(where: { $0.id == ticket.id }) else { return }
        tickets[index] = ticket
        persist()
    }

    func appendMessage(to ticketID: UUID, author: MessageAuthor, text: String) {
        guard let index = tickets.firstIndex(where: { $0.id == ticketID }) else { return }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        tickets[index].messages.append(
            ThreadMessage(id: UUID(), author: author, text: trimmed, createdAt: Date())
        )
        persist()
    }

    func setCreatorPIN(_ pin: String) {
        creatorPINHash = PersistenceController.hashPIN(pin)
        creatorUnlocked = true
        persist()
    }

    func unlockCreator(pin: String) -> Bool {
        guard let creatorPINHash else { return false }
        let matches = PersistenceController.hashPIN(pin) == creatorPINHash
        creatorUnlocked = matches
        if matches { Haptics.success() } else { Haptics.warning() }
        return matches
    }

    func lockCreator() {
        creatorUnlocked = false
    }

    func exportBackupData() throws -> Data {
        let snapshot = StoreSnapshot(
            drops: drops,
            designs: designs,
            cart: cart,
            orders: orders,
            tickets: tickets,
            creatorPINHash: creatorPINHash,
            lastAddress: lastAddress
        )
        return try persistence.exportSnapshotData(snapshot)
    }

    func importBackupData(_ data: Data) throws {
        let snapshot = try persistence.importSnapshotData(data)
        drops = snapshot.drops
        designs = snapshot.designs
        cart = snapshot.cart
        orders = snapshot.orders
        tickets = snapshot.tickets
        creatorPINHash = snapshot.creatorPINHash ?? creatorPINHash
        lastAddress = snapshot.lastAddress
        persist()
    }

    static func makeOrderReference() -> String {
        let alphabet = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")
        let suffix = String((0..<4).map { _ in alphabet.randomElement()! })
        return "KPM-\(suffix)"
    }
}

enum AppTab: Hashable {
    case market
    case studio
    case ask
    case cart
    case creator
}
