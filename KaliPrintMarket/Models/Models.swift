import Foundation

struct CreatorDrop: Identifiable, Codable, Hashable {
    var id: UUID
    var title: String
    var details: String
    var category: String
    var kind: DropKind
    var baseProducts: [ProductBase]
    var price: Decimal
    var artworkFileName: String?
    var createdAt: Date
    var fulfillment: FulfillmentStatus
    var materialDetails: String

    var isPhysical: Bool { kind != .customContent }

    init(
        id: UUID,
        title: String,
        details: String,
        category: String,
        kind: DropKind,
        baseProducts: [ProductBase],
        price: Decimal,
        artworkFileName: String?,
        createdAt: Date,
        fulfillment: FulfillmentStatus = .madeToOrder,
        materialDetails: String = ""
    ) {
        self.id = id
        self.title = title
        self.details = details
        self.category = category
        self.kind = kind
        self.baseProducts = baseProducts
        self.price = price
        self.artworkFileName = artworkFileName
        self.createdAt = createdAt
        self.fulfillment = fulfillment
        self.materialDetails = materialDetails
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        details = try container.decode(String.self, forKey: .details)
        category = try container.decode(String.self, forKey: .category)
        kind = try container.decode(DropKind.self, forKey: .kind)
        baseProducts = try container.decode([ProductBase].self, forKey: .baseProducts)
        price = try container.decode(Decimal.self, forKey: .price)
        artworkFileName = try container.decodeIfPresent(String.self, forKey: .artworkFileName)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        fulfillment = try container.decodeIfPresent(FulfillmentStatus.self, forKey: .fulfillment) ?? .madeToOrder
        materialDetails = try container.decodeIfPresent(String.self, forKey: .materialDetails) ?? ""
    }
}

struct DesignLayer: Identifiable, Codable, Hashable {
    var id: UUID
    var kind: DesignLayerKind
    var artworkFileName: String?
    var text: String
    var font: StudioFont
    var colorHex: String
    var isBold: Bool
    var isUppercase: Bool
    var stamp: StampEmblem?
    var offsetX: Double
    var offsetY: Double
    var scale: Double
    var rotationDegrees: Double

    static func artwork(fileName: String) -> DesignLayer {
        DesignLayer(
            id: UUID(),
            kind: .artwork,
            artworkFileName: fileName,
            text: "",
            font: .system,
            colorHex: "E8D094",
            isBold: false,
            isUppercase: false,
            stamp: nil,
            offsetX: 0,
            offsetY: 0,
            scale: 1,
            rotationDegrees: 0
        )
    }

    static func text(_ value: String) -> DesignLayer {
        DesignLayer(
            id: UUID(),
            kind: .text,
            artworkFileName: nil,
            text: value,
            font: .rounded,
            colorHex: "E8D094",
            isBold: true,
            isUppercase: true,
            stamp: nil,
            offsetX: 0,
            offsetY: 0,
            scale: 1,
            rotationDegrees: 0
        )
    }

    static func stamp(_ emblem: StampEmblem) -> DesignLayer {
        DesignLayer(
            id: UUID(),
            kind: .stamp,
            artworkFileName: nil,
            text: "",
            font: .system,
            colorHex: "E8D094",
            isBold: false,
            isUppercase: false,
            stamp: emblem,
            offsetX: 0,
            offsetY: 0,
            scale: 1,
            rotationDegrees: 0
        )
    }
}

struct SavedDesign: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var productBase: ProductBase
    var color: ProductSwatch
    var size: String
    var layers: [DesignLayer]
    var mockupFileName: String?
    var createdAt: Date
}

struct CartItem: Identifiable, Codable, Hashable {
    var id: UUID
    var productBase: ProductBase
    var dropID: UUID?
    var designID: UUID?
    var title: String
    var color: ProductSwatch
    var size: String
    var quantity: Int
    var unitPrice: Decimal
    var mockupFileName: String?

    var lineTotal: Decimal { unitPrice * Decimal(quantity) }
}

struct ShippingAddress: Codable, Hashable {
    var fullName: String = ""
    var line1: String = ""
    var line2: String = ""
    var city: String = ""
    var state: String = ""
    var postalCode: String = ""
    var country: String = "United States"
    var phone: String = ""

    var isComplete: Bool {
        !fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !line1.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !city.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !state.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !postalCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !country.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var formatted: String {
        var lines = [fullName, line1]
        if !line2.isEmpty { lines.append(line2) }
        lines.append("\(city), \(state) \(postalCode)")
        lines.append(country)
        if !phone.isEmpty { lines.append(phone) }
        return lines.joined(separator: "\n")
    }
}

struct PhysicalOrder: Identifiable, Codable, Hashable {
    var id: UUID
    var reference: String
    var items: [CartItem]
    var address: ShippingAddress
    var status: OrderStatus
    var trackingNumber: String
    var createdAt: Date
    var total: Decimal
}

struct ThreadMessage: Identifiable, Codable, Hashable {
    var id: UUID
    var author: MessageAuthor
    var text: String
    var createdAt: Date
}

struct AskTicket: Identifiable, Codable, Hashable {
    var id: UUID
    var category: RequestCategory
    var details: String
    var referencePhotoFileName: String?
    var mockupFileName: String?
    var budget: String
    var timeline: String
    var status: RequestStatus
    var quotedPrice: Decimal?
    var messages: [ThreadMessage]
    var createdAt: Date
}

struct StoreSnapshot: Codable {
    var drops: [CreatorDrop]
    var designs: [SavedDesign]
    var cart: [CartItem]
    var orders: [PhysicalOrder]
    var tickets: [AskTicket]
    var creatorPINHash: String?
    var lastAddress: ShippingAddress?

    static let empty = StoreSnapshot(
        drops: [],
        designs: [],
        cart: [],
        orders: [],
        tickets: [],
        creatorPINHash: nil,
        lastAddress: nil
    )
}

struct StudioLaunch: Equatable {
    var productBase: ProductBase
    var color: ProductSwatch
    var size: String
    var drop: CreatorDrop?
    var existingDesign: SavedDesign?
}

enum PaymentHandle: String, CaseIterable, Identifiable {
    case venmo
    case chime
    case xMoney

    var id: String { rawValue }

    var title: String {
        switch self {
        case .venmo: return "Venmo"
        case .chime: return "Chime"
        case .xMoney: return "X Money"
        }
    }

    var handle: String {
        switch self {
        case .venmo: return "@KatieSchley"
        case .chime: return "$KaliSnow69"
        case .xMoney: return "@KaliSnow24"
        }
    }

    var deepLink: URL? {
        switch self {
        case .venmo:
            return URL(string: "https://venmo.com/KatieSchley")
        case .chime, .xMoney:
            return nil
        }
    }
}
