import SpriteKit

final class TerminusSurface: SKScene {
    weak var warden: SurfaceWarden?
    var activeSkin: Skin = .aurora

    private var tally: Int = 0
    private var apexChain: Int = 0
    private var mode: Cadence = .classic
    private var errors = ErrorLedger()

    func rouse(tally: Int, apexChain: Int, mode: Cadence, errors: ErrorLedger) {
        self.tally = tally
        self.apexChain = apexChain
        self.mode = mode
        self.errors = errors

        let aegis = Aegis()
        aegis.etch(tally, mode: mode)
        ShopMall.shared.addCoins(from: tally)

        backgroundColor = activeSkin.background.base
        let sz = size
        let w = sz.width
        let pad = Spindle.pad(sz)

        _ = addCoinBadge(in: sz, accent: activeSkin.background.accent)

        let titleTag = SKLabelNode(text: "BOUT OVER")
        titleTag.fontName = "HelveticaNeue-Bold"
        titleTag.fontSize = Spindle.scale(34, to: sz)
        titleTag.fontColor = Pigment.frost
        titleTag.position = CGPoint(x: w / 2, y: sz.height * 0.72)
        addChild(titleTag)

        let scoreTag = SKLabelNode(text: "\(tally)")
        scoreTag.fontName = "HelveticaNeue-Bold"
        scoreTag.fontSize = Spindle.scale(60, to: sz)
        scoreTag.fontColor = Pigment.aurora
        scoreTag.position = CGPoint(x: w / 2, y: sz.height * 0.60)
        addChild(scoreTag)

        let scoreLabel = SKLabelNode(text: "SCORE")
        scoreLabel.fontName = "HelveticaNeue-Light"
        scoreLabel.fontSize = Spindle.scale(12, to: sz)
        scoreLabel.fontColor = Pigment.frost.withAlphaComponent(0.4)
        scoreLabel.position = CGPoint(x: w / 2, y: sz.height * 0.54)
        addChild(scoreLabel)

        let statY = sz.height * 0.45
        let best = Aegis().peek(mode: mode)

        addStat(label: "BEST", value: "\(best)", x: w * 0.3, y: statY, sz: sz)
        addStat(label: "MAX COMBO", value: "x\(apexChain)", x: w * 0.7, y: statY, sz: sz)

        addErrorStats(y: sz.height * 0.36, sz: sz)

        if tally >= best && tally > 0 {
            let crown = SKLabelNode(text: "NEW BEST!")
            crown.fontName = "HelveticaNeue-Bold"
            crown.fontSize = Spindle.scale(13, to: sz)
            crown.fontColor = Pigment.amber
            crown.position = CGPoint(x: w / 2, y: sz.height * 0.31)
            addChild(crown)
        }

        let replayBtn = AureoleButton(
            title: "REPLAY",
            fill: activeSkin.background.accent,
            size: CGSize(width: w - pad * 4, height: Spindle.scale(60, to: sz)),
            fontSize: Spindle.scale(20, to: sz)
        )
        replayBtn.position = CGPoint(x: w / 2, y: sz.height * 0.26)
        replayBtn.onTrigger = { [weak self] in
            self?.warden?.traverse(to: .bout(self?.mode ?? .classic))
        }
        addChild(replayBtn)

        let menuBtn = AureoleButton(
            title: "MENU",
            fill: .clear,
            stroke: activeSkin.background.accent.withAlphaComponent(0.3),
            textColor: Pigment.frost.withAlphaComponent(0.7),
            size: CGSize(width: w - pad * 4, height: Spindle.scale(48, to: sz)),
            fontSize: Spindle.scale(16, to: sz)
        )
        menuBtn.position = CGPoint(x: w / 2, y: sz.height * 0.16)
        menuBtn.onTrigger = { [weak self] in
            self?.warden?.traverse(to: .vestibule)
        }
        addChild(menuBtn)

        let shopBtn = SKLabelNode(text: "SKINS")
        shopBtn.fontName = "HelveticaNeue-Medium"
        shopBtn.fontSize = Spindle.scale(13, to: sz)
        shopBtn.fontColor = activeSkin.background.accent.withAlphaComponent(0.75)
        shopBtn.position = CGPoint(x: w / 2, y: sz.height * 0.09)
        shopBtn.name = "shop"
        addChild(shopBtn)
    }

    private func addStat(label: String, value: String, x: CGFloat, y: CGFloat, sz: CGSize) {
        let vl = SKLabelNode(text: value)
        vl.fontName = "HelveticaNeue-Bold"
        vl.fontSize = Spindle.scale(24, to: sz)
        vl.fontColor = Pigment.frost
        vl.position = CGPoint(x: x, y: y + 6)
        addChild(vl)

        let ll = SKLabelNode(text: label)
        ll.fontName = "HelveticaNeue-Light"
        ll.fontSize = Spindle.scale(11, to: sz)
        ll.fontColor = Pigment.frost.withAlphaComponent(0.4)
        ll.position = CGPoint(x: x, y: y - Spindle.scale(18, to: sz))
        addChild(ll)
    }

    private func addErrorStats(y: CGFloat, sz: CGSize) {
        let title = SKLabelNode(text: errors.total > 0 ? "WEAKEST: \(errors.weakest?.hint.uppercased() ?? "NONE")" : "NO ERRORS RECORDED")
        title.fontName = "HelveticaNeue-Bold"
        title.fontSize = Spindle.scale(12, to: sz)
        title.fontColor = errors.total > 0 ? Pigment.ember : Pigment.verdant
        title.position = CGPoint(x: sz.width / 2, y: y)
        addChild(title)

        let detail = SKLabelNode(text: "Mistakes: \(errors.total)")
        detail.fontName = "HelveticaNeue-Light"
        detail.fontSize = Spindle.scale(11, to: sz)
        detail.fontColor = Pigment.frost.withAlphaComponent(0.45)
        detail.position = CGPoint(x: sz.width / 2, y: y - Spindle.scale(18, to: sz))
        addChild(detail)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let loc = touch.location(in: self)
        if let shop = childNode(withName: "shop"), shop.contains(loc) {
            warden?.traverse(to: .shop)
        }
    }
}
