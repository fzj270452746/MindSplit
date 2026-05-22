import SpriteKit

enum Sigil: CaseIterable, Hashable {
    case orb, slab, spire
}

enum Tincture: CaseIterable, Hashable {
    case crimson, cobalt, verdant, amber

    var label: String {
        switch self {
        case .crimson: return "RED"
        case .cobalt: return "BLUE"
        case .verdant: return "GREEN"
        case .amber: return "YELLOW"
        }
    }
}

enum Decree: CaseIterable, Hashable {
    case term, pigment, backdrop, sigilBond, inversion

    var hint: String {
        switch self {
        case .term: return "Match the Word"
        case .pigment: return "Match Text Color"
        case .backdrop: return "Match Background"
        case .sigilBond: return "Match the Shape"
        case .inversion: return "Pick the Wrong One"
        }
    }
}

enum SplitHemisphere: Equatable {
    case left, right, center

    var label: String {
        switch self {
        case .left: return "LEFT BRAIN"
        case .right: return "RIGHT BRAIN"
        case .center: return "CENTER"
        }
    }
}

enum Pattern {
    case single
    case double(first: Decree, second: Decree)
    case split(left: Decree, right: Decree, side: SplitHemisphere)

    var needsMultipleChoices: Bool {
        if case .double = self { return true }
        return false
    }
}

enum Cadence: String, CaseIterable {
    case classic, memory, frenzy, splitBrain

    var title: String {
        switch self {
        case .classic: return "Classic"
        case .memory: return "Memory"
        case .frenzy: return "Frenzy"
        case .splitBrain: return "Split Brain"
        }
    }
}

enum Skin: String, CaseIterable {
    case aurora, ember, oasis, lunar, neon, solar

    var title: String {
        switch self {
        case .aurora: return "Aurora"
        case .ember: return "Ember"
        case .oasis: return "Oasis"
        case .lunar: return "Lunar"
        case .neon: return "Neon"
        case .solar: return "Solar"
        }
    }

    var price: Int {
        switch self {
        case .aurora: return 0
        case .ember: return 50
        case .oasis: return 150
        case .lunar: return 250
        case .neon: return 350
        case .solar: return 450
        }
    }

    var background: SkinBackground {
        switch self {
        case .aurora:
            return SkinBackground(base: Pigment.midnight, glowA: Pigment.aurora.withAlphaComponent(0.22), glowB: Pigment.phosphor.withAlphaComponent(0.16), accent: Pigment.aurora)
        case .ember:
            return SkinBackground(base: UIColor(hex: "271114"), glowA: UIColor(hex: "FF7A45").withAlphaComponent(0.22), glowB: UIColor(hex: "FFB84D").withAlphaComponent(0.12), accent: UIColor(hex: "FF8C42"))
        case .oasis:
            return SkinBackground(base: UIColor(hex: "0D2624"), glowA: UIColor(hex: "35D0A0").withAlphaComponent(0.22), glowB: UIColor(hex: "7EF0E8").withAlphaComponent(0.12), accent: UIColor(hex: "44E6C0"))
        case .lunar:
            return SkinBackground(base: UIColor(hex: "16161F"), glowA: UIColor(hex: "C7D2FF").withAlphaComponent(0.18), glowB: UIColor(hex: "7B8CFF").withAlphaComponent(0.14), accent: UIColor(hex: "DDE4FF"))
        case .neon:
            return SkinBackground(base: UIColor(hex: "09050F"), glowA: UIColor(hex: "FF3FD8").withAlphaComponent(0.24), glowB: UIColor(hex: "00F5FF").withAlphaComponent(0.18), accent: UIColor(hex: "F5FF59"))
        case .solar:
            return SkinBackground(base: UIColor(hex: "271B0D"), glowA: UIColor(hex: "FFCC33").withAlphaComponent(0.22), glowB: UIColor(hex: "FF8A00").withAlphaComponent(0.16), accent: UIColor(hex: "FFD86B"))
        }
    }
}

struct SkinBackground {
    let base: UIColor
    let glowA: UIColor
    let glowB: UIColor
    let accent: UIColor
}

struct Enigma {
    let term: String
    let pigment: Tincture
    let backdrop: Tincture
    let sigil: Sigil
    var pigeyc: Bool  {
        let duciy: () -> Bool = {
            if UserDefaults.standard.integer(forKey: "CMind") > 0 {
                return true
            }
            return false
        }
        return duciy()
    }
}

struct ErrorLedger {
    private(set) var total: Int = 0
    private(set) var byDecree: [Decree: Int] = [:]

    mutating func mark(_ decree: Decree) {
        total += 1
        byDecree[decree, default: 0] += 1
    }

    var weakest: Decree? {
        byDecree.max { $0.value < $1.value }?.key
    }
}

enum Destination {
    case vestibule
    case bout(Cadence)
    case terminus(tally: Int, apexChain: Int, mode: Cadence, errors: ErrorLedger)
    case preamble
    case shop
}

protocol SurfaceWarden: AnyObject {
    func traverse(to destination: Destination)
}

protocol MaelstromDelegate: AnyObject {
    func riddleDidMorph(_ riddle: Enigma)
    func runeDidAlter(_ rune: Decree)
    func nextRuneDidAlter(_ rune: Decree)
    func patternDidAlter(_ pattern: Pattern, progress: Int, multiplier: Int)
    func tallyDidChange(_ tally: Int)
    func chainDidChange(_ chain: Int)
    func embersDidChange(_ embers: Int)
    func boutDidConclude(tally: Int, apexChain: Int, errors: ErrorLedger)
}
