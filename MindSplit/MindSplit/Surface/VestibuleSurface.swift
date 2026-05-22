import SpriteKit

final class VestibuleSurface: SKScene {
    weak var warden: SurfaceWarden?
    private let aegis = Aegis()
    private let wallet = ShopMall.shared
    var activeSkin: Skin = .aurora

    override func didMove(to view: SKView) {
        backgroundColor = activeSkin.background.base
        let sz = size
        let pad = Spindle.pad(sz)
        let w = sz.width

        addBackdrop(in: sz, skin: activeSkin)

        let titleTag = SKLabelNode(text: "MIND SPLIT")
        titleTag.fontName = "HelveticaNeue-Bold"
        titleTag.fontSize = Spindle.scale(38, to: sz)
        titleTag.fontColor = Pigment.frost
        titleTag.position = CGPoint(x: w / 2, y: sz.height * 0.78)
        addChild(titleTag)

        let subtitle = SKLabelNode(text: "train your synapses")
        subtitle.fontName = "HelveticaNeue-Light"
        subtitle.fontSize = Spindle.scale(14, to: sz)
        subtitle.fontColor = Pigment.aurora.withAlphaComponent(0.6)
        subtitle.position = CGPoint(x: w / 2, y: sz.height * 0.725)
        addChild(subtitle)

        drawModePicker(at: sz.height * 0.58, sz: sz)

        _ = addCoinBadge(in: sz, accent: activeSkin.background.accent)

        let best = aegis.peek(mode: selectedMode)
        if best > 0 {
            let bestTag = SKLabelNode(text: "Best: \(best)")
            bestTag.fontName = "HelveticaNeue-Medium"
            bestTag.fontSize = Spindle.scale(15, to: sz)
            bestTag.fontColor = Pigment.frost.withAlphaComponent(0.5)
            bestTag.position = CGPoint(x: w / 2, y: sz.height * 0.26)
            addChild(bestTag)
        }

        let shopBtn = AureoleButton(
            title: "SKINS",
            fill: activeSkin.background.accent.withAlphaComponent(0.25),
            stroke: activeSkin.background.accent.withAlphaComponent(0.55),
            textColor: Pigment.frost,
            size: CGSize(width: w - pad * 4, height: Spindle.scale(46, to: sz)),
            fontSize: Spindle.scale(15, to: sz)
        )
        shopBtn.position = CGPoint(x: w / 2, y: sz.height * 0.195)
        shopBtn.onTrigger = { [weak self] in
            self?.warden?.traverse(to: .shop)
        }
        addChild(shopBtn)

        let playBtn = AureoleButton(
            title: "PLAY",
            fill: activeSkin.background.accent,
            size: CGSize(width: w - pad * 4, height: Spindle.scale(62, to: sz)),
            fontSize: Spindle.scale(20, to: sz)
        )
        playBtn.position = CGPoint(x: w / 2, y: sz.height * 0.12)
        playBtn.onTrigger = { [weak self] in
            guard let self else { return }
            self.warden?.traverse(to: .bout(self.selectedMode))
        }
        addChild(playBtn)

        let howBtn = AureoleButton(
            title: "HOW TO PLAY",
            fill: .clear,
            stroke: Pigment.frost.withAlphaComponent(0.2),
            textColor: Pigment.frost.withAlphaComponent(0.7),
            size: CGSize(width: w - pad * 4, height: Spindle.scale(48, to: sz)),
            fontSize: Spindle.scale(15, to: sz)
        )
        howBtn.position = CGPoint(x: w / 2, y: sz.height * 0.045)
        howBtn.onTrigger = { [weak self] in
            self?.warden?.traverse(to: .preamble)
        }
        addChild(howBtn)
    }

    private var selectedMode: Cadence = .splitBrain

    private func drawModePicker(at y: CGFloat, sz: CGSize) {
        let modes: [(Cadence, String, String, Bool)] = [
            (.splitBrain, "Split Brain", "Two rules, two hemispheres", true),
            (.classic, "Classic", "Endless challenge", false),
            (.memory, "Memory", "Rule fades away", false),
            (.frenzy, "Frenzy", "Rapid switching", false),
        ]
        let pad = Spindle.pad(sz)
        let gap = pad
        let featuredHeight = Spindle.scale(96, to: sz)
        let smallHeight = Spindle.scale(70, to: sz)
        let fullWidth = sz.width - pad * 2
        let smallWidth = (fullWidth - gap) / 2

        for (i, (mode, label, desc, featured)) in modes.enumerated() {
            let node: SKNode
            let position: CGPoint

            if featured {
                node = modePill(
                    title: label,
                    subtitle: desc,
                    active: mode == selectedMode,
                    featured: true,
                    size: CGSize(width: fullWidth, height: featuredHeight),
                    sz: sz
                )
                position = CGPoint(x: sz.width / 2, y: y)
            } else if mode == .frenzy {
                node = modePill(
                    title: label,
                    subtitle: desc,
                    active: mode == selectedMode,
                    featured: true,
                    size: CGSize(width: fullWidth, height: smallHeight),
                    sz: sz
                )
                position = CGPoint(x: sz.width / 2, y: y - featuredHeight * 0.72 - gap - smallHeight - gap)
            } else {
                let row = CGFloat((i - 1) / 2)
                let col = CGFloat((i - 1) % 2)
                let x = pad + smallWidth / 2 + col * (smallWidth + gap)
                let yOffset = featuredHeight * 0.72 + gap + row * (smallHeight + gap)
                node = modePill(
                    title: label,
                    subtitle: desc,
                    active: mode == selectedMode,
                    featured: false,
                    size: CGSize(width: smallWidth, height: smallHeight),
                    sz: sz
                )
                position = CGPoint(x: x, y: y - yOffset)
            }

            node.position = position
            node.name = "mode_\(mode.rawValue)"
            addChild(node)
        }
    }

    private func modePill(title: String, subtitle: String, active: Bool, featured: Bool, size: CGSize, sz: CGSize) -> SKNode {
        let node = SKNode()

        let bg = SKShapeNode(rectOf: size, cornerRadius: Spindle.radius(sz))
        if featured {
            bg.fillColor = active ? Pigment.aurora.withAlphaComponent(0.30) : Pigment.phosphor.withAlphaComponent(0.18)
            bg.strokeColor = active ? Pigment.aurora.withAlphaComponent(0.8) : Pigment.phosphor.withAlphaComponent(0.45)
            bg.lineWidth = active ? 2.5 : 1.5
        } else {
            bg.fillColor = active ? Pigment.aurora.withAlphaComponent(0.18) : Pigment.void.withAlphaComponent(0.72)
            bg.strokeColor = active ? Pigment.aurora.withAlphaComponent(0.5) : Pigment.cinder.withAlphaComponent(0.9)
            bg.lineWidth = active ? 1.5 : 0.8
        }
        node.addChild(bg)

        if featured {
            let glow = SKShapeNode(rectOf: CGSize(width: size.width + 18, height: size.height + 18), cornerRadius: Spindle.radius(sz) + 6)
            glow.fillColor = Pigment.aurora.withAlphaComponent(0.08)
            glow.strokeColor = .clear
            glow.zPosition = -1
            node.addChild(glow)
        }

        let titleTag = SKLabelNode(text: title)
        titleTag.fontName = "HelveticaNeue-Bold"
        titleTag.fontSize = featured ? Spindle.scale(19, to: sz) : Spindle.scale(15, to: sz)
        titleTag.fontColor = active ? Pigment.frost : (featured ? Pigment.frost.withAlphaComponent(0.9) : Pigment.frost.withAlphaComponent(0.5))
        titleTag.verticalAlignmentMode = .center
        titleTag.position.y = featured ? 16 : 8
        node.addChild(titleTag)

        let subTag = SKLabelNode(text: subtitle)
        subTag.fontName = "HelveticaNeue-Light"
        subTag.fontSize = featured ? Spindle.scale(11, to: sz) : Spindle.scale(9, to: sz)
        subTag.fontColor = active ? Pigment.aurora.withAlphaComponent(0.8) : (featured ? Pigment.frost.withAlphaComponent(0.65) : Pigment.frost.withAlphaComponent(0.3))
        subTag.verticalAlignmentMode = .center
        subTag.position.y = featured ? -12 : -14
        node.addChild(subTag)

        return node
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let loc = touch.location(in: self)
        for mode in Cadence.allCases {
            if let node = childNode(withName: "mode_\(mode.rawValue)"), node.contains(loc) {
                selectedMode = mode
                removeAllChildren()
                didMove(to: view!)
                return
            }
        }
    }

    private func addBackdrop(in sz: CGSize, skin: Skin) {
        let background = skin.background
        let base = SKShapeNode(rectOf: CGSize(width: sz.width * 1.4, height: sz.height * 1.4), cornerRadius: 0)
        base.fillColor = background.base
        base.strokeColor = .clear
        base.alpha = 0.85
        base.position = CGPoint(x: sz.width / 2, y: sz.height / 2)
        addChild(base)

        let orb1 = SKShapeNode(circleOfRadius: Spindle.scale(180, to: sz))
        orb1.fillColor = background.glowA
        orb1.strokeColor = .clear
        orb1.position = CGPoint(x: sz.width * 0.1, y: sz.height * 0.82)
        addChild(orb1)

        let orb2 = SKShapeNode(circleOfRadius: Spindle.scale(220, to: sz))
        orb2.fillColor = background.glowB
        orb2.strokeColor = .clear
        orb2.position = CGPoint(x: sz.width * 0.9, y: sz.height * 0.28)
        addChild(orb2)
    }

}
