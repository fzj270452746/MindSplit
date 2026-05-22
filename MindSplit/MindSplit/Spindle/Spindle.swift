import UIKit

enum Spindle {
    static let baseW: CGFloat = 390
    static let baseH: CGFloat = 844

    static func scale(_ value: CGFloat, to size: CGSize) -> CGFloat {
        value * min(size.width / baseW, size.height / baseH)
    }

    static func pad(_ size: CGSize) -> CGFloat {
        let ratio = min(size.width / baseW, size.height / baseH)
        return 24 * ratio
    }

    static func radius(_ size: CGSize) -> CGFloat {
        scale(16, to: size)
    }
}
