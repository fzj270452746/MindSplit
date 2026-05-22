import SpriteKit

final class PrismOverlay: SKNode {
    private let umbra: SKShapeNode
    private let chalice: SKShapeNode
    private var buttons: [AureoleButton] = []
    private var onDismiss: (() -> Void)?

    init(size: CGSize) {
        umbra = SKShapeNode(rectOf: size)
        umbra.fillColor = UIColor.black.withAlphaComponent(0.65)
        umbra.strokeColor = .clear
        umbra.position = .zero

        let panelW = size.width * 0.78
        let panelH = size.height * 0.32
        chalice = SKShapeNode(
            rectOf: CGSize(width: panelW, height: panelH),
            cornerRadius: Spindle.radius(size) * 1.5
        )
        chalice.fillColor = Pigment.void
        chalice.strokeColor = Pigment.aurora.withAlphaComponent(0.3)
        chalice.lineWidth = 1.5

        super.init()
        addChild(umbra)
        addChild(chalice)
        zPosition = 100
        alpha = 0
    }

    required init?(coder aDecoder: NSCoder) { fatalError() }

    func unfurl(
        title: String,
        message: String,
        confirmTitle: String = "OK",
        cancelTitle: String? = nil,
        onConfirm: @escaping () -> Void,
        onCancel: (() -> Void)? = nil
    ) {
        chalice.removeAllChildren()
        buttons.removeAll()

        let titleTag = SKLabelNode(text: title)
        titleTag.fontName = "HelveticaNeue-Bold"
        titleTag.fontSize = 22
        titleTag.fontColor = Pigment.frost
        titleTag.verticalAlignmentMode = .center
        titleTag.position.y = chalice.frame.height * 0.22
        chalice.addChild(titleTag)

        let msgTag = SKLabelNode(text: message)
        msgTag.fontName = "HelveticaNeue-Light"
        msgTag.fontSize = 15
        msgTag.fontColor = Pigment.frost.withAlphaComponent(0.7)
        msgTag.verticalAlignmentMode = .center
        msgTag.preferredMaxLayoutWidth = chalice.frame.width * 0.8
        msgTag.numberOfLines = 0
        msgTag.position.y = -6
        chalice.addChild(msgTag)

        let btnW = chalice.frame.width * 0.38
        let btnH: CGFloat = 46
        let btnY: CGFloat = -chalice.frame.height * 0.25

        if let cancelTitle {
            let cancelBtn = AureoleButton(
                title: cancelTitle,
                fill: Pigment.cinder,
                stroke: Pigment.frost.withAlphaComponent(0.15),
                size: CGSize(width: btnW, height: btnH),
                fontSize: 16
            )
            cancelBtn.position.x = -(btnW / 2 + 10)
            cancelBtn.position.y = btnY
            cancelBtn.onTrigger = { [weak self] in
                self?.sundering()
                onCancel?()
            }
            chalice.addChild(cancelBtn)
            buttons.append(cancelBtn)
        }

        let confirmBtn = AureoleButton(
            title: confirmTitle,
            fill: Pigment.aurora,
            size: CGSize(width: btnW, height: btnH),
            fontSize: 16
        )
        confirmBtn.position.x = cancelTitle != nil ? (btnW / 2 + 10) : 0
        confirmBtn.position.y = btnY
        confirmBtn.onTrigger = { [weak self] in
            self?.sundering()
            onConfirm()
        }
        chalice.addChild(confirmBtn)
        buttons.append(confirmBtn)

        run(SKAction.fadeIn(withDuration: 0.22))
    }

    func sundering() {
        run(SKAction.sequence([
            SKAction.fadeOut(withDuration: 0.15),
            SKAction.removeFromParent()
        ]))
    }
}
