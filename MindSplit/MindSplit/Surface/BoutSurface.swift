import SpriteKit

final class BoutSurface: SKScene {
    weak var warden: SurfaceWarden?
    var activeSkin: Skin = .aurora

    private let maelstrom = Maelstrom()
    private var chromaNodes: [Tincture: AureoleButton] = [:]
    private var decreeTag: SKLabelNode!
    private var nextDecreeTag: SKLabelNode!
    private var patternTag: SKLabelNode!
    private var multiplierTag: SKLabelNode!
    private var tallyTag: SKLabelNode!
    private var chainTag: SKLabelNode!
    private var cadenceBar: SKShapeNode!
    private var cadenceTrack: SKShapeNode!
    private var lodestone: SKNode!
    private var splitHintRoot: SKNode!
    private var leftHintValueTag: SKLabelNode!
    private var rightHintValueTag: SKLabelNode!
    private var emblemNodes: [SKShapeNode] = []

    private var currentMode: Cadence = .classic

    private var isSplitBrain: Bool {
        currentMode == .splitBrain
    }

    func rouse(with mode: Cadence) {
        currentMode = mode
        maelstrom.delegate = self
        etchInterface()
        maelstrom.kindle(mode: mode)
    }

    private func etchInterface() {
        backgroundColor = activeSkin.background.base
        let sz = size
        let w = sz.width
        let pad = Spindle.pad(sz)
        let splitBrain = isSplitBrain

        tallyTag = SKLabelNode(text: "0")
        tallyTag.fontName = "HelveticaNeue-Bold"
        tallyTag.fontSize = Spindle.scale(26, to: sz)
        tallyTag.fontColor = Pigment.frost
        tallyTag.position = CGPoint(x: pad * 2, y: sz.height - pad * 2.2)
        tallyTag.horizontalAlignmentMode = .left
        addChild(tallyTag)

        chainTag = SKLabelNode(text: "")
        chainTag.fontName = "HelveticaNeue-Bold"
        chainTag.fontSize = Spindle.scale(16, to: sz)
        chainTag.fontColor = Pigment.amber
        chainTag.position = CGPoint(x: pad * 2, y: sz.height - pad * 3.8)
        chainTag.horizontalAlignmentMode = .left
        addChild(chainTag)

        for i in 0..<3 {
            let dot = SKShapeNode(circleOfRadius: Spindle.scale(6, to: sz))
            dot.fillColor = activeSkin.background.accent
            dot.strokeColor = .clear
            dot.position = CGPoint(x: w - pad * 2 - CGFloat(3 - i) * Spindle.scale(20, to: sz),
                                    y: sz.height - pad * 2.2)
            addChild(dot)
            emblemNodes.append(dot)
        }

        let barW = w - pad * 4
        let barH: CGFloat = 4
        let barY = sz.height - pad * 4.5
        cadenceTrack = SKShapeNode(rectOf: CGSize(width: barW, height: barH), cornerRadius: 2)
        cadenceTrack.fillColor = Pigment.cinder
        cadenceTrack.strokeColor = .clear
        cadenceTrack.position = CGPoint(x: w / 2, y: barY)
        addChild(cadenceTrack)

        cadenceBar = SKShapeNode(rectOf: CGSize(width: barW, height: barH), cornerRadius: 2)
        cadenceBar.fillColor = activeSkin.background.accent
        cadenceBar.strokeColor = .clear
        cadenceTrack.addChild(cadenceBar)

        decreeTag = SKLabelNode(text: "")
        decreeTag.fontName = "HelveticaNeue-Bold"
        decreeTag.fontSize = Spindle.scale(16, to: sz)
        decreeTag.fontColor = activeSkin.background.accent
        decreeTag.position = CGPoint(x: w / 2, y: barY - pad * 1.8)
        addChild(decreeTag)

        nextDecreeTag = SKLabelNode(text: "")
        nextDecreeTag.fontName = "HelveticaNeue-Medium"
        nextDecreeTag.fontSize = Spindle.scale(11, to: sz)
        nextDecreeTag.fontColor = Pigment.frost.withAlphaComponent(0.45)
        nextDecreeTag.position = CGPoint(x: w / 2, y: decreeTag.position.y - pad * 1.1)
        addChild(nextDecreeTag)

        patternTag = SKLabelNode(text: "")
        patternTag.fontName = "HelveticaNeue-Bold"
        patternTag.fontSize = Spindle.scale(splitBrain ? 11 : 12, to: sz)
        patternTag.fontColor = activeSkin.background.accent
        patternTag.position = CGPoint(x: w / 2, y: sz.height * (splitBrain ? 0.37 : 0.34))
        addChild(patternTag)

        multiplierTag = SKLabelNode(text: "")
        multiplierTag.fontName = "HelveticaNeue-Bold"
        multiplierTag.fontSize = Spindle.scale(splitBrain ? 12 : 13, to: sz)
        multiplierTag.fontColor = activeSkin.background.accent
        multiplierTag.position = CGPoint(x: w / 2, y: sz.height * (splitBrain ? 0.335 : 0.30))
        addChild(multiplierTag)

        lodestone = SKNode()
        lodestone.position = CGPoint(x: w / 2, y: sz.height * (splitBrain ? 0.62 : 0.48))
        addChild(lodestone)

        if splitBrain {
            splitHintRoot = SKNode()
            addChild(splitHintRoot)

            let hintSize = CGSize(width: w * 0.33, height: Spindle.scale(62, to: sz))
            let splitDisplaySize = Spindle.scale(130, to: sz)
            let hintY = lodestone.position.y - splitDisplaySize / 2 - Spindle.scale(30, to: sz) - hintSize.height / 2

            let leftHint = splitHintPanel(
                title: "LEFT",
                value: "",
                size: hintSize,
                fill: Pigment.void.withAlphaComponent(0.88),
                stroke: activeSkin.background.accent.withAlphaComponent(0.72),
                titleColor: activeSkin.background.accent,
                valueColor: Pigment.frost,
                sz: sz,
                valueBinding: &leftHintValueTag
            )
            leftHint.position = CGPoint(x: w / 2 - hintSize.width / 2 - Spindle.scale(12, to: sz), y: hintY)
            splitHintRoot.addChild(leftHint)

            let rightHint = splitHintPanel(
                title: "RIGHT",
                value: "",
                size: hintSize,
                fill: Pigment.cinder.withAlphaComponent(0.90),
                stroke: activeSkin.background.accent.withAlphaComponent(0.68),
                titleColor: activeSkin.background.accent,
                valueColor: Pigment.frost,
                sz: sz,
                valueBinding: &rightHintValueTag
            )
            rightHint.position = CGPoint(x: w / 2 + hintSize.width / 2 + Spindle.scale(12, to: sz), y: hintY)
            splitHintRoot.addChild(rightHint)
        }

        let btnSize = CGSize(width: w * (splitBrain ? 0.34 : 0.38), height: Spindle.scale(splitBrain ? 66 : 72, to: sz))
        let gap: CGFloat = Spindle.scale(splitBrain ? 12 : 14, to: sz)
        let gridY = sz.height * (splitBrain ? 0.14 : 0.20)

        let configs: [(Tincture, CGFloat, CGFloat)] = [
            (.crimson, -(btnSize.width / 2 + gap / 2), gridY + btnSize.height / 2 + gap / 2),
            (.cobalt, (btnSize.width / 2 + gap / 2), gridY + btnSize.height / 2 + gap / 2),
            (.verdant, -(btnSize.width / 2 + gap / 2), gridY - btnSize.height / 2 - gap / 2),
            (.amber, (btnSize.width / 2 + gap / 2), gridY - btnSize.height / 2 - gap / 2),
        ]

        for (tincture, x, y) in configs {
            let btn = AureoleButton(
                title: tincture.label,
                fill: Pigment.forTincture(tincture),
                size: btnSize,
                fontSize: Spindle.scale(18, to: sz)
            )
            btn.position = CGPoint(x: w / 2 + x, y: y)
            btn.onTrigger = { [weak self] in
                self?.maelstrom.invoke(choice: tincture)
            }
            addChild(btn)
            chromaNodes[tincture] = btn
        }
    }

    private func refurbishRiddle() {
        lodestone.removeAllChildren()
        let riddle = maelstrom.riddle
        let sz = size
        let targetX: CGFloat
        switch maelstrom.pattern {
        case .split(_, _, let side):
            targetX = side == .left ? sz.width * 0.28 : sz.width * 0.72
        default:
            targetX = sz.width / 2
        }
        lodestone.position = CGPoint(x: targetX, y: sz.height * (currentMode == .splitBrain ? 0.62 : 0.48))

        let shapeSize = Spindle.scale(130, to: sz)
        let shapeNode = sigilPath(riddle.sigil, radius: shapeSize / 2)
        shapeNode.fillColor = Pigment.forTincture(riddle.backdrop).withAlphaComponent(0.35)
        shapeNode.strokeColor = Pigment.forTincture(riddle.pigment)
        shapeNode.lineWidth = 3
        shapeNode.glowWidth = 1
        lodestone.addChild(shapeNode)

        let termTag = SKLabelNode(text: riddle.term)
        termTag.fontName = "HelveticaNeue-Bold"
        termTag.fontSize = Spindle.scale(30, to: sz)
        termTag.fontColor = Pigment.forTincture(riddle.pigment)
        termTag.verticalAlignmentMode = .center
        lodestone.addChild(termTag)

        lodestone.setScale(0)
        lodestone.run(SKAction.sequence([
            SKAction.scale(to: 1.12, duration: 0.10),
            SKAction.scale(to: 0.94, duration: 0.07),
            SKAction.scale(to: 1.0, duration: 0.07)
        ]))
    }

    private func sigilPath(_ sigil: Sigil, radius: CGFloat) -> SKShapeNode {
        switch sigil {
        case .orb:
            return SKShapeNode(circleOfRadius: radius)
        case .slab:
            return SKShapeNode(rectOf: CGSize(width: radius * 2, height: radius * 2), cornerRadius: Spindle.radius(size) * 0.8)
        case .spire:
            let path = CGMutablePath()
            let r = radius
            path.move(to: CGPoint(x: 0, y: r))
            path.addLine(to: CGPoint(x: -r * 0.866, y: -r * 0.5))
            path.addLine(to: CGPoint(x: r * 0.866, y: -r * 0.5))
            path.closeSubpath()
            return SKShapeNode(path: path)
        }
    }

    private func flashFeedback(correct: Bool) {
        let flash = SKShapeNode(rectOf: size)
        flash.fillColor = correct ? Pigment.verdant.withAlphaComponent(0.2) : Pigment.crimson.withAlphaComponent(0.25)
        flash.strokeColor = .clear
        flash.position = CGPoint(x: size.width / 2, y: size.height / 2)
        flash.zPosition = 50
        addChild(flash)
        flash.run(SKAction.sequence([
            SKAction.fadeOut(withDuration: 0.35),
            SKAction.removeFromParent()
        ]))
    }

    private func splitHintPanel(title: String, value: String, size: CGSize, fill: UIColor, stroke: UIColor, titleColor: UIColor, valueColor: UIColor, sz: CGSize, valueBinding: inout SKLabelNode?) -> SKNode {
        let node = SKNode()

        let bg = SKShapeNode(rectOf: size, cornerRadius: Spindle.radius(sz))
        bg.fillColor = fill
        bg.strokeColor = stroke
        bg.lineWidth = 2
        node.addChild(bg)

        let titleTag = SKLabelNode(text: title)
        titleTag.fontName = "HelveticaNeue-Bold"
        titleTag.fontSize = Spindle.scale(10, to: sz)
        titleTag.fontColor = titleColor
        titleTag.position = CGPoint(x: 0, y: 14)
        node.addChild(titleTag)

        let valueTag = SKLabelNode(text: value)
        valueTag.fontName = "HelveticaNeue-Bold"
        valueTag.fontSize = Spindle.scale(12, to: sz)
        valueTag.fontColor = valueColor
        valueTag.position = CGPoint(x: 0, y: -8)
        node.addChild(valueTag)
        valueBinding = valueTag

        return node
    }
}

extension BoutSurface: MaelstromDelegate {
    func riddleDidMorph(_ riddle: Enigma) {
        refurbishRiddle()
    }

    func runeDidAlter(_ rune: Decree) {
        decreeTag.text = Cipher.hint(for: rune)
        decreeTag.alpha = 1
        decreeTag.removeAllActions()

        let glitch = SKAction.sequence([
            SKAction.moveBy(x: 4, y: 0, duration: 0.03),
            SKAction.moveBy(x: -8, y: 0, duration: 0.03),
            SKAction.moveBy(x: 4, y: 0, duration: 0.03)
        ])
        decreeTag.run(glitch)

        let flash = SKShapeNode(rectOf: CGSize(width: size.width, height: 2))
        flash.fillColor = Pigment.phosphor
        flash.strokeColor = .clear
        flash.position = decreeTag.position
        flash.zPosition = 10
        addChild(flash)
        flash.run(SKAction.sequence([
            SKAction.fadeOut(withDuration: 0.2),
            SKAction.removeFromParent()
        ]))

        if currentMode == .memory {
            decreeTag.run(SKAction.sequence([
                SKAction.wait(forDuration: 1.8),
                SKAction.fadeOut(withDuration: 0.4)
            ]))
        }
    }

    func nextRuneDidAlter(_ rune: Decree) {
        nextDecreeTag.text = "NEXT: \(Cipher.hint(for: rune))"
    }

    func patternDidAlter(_ pattern: Pattern, progress: Int, multiplier: Int) {
        multiplierTag.text = multiplier > 1 ? "CONFLICT x\(multiplier)" : ""

        switch pattern {
        case .single:
            patternTag.text = currentMode == .splitBrain ? "" : ""
            if currentMode == .splitBrain {
                leftHintValueTag.text = Cipher.hint(for: maelstrom.rune)
                rightHintValueTag.text = Cipher.hint(for: maelstrom.nextRune)
            }
        case .double(let first, let second):
            let step = progress == 0 ? "1/2" : "2/2"
            let active = progress == 0 ? first : second
            patternTag.text = currentMode == .splitBrain ? "" : "DOUBLE \(step): \(Cipher.hint(for: active))"
        case .split(let left, let right, let side):
            patternTag.text = currentMode == .splitBrain ? "" : "LEFT: \(Cipher.hint(for: left))   •   RIGHT: \(Cipher.hint(for: right))"
            if currentMode == .splitBrain {
                leftHintValueTag.text = Cipher.hint(for: left)
                rightHintValueTag.text = Cipher.hint(for: right)
            }
        }

        patternTag.run(SKAction.sequence([
            SKAction.scale(to: 1.2, duration: 0.06),
            SKAction.scale(to: 1.0, duration: 0.08)
        ]))
    }

    func tallyDidChange(_ tally: Int) {
        tallyTag.text = "\(tally)"
        let pop = SKAction.sequence([
            SKAction.scale(to: 1.3, duration: 0.06),
            SKAction.scale(to: 1.0, duration: 0.08)
        ])
        tallyTag.run(pop)
        flashFeedback(correct: true)
    }

    func chainDidChange(_ chain: Int) {
        chainTag.text = chain > 1 ? "x\(chain)" : ""
        if chain > 1 {
            chainTag.run(SKAction.sequence([
                SKAction.scale(to: 1.4, duration: 0.06),
                SKAction.scale(to: 1.0, duration: 0.08)
            ]))
        }
    }

    func embersDidChange(_ embers: Int) {
        for (i, dot) in emblemNodes.enumerated() {
            dot.fillColor = i < embers ? Pigment.ember : Pigment.cinder
        }
        if embers < 3 {
            flashFeedback(correct: false)
        }
    }

    func boutDidConclude(tally: Int, apexChain: Int, errors: ErrorLedger) {
        run(SKAction.sequence([
            SKAction.wait(forDuration: 0.4),
            SKAction.run { [weak self] in
                guard let self else { return }
                self.warden?.traverse(to: .terminus(tally: tally, apexChain: apexChain, mode: self.currentMode, errors: errors))
            }
        ]))
    }

    override func update(_ currentTime: TimeInterval) {
        let f = maelstrom.residueFraction
        cadenceBar.xScale = CGFloat(f)
        cadenceBar.fillColor = f > 0.3 ? Pigment.aurora : Pigment.ember
    }
}
