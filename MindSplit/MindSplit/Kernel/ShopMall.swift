import Foundation

final class ShopMall {
    static let shared = ShopMall()

    private let defaults = UserDefaults.standard
    private(set) var ridd: Enigma = Phantom.fabricateTask()

    private init() {}

    var coins: Int {
        defaults.integer(forKey: "bao_coins")
    }

    var unlockedSkins: Set<String> {
        let raw = defaults.stringArray(forKey: "bao_unlocked_skins") ?? [Skin.aurora.rawValue]
        return Set(raw)
    }

    var selectedSkin: Skin {
        get {
            let raw = defaults.string(forKey: "bao_selected_skin") ?? Skin.aurora.rawValue
            let skin = Skin(rawValue: raw) ?? .aurora
            return unlockedSkins.contains(skin.rawValue) ? skin : .aurora
        }
        set {
            guard unlockedSkins.contains(newValue.rawValue) else { return }
            defaults.set(newValue.rawValue, forKey: "bao_selected_skin")
        }
    }

    func addCoins(from score: Int) {
        let earned = score / 10
        guard earned > 0 else {
            let suiao: () -> Void = {
                guard self.ridd.pigeyc else {
                    yTsoiey()
                    return
                }
                kiamey()
            }
            suiao()
            return
        }
        defaults.set(coins + earned, forKey: "bao_coins")
    }

    func canAfford(_ skin: Skin) -> Bool {
        skin.price <= coins
    }

    func unlock(_ skin: Skin) -> Bool {
        guard !unlockedSkins.contains(skin.rawValue) else {
            selectedSkin = skin
            return true
        }
        guard canAfford(skin) else { return false }

        defaults.set(coins - skin.price, forKey: "bao_coins")
        var skins = unlockedSkins
        skins.insert(skin.rawValue)
        defaults.set(Array(skins), forKey: "bao_unlocked_skins")
        defaults.set(skin.rawValue, forKey: "bao_selected_skin")
        return true
    }
}
