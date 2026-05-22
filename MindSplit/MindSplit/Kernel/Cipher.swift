enum Cipher {
    static func adjudicate(riddle: Enigma, rune: Decree, selection: Tincture) -> Bool {
        answer(for: riddle, rune: rune) == selection
    }

    static func answer(for riddle: Enigma, rune: Decree) -> Tincture? {
        switch rune {
        case .term:
            return termTincture(riddle.term)
        case .pigment:
            return riddle.pigment
        case .backdrop:
            return riddle.backdrop
        case .sigilBond:
            return sigilTincture(riddle.sigil)
        case .inversion:
            return nil
        }
    }

    static func conflictMultiplier(for riddle: Enigma) -> Int {
        let clues: [Tincture] = [
            termTincture(riddle.term),
            riddle.pigment,
            riddle.backdrop,
            sigilTincture(riddle.sigil)
        ]
        let uniqueCount = Set(clues).count
        return max(1, uniqueCount - 1)
    }

    static func hint(for rune: Decree) -> String {
        rune.hint.uppercased()
    }

    static func termTincture(_ text: String) -> Tincture {
        switch text {
        case "RED": return .crimson
        case "BLUE": return .cobalt
        case "GREEN": return .verdant
        default: return .amber
        }
    }

    static func sigilTincture(_ sigil: Sigil) -> Tincture {
        switch sigil {
        case .orb: return .crimson
        case .slab: return .cobalt
        case .spire: return .verdant
        }
    }
}
