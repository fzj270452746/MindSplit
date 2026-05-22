import SpriteKit

final class AureoleButton: SKNode {
    private let shard: SKShapeNode
    private let tag: SKLabelNode
    private let glow: SKShapeNode

    var onTrigger: (() -> Void)?

    init(
        title: String,
        fill: UIColor,
        stroke: UIColor = .clear,
        textColor: UIColor = .white,
        size: CGSize = CGSize(width: 150, height: 64),
        fontSize: CGFloat = 20
    ) {
        let r = size.height / 2
        shard = SKShapeNode(rectOf: size, cornerRadius: r)
        tag = SKLabelNode(text: title)
        glow = SKShapeNode(rectOf: CGSize(width: size.width + 6, height: size.height + 6), cornerRadius: r + 3)

        super.init()

        glow.fillColor = fill.withAlphaComponent(0.3)
        glow.strokeColor = .clear
        glow.alpha = 0
        addChild(glow)

        shard.fillColor = fill
        shard.strokeColor = stroke
        shard.lineWidth = stroke == .clear ? 0 : 2
        addChild(shard)

        tag.fontName = "HelveticaNeue-Bold"
        tag.fontSize = fontSize
        tag.fontColor = textColor
        tag.verticalAlignmentMode = .center
        tag.horizontalAlignmentMode = .center
        tag.position = .zero
        addChild(tag)

        isUserInteractionEnabled = true
    }

    required init?(coder aDecoder: NSCoder) { fatalError() }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        let down = SKAction.group([
            SKAction.scale(to: 0.92, duration: 0.06),
            SKAction.fadeAlpha(to: 0.85, duration: 0.06)
        ])
        run(down)
        glow.alpha = 1
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        let up = SKAction.group([
            SKAction.scale(to: 1.0, duration: 0.08),
            SKAction.fadeAlpha(to: 1.0, duration: 0.08)
        ])
        run(up)
        glow.alpha = 0
        Nexus.select()
        onTrigger?()
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        let restore = SKAction.group([
            SKAction.scale(to: 1.0, duration: 0.08),
            SKAction.fadeAlpha(to: 1.0, duration: 0.08)
        ])
        run(restore)
        glow.alpha = 0
    }
}
