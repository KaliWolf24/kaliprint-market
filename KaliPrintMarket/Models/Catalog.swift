import SwiftUI

enum ProductCategory: String, Codable, CaseIterable, Identifiable {
    case all = "All"
    case apparel = "Apparel"
    case accessories = "Accessories"
    case home = "Home & Art"
    case print3D = "3D Print"

    var id: String { rawValue }
}

enum ProductBase: String, Codable, CaseIterable, Identifiable {
    case oversizedHoodie
    case heavyweightTee
    case fleeceCrewneck
    case stickerPack
    case toteBag
    case phoneCase
    case ceramicMug
    case artPoster
    case dadHat
    case custom3DPrint

    var id: String { rawValue }

    var name: String {
        switch self {
        case .oversizedHoodie: return "Oversized Hoodie"
        case .heavyweightTee: return "Heavyweight Tee"
        case .fleeceCrewneck: return "Fleece Crewneck"
        case .stickerPack: return "Die-Cut Vinyl Sticker Pack"
        case .toteBag: return "Canvas Tote Bag"
        case .phoneCase: return "Tough Phone Case"
        case .ceramicMug: return "Ceramic Mug"
        case .artPoster: return "Matte Art Poster"
        case .dadHat: return "Embroidered Dad Hat"
        case .custom3DPrint: return "Custom 3D Print"
        }
    }

    var price: Decimal {
        switch self {
        case .oversizedHoodie: return 48
        case .heavyweightTee: return 28
        case .fleeceCrewneck: return 42
        case .stickerPack: return 8
        case .toteBag: return 22
        case .phoneCase: return 26
        case .ceramicMug: return 18
        case .artPoster: return 24
        case .dadHat: return 29
        case .custom3DPrint: return 35
        }
    }

    var category: ProductCategory {
        switch self {
        case .oversizedHoodie, .heavyweightTee, .fleeceCrewneck, .dadHat:
            return .apparel
        case .stickerPack, .toteBag, .phoneCase:
            return .accessories
        case .ceramicMug, .artPoster:
            return .home
        case .custom3DPrint:
            return .print3D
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
        case .toteBag:
            return "Natural canvas tote with a wide front print area."
        case .phoneCase:
            return "Impact-resistant tough case with a full-back print surface."
        case .ceramicMug:
            return "Gloss ceramic mug wrapped with your artwork."
        case .artPoster:
            return "Museum-weight matte poster for wall-ready artwork."
        case .dadHat:
            return "Unstructured dad hat finished with custom embroidery artwork."
        case .custom3DPrint:
            return "Physical custom 3D print produced from your design or reference."
        }
    }

    var sizes: [String] {
        switch self {
        case .oversizedHoodie, .heavyweightTee, .fleeceCrewneck:
            return ["S", "M", "L", "XL", "2XL"]
        case .stickerPack:
            return ["Standard Pack"]
        case .toteBag, .dadHat:
            return ["One Size"]
        case .phoneCase:
            return ["iPhone", "iPhone Pro", "iPhone Pro Max"]
        case .ceramicMug:
            return ["11 oz"]
        case .artPoster:
            return ["12×18", "18×24"]
        case .custom3DPrint:
            return ["Small", "Medium", "Large"]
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
                ProductSwatch(id: "clear", name: "Clear Vinyl", hex: "D9E4EE"),
                ProductSwatch(id: "holographic", name: "Holographic", hex: "C9B6F2")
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
        case .custom3DPrint:
            return [
                ProductSwatch(id: "obsidian", name: "Obsidian", hex: "1B1B20"),
                ProductSwatch(id: "ivory", name: "Ivory", hex: "EFE6D6"),
                ProductSwatch(id: "gold", name: "Gold Silk", hex: "C9A45A"),
                ProductSwatch(id: "violet", name: "Violet", hex: "6A4FB3")
            ]
        }
    }

    var defaultColor: ProductSwatch { colors[0] }
    var defaultSize: String { sizes[0] }

    var isApparel: Bool {
        switch self {
        case .oversizedHoodie, .heavyweightTee, .fleeceCrewneck, .dadHat:
            return true
        default:
            return false
        }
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

    var id: String { rawValue }
}

enum RequestCategory: String, Codable, CaseIterable, Identifiable {
    case apparel = "Apparel & Merch"
    case artwork = "Custom Artwork/Logo"
    case print3D = "3D Print"
    case stickers = "Stickers & Accessories"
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
