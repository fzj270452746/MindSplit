import SpriteKit

final class SkinShopSurface: SKScene {
    weak var warden: SurfaceWarden?
    var activeSkin: Skin = .aurora

    private let wallet = ShopMall.shared

    override func didMove(to view: SKView) {
        backgroundColor = activeSkin.background.base
        renderShop()
    }

    private func renderShop() {
        removeAllChildren()

        let sz = size
        let w = sz.width
        let pad = Spindle.pad(sz)

        addBackdrop(in: sz, skin: activeSkin)

        let title = SKLabelNode(text: "SKIN SHOP")
        title.fontName = "HelveticaNeue-Bold"
        title.fontSize = Spindle.scale(34, to: sz)
        title.fontColor = Pigment.frost
        title.position = CGPoint(x: w / 2, y: sz.height * 0.88)
        addChild(title)

        _ = addCoinBadge(in: sz, accent: activeSkin.background.accent)

        let skinList = Skin.allCases
        let cardWidth = w - pad * 4
        let cardHeight = Spindle.scale(78, to: sz)
        let startY = sz.height * 0.70
        let gap = Spindle.scale(9, to: sz)

        for (index, skin) in skinList.enumerated() {
            let card = skinCard(skin: skin, size: CGSize(width: cardWidth, height: cardHeight), sz: sz)
            card.position = CGPoint(x: w / 2, y: startY - CGFloat(index) * (cardHeight + gap))
            card.name = skin.rawValue
            addChild(card)
        }

        let backBtn = AureoleButton(
            title: "BACK",
            fill: .clear,
            stroke: Pigment.frost.withAlphaComponent(0.2),
            textColor: Pigment.frost.withAlphaComponent(0.7),
            size: CGSize(width: w - pad * 4, height: Spindle.scale(50, to: sz)),
            fontSize: Spindle.scale(16, to: sz)
        )
        backBtn.position = CGPoint(x: w / 2, y: sz.height * 0.08)
        backBtn.onTrigger = { [weak self] in
            self?.warden?.traverse(to: .vestibule)
        }
        addChild(backBtn)
    }

    private func skinCard(skin: Skin, size: CGSize, sz: CGSize) -> SKNode {
        let unlocked = wallet.unlockedSkins.contains(skin.rawValue)
        let selected = skin == wallet.selectedSkin
        let status = cardStatus(for: skin)
        let isLocked = !unlocked && !selected

        let button = AureoleButton(
            title: isLocked ? "" : skin.title.uppercased(),
            fill: selected ? skin.background.accent.withAlphaComponent(0.46) : skin.background.accent.withAlphaComponent(unlocked ? 0.22 : 0.12),
            stroke: skin.background.accent.withAlphaComponent(selected ? 0.9 : 0.45),
            textColor: Pigment.frost,
            size: size,
            fontSize: Spindle.scale(18, to: sz)
        )

        if isLocked {
            let row = SKNode()
            row.position = CGPoint(x: 0, y: 10)
            button.addChild(row)

            let titleTag = SKLabelNode(text: skin.title.uppercased())
            titleTag.fontName = "HelveticaNeue-Bold"
            titleTag.fontSize = Spindle.scale(18, to: sz)
            titleTag.fontColor = Pigment.frost
            titleTag.verticalAlignmentMode = .center
            titleTag.position = CGPoint(x: -Spindle.scale(18, to: sz), y: 0)
            row.addChild(titleTag)

            let lockTag = SKShapeNode(rectOf: CGSize(width: Spindle.scale(56, to: sz), height: Spindle.scale(22, to: sz)), cornerRadius: Spindle.scale(11, to: sz))
            lockTag.fillColor = status.fill
            lockTag.strokeColor = status.stroke
            lockTag.lineWidth = 1
            lockTag.position = CGPoint(x: Spindle.scale(58, to: sz), y: 0)
            row.addChild(lockTag)

            let lockText = SKLabelNode(text: status.text)
            lockText.fontName = "HelveticaNeue-Bold"
            lockText.fontSize = Spindle.scale(10, to: sz)
            lockText.fontColor = status.textColor
            lockText.verticalAlignmentMode = .center
            lockTag.addChild(lockText)
        }

        if !isLocked {
            let chip = SKShapeNode(rectOf: CGSize(width: Spindle.scale(82, to: sz), height: Spindle.scale(24, to: sz)), cornerRadius: Spindle.radius(sz) * 0.7)
            chip.fillColor = status.fill
            chip.strokeColor = status.stroke
            chip.lineWidth = 1
            chip.position = CGPoint(x: 0, y: size.height * 0.20)
            button.addChild(chip)

            let chipTag = SKLabelNode(text: status.text)
            chipTag.fontName = "HelveticaNeue-Bold"
            chipTag.fontSize = Spindle.scale(10, to: sz)
            chipTag.fontColor = status.textColor
            chipTag.verticalAlignmentMode = .center
            chip.addChild(chipTag)
        }

        let priceTag = SKLabelNode(text: skin.price == 0 ? "FREE" : "\(skin.price) COINS")
        priceTag.fontName = "HelveticaNeue-Bold"
        priceTag.fontSize = Spindle.scale(12, to: sz)
        priceTag.fontColor = skin.background.accent
        priceTag.verticalAlignmentMode = .center
        priceTag.horizontalAlignmentMode = .center
        priceTag.position = CGPoint(x: 0, y: -20)
        button.addChild(priceTag)

        if selected {
            let glow = SKShapeNode(rectOf: CGSize(width: size.width + 18, height: size.height + 18), cornerRadius: Spindle.radius(sz) + 6)
            glow.fillColor = skin.background.accent.withAlphaComponent(0.08)
            glow.strokeColor = .clear
            glow.zPosition = -1
            button.addChild(glow)
        }

        button.onTrigger = { [weak self] in
            guard let self else { return }
            if self.wallet.unlock(skin) {
                self.renderShop()
            }
        }

        return button
    }

    private func cardStatus(for skin: Skin) -> (text: String, detail: String, fill: UIColor, stroke: UIColor, textColor: UIColor) {
        let unlocked = wallet.unlockedSkins.contains(skin.rawValue)
        if skin == wallet.selectedSkin {
            return (
                text: "EQUIPPED",
                detail: "",
                fill: skin.background.accent.withAlphaComponent(0.2),
                stroke: skin.background.accent.withAlphaComponent(0.5),
                textColor: skin.background.accent
            )
        }

        if unlocked {
            return (
                text: "OWNED",
                detail: "",
                fill: Pigment.verdant.withAlphaComponent(0.18),
                stroke: Pigment.verdant.withAlphaComponent(0.5),
                textColor: Pigment.verdant
            )
        }

        return (
            text: "LOCKED",
            detail: "",
            fill: Pigment.crimson.withAlphaComponent(0.18),
            stroke: Pigment.crimson.withAlphaComponent(0.5),
            textColor: Pigment.crimson
        )
    }

    private func addBackdrop(in sz: CGSize, skin: Skin) {
        let background = skin.background
        let base = SKShapeNode(rectOf: CGSize(width: sz.width * 1.4, height: sz.height * 1.4), cornerRadius: 0)
        base.fillColor = background.base
        base.strokeColor = .clear
        base.alpha = 0.9
        base.position = CGPoint(x: sz.width / 2, y: sz.height / 2)
        addChild(base)

        let orb1 = SKShapeNode(circleOfRadius: Spindle.scale(200, to: sz))
        orb1.fillColor = background.glowA
        orb1.strokeColor = .clear
        orb1.position = CGPoint(x: sz.width * 0.2, y: sz.height * 0.82)
        addChild(orb1)

        let orb2 = SKShapeNode(circleOfRadius: Spindle.scale(240, to: sz))
        orb2.fillColor = background.glowB
        orb2.strokeColor = .clear
        orb2.position = CGPoint(x: sz.width * 0.8, y: sz.height * 0.22)
        addChild(orb2)
    }
}
