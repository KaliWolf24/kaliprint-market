import SwiftUI

enum StorefrontFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case print3D = "3D Prints"
    case artsCrafts = "Arts & Crafts"
    case apparel = "Shirts & Apparel"
    case stickersMerch = "Stickers & Merch"
    case creatorDrops = "Creator Drops"

    var id: String { rawValue }
}

enum ProductLine: String, Codable, CaseIterable, Identifiable {
    case print3D = "3D Prints"
    case artsCrafts = "Arts & Crafts"
    case podMerch = "POD Merch"

    var id: String { rawValue }
}

enum ProductCategory: String, Codable, CaseIterable, Identifiable {
    case all = "All"
    case print3D = "3D Prints"
    case artsCrafts = "Arts & Crafts"
    case apparel = "Shirts & Apparel"
    case stickersMerch = "Stickers & Merch"

    var id: String { rawValue }
}

enum MockupStyle {
    case hoodie, tee, crew, sticker, holoSticker, tote, phone, mug, poster, hat
    case deskGear, lampDecor, keychain, print3D
    case canvas, resin, giftSet
}

enum ProductBase: String, Codable, CaseIterable, Identifiable {
    case oversizedHoodie
    case heavyweightTee
    case fleeceCrewneck
    case stickerPack
    case holographicStickers
    case toteBag
    case phoneCase
    case ceramicMug
    case artPoster
    case dadHat
    case gamingDeskGear
    case homeDecorLamps
    case keychainsCharms
    case custom3DPrint
    case paintedCanvas
    case resinCrafts
    case giftSets

    var id: String { rawValue }

    static let filamentSwatches: [ProductSwatch] = [
        ProductSwatch(id: "matteBlack", name: "Matte Black", hex: "1A1A1D"),
        ProductSwatch(id: "snowWhite", name: "Snow White", hex: "F4F1EA"),
        ProductSwatch(id: "silkGold", name: "Silk Gold", hex: "C9A45A"),
        ProductSwatch(id: "galaxyViolet", name: "Galaxy Violet", hex: "5B3F9A"),
        ProductSwatch(id: "metallicSilver", name: "Metallic Silver", hex: "C0C4CC"),
        ProductSwatch(id: "amsMulti", name: "Multi-Color AMS", hex: "8B6AD9")
    ]

    var name: String {
        switch self {
        case .oversizedHoodie: return "Oversized Hoodie"
        case .heavyweightTee: return "Heavyweight Tee"
        case .fleeceCrewneck: return "Fleece Crewneck"
        case .stickerPack: return "Die-Cut Vinyl Stickers"
        case .holographicStickers: return "Holographic Stickers"
        case .toteBag: return "Canvas Tote Bag"
        case .phoneCase: return "Tough Phone Case"
        case .ceramicMug: return "Ceramic Mug"
        case .artPoster: return "Matte Art Poster"
        case .dadHat: return "Embroidered Hat"
        case .gamingDeskGear: return "3D Printed Gaming & Desk Gear"
        case .homeDecorLamps: return "3D Printed Home Decor & Lamps"
        case .keychainsCharms: return "3D Printed Keychains, Charms & Figures"
        case .custom3DPrint: return "Custom 3D Print Order"
        case .paintedCanvas: return "Custom Painted Canvas & Wall Art"
        case .resinCrafts: return "Handmade Craft & Resin Pieces"
        case .giftSets: return "Personalized Craft Gift Sets & Keepsakes"
        }
    }

    var price: Decimal {
        switch self {
        case .oversizedHoodie: return 48
        case .heavyweightTee: return 28
        case .fleeceCrewneck: return 42
        case .stickerPack: return 8
        case .holographicStickers: return 10
        case .toteBag: return 22
        case .phoneCase: return 26
        case .ceramicMug: return 18
        case .artPoster: return 24
        case .dadHat: return 29
        case .gamingDeskGear: return 32
        case .homeDecorLamps: return 38
        case .keychainsCharms: return 12
        case .custom3DPrint: return 35
        case .paintedCanvas: return 48
        case .resinCrafts: return 24
        case .giftSets: return 36
        }
    }

    var line: ProductLine {
        switch self {
        case .gamingDeskGear, .homeDecorLamps, .keychainsCharms, .custom3DPrint:
            return .print3D
        case .paintedCanvas, .resinCrafts, .giftSets:
            return .artsCrafts
        default:
            return .podMerch
        }
    }

    var category: ProductCategory {
        switch self {
        case .oversizedHoodie, .heavyweightTee, .fleeceCrewneck, .dadHat:
            return .apparel
        case .stickerPack, .holographicStickers, .toteBag, .phoneCase, .ceramicMug, .artPoster:
            return .stickersMerch
        case .gamingDeskGear, .homeDecorLamps, .keychainsCharms, .custom3DPrint:
            return .print3D
        case .paintedCanvas, .resinCrafts, .giftSets:
            return .artsCrafts
        }
    }

    var storefrontFilter: StorefrontFilter {
        switch category {
        case .all: return .all
        case .print3D: return .print3D
        case .artsCrafts: return .artsCrafts
        case .apparel: return .apparel
        case .stickersMerch: return .stickersMerch
        }
    }

    var blurb: String {
        switch self {
        case .oversizedHoodie:
            return "Heavy fleece oversized hoodie with a generous print zone across the chest."
        case .heavyweightTee:
            return "Structured heavyweight tee cut for everyday wear and crisp chest prints."
        case .fleeceCrewneck:
            return "Soft fleece crewneck with a clean front print panel."
        case .stickerPack:
            return "Weatherproof die-cut vinyl stickers, packed as a custom set."
        case .holographicStickers:
            return "Shimmer holographic stickers with a custom die-cut edge."
        case .toteBag:
            return "Natural canvas tote with a wide front print area."
        case .phoneCase:
            return "Impact-resistant tough case with a full-back print surface."
        case .ceramicMug:
            return "Gloss ceramic mug wrapped with your artwork."
        case .artPoster:
            return "Museum-weight matte poster for wall-ready artwork."
        case .dadHat:
            return "Unstructured hat finished with custom embroidery artwork."
        case .gamingDeskGear:
            return "Bambu Lab printed controller stands, headphone hooks, and desk organizers."
        case .homeDecorLamps:
            return "Geometric vases, LED lightboxes, and wall pieces printed in studio filament."
        case .keychainsCharms:
            return "Custom name tags, collectible charms, and articulated fidget figures."
        case .custom3DPrint:
            return "Made-to-order physical 3D print from your dimensions, sketch, or idea."
        case .paintedCanvas:
            return "Handmade painted canvas and wall art, finished for hanging."
        case .resinCrafts:
            return "Handmade resin trays, coasters, charms, and trinket pieces."
        case .giftSets:
            return "Personalized craft gift sets and keepsakes assembled by hand."
        }
    }

    var sizes: [String] {
        switch self {
        case .oversizedHoodie, .heavyweightTee, .fleeceCrewneck:
            return ["S", "M", "L", "XL", "2XL"]
        case .stickerPack, .holographicStickers:
            return ["Standard Pack", "Large Pack"]
        case .toteBag, .dadHat:
            return ["One Size"]
        case .phoneCase:
            return ["iPhone", "iPhone Pro", "iPhone Pro Max"]
        case .ceramicMug:
            return ["11 oz"]
        case .artPoster:
            return ["12×18", "18×24"]
        case .gamingDeskGear:
            return ["Controller Stand", "Headphone Hook", "Desk Organizer"]
        case .homeDecorLamps:
            return ["Geometric Vase", "LED Lightbox", "Wall Piece"]
        case .keychainsCharms:
            return ["Name Tag", "Charm", "Articulated Figure"]
        case .custom3DPrint:
            return ["Small", "Medium", "Large", "Custom Dimensions"]
        case .paintedCanvas:
            return ["8×10", "11×14", "16×20"]
        case .resinCrafts:
            return ["Tray", "Coaster Set", "Charm", "Trinket"]
        case .giftSets:
            return ["Keepsake Box", "Gift Set"]
        }
    }

    var colors: [ProductSwatch] {
        switch self {
        case .oversizedHoodie, .fleeceCrewneck:
            return [
                ProductSwatch(id: "obsidian", name: "Obsidian", hex: "1A1A1F"),
                ProductSwatch(id: "charcoal", name: "Charcoal", hex: "3A3A42"),
                ProductSwatch(id: "cream", name: "Cream", hex: "E8DCC8"),
                ProductSwatch(id: "violet", name: "Night Violet", hex: "3B2A5A"),
                ProductSwatch(id: "forest", name: "Forest", hex: "24382C")
            ]
        case .heavyweightTee:
            return [
                ProductSwatch(id: "black", name: "Black", hex: "141416"),
                ProductSwatch(id: "white", name: "White", hex: "F4F1EA"),
                ProductSwatch(id: "heather", name: "Heather", hex: "9A9AA3"),
                ProductSwatch(id: "sand", name: "Sand", hex: "D8C7A8"),
                ProductSwatch(id: "violet", name: "Violet", hex: "4A3870")
            ]
        case .stickerPack:
            return [
                ProductSwatch(id: "white", name: "White Vinyl", hex: "F7F7F4"),
                ProductSwatch(id: "clear", name: "Clear Vinyl", hex: "D9E4EE")
            ]
        case .holographicStickers:
            return [
                ProductSwatch(id: "holographic", name: "Holographic", hex: "C9B6F2"),
                ProductSwatch(id: "opal", name: "Opal Shimmer", hex: "D7E7F2")
            ]
        case .toteBag:
            return [
                ProductSwatch(id: "natural", name: "Natural Canvas", hex: "E4D3B4"),
                ProductSwatch(id: "black", name: "Black Canvas", hex: "1C1C1F"),
                ProductSwatch(id: "olive", name: "Olive", hex: "4A5338")
            ]
        case .phoneCase:
            return [
                ProductSwatch(id: "black", name: "Black", hex: "16161A"),
                ProductSwatch(id: "clear", name: "Clear", hex: "D5DEE8"),
                ProductSwatch(id: "violet", name: "Violet", hex: "4C3A78")
            ]
        case .ceramicMug:
            return [
                ProductSwatch(id: "white", name: "White", hex: "F6F4EF"),
                ProductSwatch(id: "black", name: "Black", hex: "1A1A1D"),
                ProductSwatch(id: "gold", name: "Champagne", hex: "E4D2A4")
            ]
        case .artPoster:
            return [
                ProductSwatch(id: "matte", name: "Matte White", hex: "F3F0E8"),
                ProductSwatch(id: "black", name: "Matte Black", hex: "161618")
            ]
        case .dadHat:
            return [
                ProductSwatch(id: "black", name: "Black", hex: "1A1A1D"),
                ProductSwatch(id: "khaki", name: "Khaki", hex: "C2B08A"),
                ProductSwatch(id: "navy", name: "Navy", hex: "1E2A44"),
                ProductSwatch(id: "stone", name: "Stone", hex: "B7B1A6")
            ]
        case .gamingDeskGear, .homeDecorLamps, .keychainsCharms, .custom3DPrint:
            return Self.filamentSwatches
        case .paintedCanvas:
            return [
                ProductSwatch(id: "canvas", name: "Primed Canvas", hex: "EFE6D6"),
                ProductSwatch(id: "blackCanvas", name: "Black Canvas", hex: "1C1C1F")
            ]
        case .resinCrafts:
            return [
                ProductSwatch(id: "clearResin", name: "Clear Resin", hex: "D9E4EE"),
                ProductSwatch(id: "goldResin", name: "Gold Flake", hex: "C9A45A"),
                ProductSwatch(id: "violetResin", name: "Violet Resin", hex: "6A4FB3"),
                ProductSwatch(id: "blackResin", name: "Obsidian Resin", hex: "1B1B20")
            ]
        case .giftSets:
            return [
                ProductSwatch(id: "ivory", name: "Ivory Wrap", hex: "EFE6D6"),
                ProductSwatch(id: "obsidian", name: "Obsidian Wrap", hex: "1B1B20"),
                ProductSwatch(id: "gold", name: "Champagne Wrap", hex: "C9A45A")
            ]
        }
    }

    var defaultColor: ProductSwatch { colors[0] }
    var defaultSize: String { sizes[0] }

    var optionLabel: String {
        switch line {
        case .print3D: return "Filament / Finish"
        case .artsCrafts: return "Material"
        case .podMerch: return "Color"
        }
    }

    var variantLabel: String {
        switch self {
        case .oversizedHoodie, .heavyweightTee, .fleeceCrewneck:
            return "Size"
        case .gamingDeskGear, .homeDecorLamps, .keychainsCharms, .resinCrafts:
            return "Style"
        case .custom3DPrint, .paintedCanvas:
            return "Size"
        default:
            return "Size / Variant"
        }
    }

    var optionSummary: String {
        let names = colors.prefix(3).map(\.name).joined(separator: " · ")
        if colors.count > 3 {
            return "\(optionLabel): \(names) +\(colors.count - 3)"
        }
        return "\(optionLabel): \(names)"
    }

    var isStudioCustomizable: Bool { line == .podMerch }

    var mockupStyle: MockupStyle {
        switch self {
        case .oversizedHoodie: return .hoodie
        case .heavyweightTee: return .tee
        case .fleeceCrewneck: return .crew
        case .stickerPack: return .sticker
        case .holographicStickers: return .holoSticker
        case .toteBag: return .tote
        case .phoneCase: return .phone
        case .ceramicMug: return .mug
        case .artPoster: return .poster
        case .dadHat: return .hat
        case .gamingDeskGear: return .deskGear
        case .homeDecorLamps: return .lampDecor
        case .keychainsCharms: return .keychain
        case .custom3DPrint: return .print3D
        case .paintedCanvas: return .canvas
        case .resinCrafts: return .resin
        case .giftSets: return .giftSet
        }
    }

    var isApparel: Bool { category == .apparel }

    static func bases(for line: ProductLine) -> [ProductBase] {
        allCases.filter { $0.line == line }
    }
}

struct ProductSwatch: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var hex: String

    var color: Color { Color(hex: hex) }
}

enum DropKind: String, Codable, CaseIterable, Identifiable {
    case printOnDemand = "Print-on-Demand"
    case customContent = "Custom Content"
    case print3D = "3D Printed Product"
    case artsCrafts = "Arts & Crafts Piece"
    case podMerch = "POD Merch"

    var id: String { rawValue }

    var line: ProductLine? {
        switch self {
        case .print3D: return .print3D
        case .artsCrafts: return .artsCrafts
        case .podMerch, .printOnDemand: return .podMerch
        case .customContent: return nil
        }
    }

    static var publishableCases: [DropKind] { [.print3D, .artsCrafts, .podMerch] }
}

enum FulfillmentStatus: String, Codable, CaseIterable, Identifiable {
    case readyToShip = "Ready-to-Ship"
    case madeToOrder = "Made-to-Order"

    var id: String { rawValue }
}

enum RequestCategory: String, Codable, CaseIterable, Identifiable {
    case apparel = "Apparel & Merch"
    case artwork = "Custom Artwork/Logo"
    case print3D = "3D Print"
    case stickers = "Stickers & Accessories"
    case handmadeCraft = "Handmade Art / Craft"
    case customShirt = "Custom Shirt / Hoodie"
    case customStickers = "Custom Stickers"
    case customContent = "Custom Content"
    case general = "General Question"

    var id: String { rawValue }
}

enum RequestStatus: String, Codable, CaseIterable, Identifiable {
    case open = "Open Question"
    case quoted = "Quoted"
    case inProgress = "In Progress"
    case ready = "Ready"
    case completed = "Completed"

    var id: String { rawValue }
}

enum OrderStatus: String, Codable, CaseIterable, Identifiable {
    case awaitingPayment = "Awaiting Payment"
    case confirmed = "Confirmed"
    case printing = "Printing / Crafting"
    case shipped = "Shipped"
    case delivered = "Delivered"

    var id: String { rawValue }

    var next: OrderStatus? {
        switch self {
        case .awaitingPayment: return .confirmed
        case .confirmed: return .printing
        case .printing: return .shipped
        case .shipped: return .delivered
        case .delivered: return nil
        }
    }
}

enum MessageAuthor: String, Codable {
    case customer
    case creator
}

enum DesignLayerKind: String, Codable {
    case artwork
    case text
    case stamp
}

enum StampEmblem: String, Codable, CaseIterable, Identifiable {
    case diamond
    case drop
    case ring
    case star
    case bolt
    case moon
    case hex
    case wave

    var id: String { rawValue }

    var title: String {
        switch self {
        case .diamond: return "Diamond"
        case .drop: return "Drop"
        case .ring: return "Ring"
        case .star: return "Star"
        case .bolt: return "Bolt"
        case .moon: return "Moon"
        case .hex: return "Hex"
        case .wave: return "Wave"
        }
    }

    var systemImage: String {
        switch self {
        case .diamond: return "diamond.fill"
        case .drop: return "drop.fill"
        case .ring: return "circle"
        case .star: return "star.fill"
        case .bolt: return "bolt.fill"
        case .moon: return "moon.fill"
        case .hex: return "hexagon.fill"
        case .wave: return "water.waves"
        }
    }
}

enum StudioFont: String, Codable, CaseIterable, Identifiable {
    case system = "System"
    case rounded = "Rounded"
    case serif = "Serif"
    case mono = "Mono"
    case condensed = "Condensed"

    var id: String { rawValue }

    func font(size: CGFloat, bold: Bool) -> Font {
        let weight: Font.Weight = bold ? .bold : .regular
        switch self {
        case .system:
            return .system(size: size, weight: weight, design: .default)
        case .rounded:
            return .system(size: size, weight: weight, design: .rounded)
        case .serif:
            return .system(size: size, weight: weight, design: .serif)
        case .mono:
            return .system(size: size, weight: weight, design: .monospaced)
        case .condensed:
            return .system(size: size, weight: bold ? .heavy : .semibold, design: .default)
        }
    }
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        let r, g, b: Double
        switch cleaned.count {
        case 6:
            r = Double((value & 0xFF0000) >> 16) / 255
            g = Double((value & 0x00FF00) >> 8) / 255
            b = Double(value & 0x0000FF) / 255
        default:
            r = 1; g = 1; b = 1
        }
        self.init(red: r, green: g, blue: b)
    }
}

extension Decimal {
    var currencyString: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: self as NSDecimalNumber) ?? "$\(self)"
    }
}
