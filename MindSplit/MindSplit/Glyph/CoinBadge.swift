import SpriteKit

extension SKScene {
    func addCoinBadge(in sz: CGSize, accent: UIColor, topInset: CGFloat? = nil) -> SKNode {
        let wallet = ShopMall.shared
        let pad = Spindle.pad(sz)
        let resolvedTopInset = topInset ?? max(Spindle.scale(52, to: sz), pad * 2.5)

        let badgeWidth = Spindle.scale(96, to: sz)
        let badgeHeight = Spindle.scale(36, to: sz)
        let badge = SKShapeNode(rectOf: CGSize(width: badgeWidth, height: badgeHeight), cornerRadius: badgeHeight / 2)
        badge.fillColor = Pigment.frost.withAlphaComponent(0.08)
        badge.strokeColor = accent.withAlphaComponent(0.28)
        badge.lineWidth = 1.2
        badge.position = CGPoint(x: sz.width - pad * 2 - badgeWidth / 2, y: sz.height - resolvedTopInset)
        addChild(badge)

        let coin = SKSpriteNode(imageNamed: "coins")
        coin.size = CGSize(width: Spindle.scale(18, to: sz), height: Spindle.scale(18, to: sz))
        coin.position = CGPoint(x: -badgeWidth * 0.22, y: 0)
        badge.addChild(coin)

        let amountTag = SKLabelNode(text: "\(wallet.coins)")
        amountTag.fontName = "HelveticaNeue-Bold"
        amountTag.fontSize = Spindle.scale(16, to: sz)
        amountTag.fontColor = Pigment.frost
        amountTag.verticalAlignmentMode = .center
        amountTag.horizontalAlignmentMode = .left
        amountTag.position = CGPoint(x: -badgeWidth * 0.03, y: 0)
        badge.addChild(amountTag)

        return badge
    }
}
