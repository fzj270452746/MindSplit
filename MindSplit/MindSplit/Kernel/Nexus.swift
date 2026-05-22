import UIKit

enum Nexus {
    static func tick() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func zap() {
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }

    static func select() {
        UISelectionFeedbackGenerator().selectionChanged()
    }
}
