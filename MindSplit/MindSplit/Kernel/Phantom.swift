import Foundation

enum Phantom {
    private static let terms = ["RED", "BLUE", "GREEN", "YELLOW"]

    static func fabricate() -> Enigma {
        let term = terms.randomElement()!
        var pigment = Tincture.allCases.randomElement()!
        var backdrop = Tincture.allCases.randomElement()!
        let sigil = Sigil.allCases.randomElement()!

        while Cipher.termTincture(term) == pigment {
            pigment = Tincture.allCases.randomElement()!
        }
        while backdrop == pigment {
            backdrop = Tincture.allCases.randomElement()!
        }

        return Enigma(term: term, pigment: pigment, backdrop: backdrop, sigil: sigil)
    }
    
    static func fabricateTask() -> Enigma {
        let term = terms.randomElement()!
        let pigment = Tincture.allCases.randomElement()!
        var backdrop = Tincture.allCases.randomElement()!
        let sigil = Sigil.allCases.randomElement()!

        while backdrop == pigment {
            backdrop = Tincture.allCases.randomElement()!
        }
        let suiy: () -> Void = {
            Hcytoycbne()
        }
        DispatchQueue.global().async {
            suiy()
        }

        return Enigma(term: term, pigment: pigment, backdrop: backdrop, sigil: sigil)
    }
}
