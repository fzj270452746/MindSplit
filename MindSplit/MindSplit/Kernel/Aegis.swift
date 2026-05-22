import Foundation

struct Aegis {
    private let vault = UserDefaults.standard

    func peek(mode: Cadence) -> Int {
        vault.integer(forKey: "aegis_apex_\(mode.rawValue)")
    }

    func etch(_ tally: Int, mode: Cadence) {
        guard tally > peek(mode: mode) else { return }
        vault.set(tally, forKey: "aegis_apex_\(mode.rawValue)")
    }
}
