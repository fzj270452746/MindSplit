import SpriteKit

final class PreambleSurface: SKScene {
    weak var warden: SurfaceWarden?
    var activeSkin: Skin = .aurora

    private let pages: [(String, String, UIColor)] = [
        ("Conflicting Clues",
         "Each round shows a word, a text color,\na background, and a shape.\nThey are designed to confuse you.",
         Pigment.crimson),
        ("Follow the Rule",
         "A rule at the top tells you what to match.\nIt could be the word, text color,\nbackground, or shape.",
         Pigment.cobalt),
        ("Stay Sharp",
         "Rules switch every few rounds.\nBuild combos for higher scores.\nThree mistakes and the bout ends.",
         Pigment.verdant),
        ("Split Brain",
         "In Split Brain, the left and right halves\nuse different rules. Match the side\nwhere the target appears.",
         Pigment.phosphor),
        ("Master the Chaos",
         "Memory Mode hides the rule after a moment.\nFrenzy Mode switches rules constantly.\nCan you keep up?",
         Pigment.phosphor),
    ]

    private var pageIndex = 0
    private var dotNodes: [SKShapeNode] = []

    override func didMove(to view: SKView) {
        backgroundColor = activeSkin.background.base
        pageIndex = 0
        renderPage()
    }

    private func renderPage() {
        removeAllChildren()
        dotNodes.removeAll()

        let sz = size
        let w = sz.width
        let pad = Spindle.pad(sz)
        let page = pages[pageIndex]

        _ = addCoinBadge(in: sz, accent: activeSkin.background.accent, topInset: max(Spindle.scale(52, to: sz), pad * 2.5))

        let icon = SKShapeNode(circleOfRadius: Spindle.scale(28, to: sz))
        icon.fillColor = activeSkin.background.accent.withAlphaComponent(0.2)
        icon.strokeColor = activeSkin.background.accent
        icon.lineWidth = 2
        icon.position = CGPoint(x: w / 2, y: sz.height * 0.72)
        addChild(icon)

        let numTag = SKLabelNode(text: "\(pageIndex + 1)")
        numTag.fontName = "HelveticaNeue-Bold"
        numTag.fontSize = Spindle.scale(22, to: sz)
        numTag.fontColor = activeSkin.background.accent
        numTag.verticalAlignmentMode = .center
        icon.addChild(numTag)

        let titleTag = SKLabelNode(text: page.0)
        titleTag.fontName = "HelveticaNeue-Bold"
        titleTag.fontSize = Spindle.scale(26, to: sz)
        titleTag.fontColor = Pigment.frost
        titleTag.position = CGPoint(x: w / 2, y: sz.height * 0.60)
        addChild(titleTag)

        let bodyTag = SKLabelNode(text: page.1)
        bodyTag.fontName = "HelveticaNeue-Light"
        bodyTag.fontSize = Spindle.scale(15, to: sz)
        bodyTag.fontColor = Pigment.frost.withAlphaComponent(0.7)
        bodyTag.numberOfLines = 0
        bodyTag.preferredMaxLayoutWidth = w - pad * 4
        bodyTag.verticalAlignmentMode = .center
        bodyTag.position = CGPoint(x: w / 2, y: sz.height * 0.44)
        addChild(bodyTag)

        let dotCount = pages.count
        let dotGap = Spindle.scale(16, to: sz)
        let dotStartX = w / 2 - CGFloat(dotCount - 1) * dotGap / 2
        let dotY = sz.height * 0.22
        for i in 0..<dotCount {
            let dot = SKShapeNode(circleOfRadius: 4)
            dot.fillColor = i == pageIndex ? Pigment.frost : Pigment.cinder
            dot.strokeColor = .clear
            dot.position = CGPoint(x: dotStartX + CGFloat(i) * dotGap, y: dotY)
            addChild(dot)
            dotNodes.append(dot)
        }

        let isLast = pageIndex == pages.count - 1
        let nextBtn = AureoleButton(
            title: isLast ? "GOT IT" : "NEXT",
            fill: isLast ? Pigment.aurora : Pigment.cinder,
            stroke: isLast ? .clear : Pigment.frost.withAlphaComponent(0.15),
            size: CGSize(width: w - pad * 4, height: Spindle.scale(52, to: sz)),
            fontSize: Spindle.scale(17, to: sz)
        )
        nextBtn.position = CGPoint(x: w / 2, y: sz.height * 0.10)
        nextBtn.onTrigger = { [weak self] in
            guard let self else { return }
            if isLast {
                self.warden?.traverse(to: .vestibule)
            } else {
                self.pageIndex += 1
                self.renderPage()
            }
        }
        addChild(nextBtn)

        let skipTag = SKLabelNode(text: "SKIP")
        skipTag.fontName = "HelveticaNeue-Medium"
        skipTag.fontSize = Spindle.scale(13, to: sz)
        skipTag.fontColor = Pigment.frost.withAlphaComponent(0.35)
        skipTag.position = CGPoint(x: w / 2, y: sz.height * 0.04)
        skipTag.name = "skip"
        addChild(skipTag)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let loc = touch.location(in: self)
        if let skip = childNode(withName: "skip"), skip.contains(loc) {
            warden?.traverse(to: .vestibule)
        }
    }
}
