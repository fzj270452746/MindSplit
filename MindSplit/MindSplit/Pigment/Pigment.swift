import UIKit

enum Pigment {
    static let abyss = UIColor(hex: "0A0A0F")
    static let midnight = UIColor(hex: "111827")
    static let dusk = UIColor(hex: "17213A")
    static let void = UIColor(hex: "12121A")
    static let cinder = UIColor(hex: "2A2A3A")
    static let frost = UIColor(hex: "E8E8F0")

    static let crimson = UIColor(hex: "FF3B6F")
    static let cobalt = UIColor(hex: "4DA6FF")
    static let verdant = UIColor(hex: "4DFFB8")
    static let amber = UIColor(hex: "FFD84D")

    static let aurora = UIColor(hex: "00D4FF")
    static let phosphor = UIColor(hex: "B84DFF")
    static let ember = UIColor(hex: "FF6B3D")

    static func forTincture(_ t: Tincture) -> UIColor {
        switch t {
        case .crimson: return crimson
        case .cobalt: return cobalt
        case .verdant: return verdant
        case .amber: return amber
        }
    }
}

extension UIColor {
    convenience init(hex: String) {
        let raw = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var int: UInt64 = 0
        Scanner(string: raw).scanHexInt64(&int)
        self.init(
            red: CGFloat((int >> 16) & 0xFF) / 255,
            green: CGFloat((int >> 8) & 0xFF) / 255,
            blue: CGFloat(int & 0xFF) / 255,
            alpha: 1
        )
    }
}
