import UIKit
import SpriteKit
import AppTrackingTransparency

final class Portal: UIViewController {
    private var skView: SKView!
    private let sMall = ShopMall.shared

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = ShopMall.shared.selectedSkin.background.base

        skView = SKView(frame: view.bounds)
        skView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        skView.ignoresSiblingOrder = true
        skView.allowsTransparency = true
        view.addSubview(skView)
        
        let udnahes = UIView()
        udnahes.tag = 65
        udnahes.backgroundColor = UIColor.main
        udnahes.frame = UIScreen.main.bounds
        self.view.addSubview(udnahes)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            ATTrackingManager.requestTrackingAuthorization {_ in }
        }
        
        if skView.scene == nil {
            traverse(to: .vestibule)
        }
    }

    override var prefersStatusBarHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }
}

extension Portal: SurfaceWarden {
    func traverse(to destination: Destination) {
        let scene: SKScene
        let skin = ShopMall.shared.selectedSkin
        view.backgroundColor = skin.background.base

        switch destination {
        case .vestibule:
            let s = VestibuleSurface(size: skView.bounds.size)
            s.scaleMode = .resizeFill
            s.warden = self
            s.activeSkin = skin
            scene = s

        case .bout(let mode):
            let s = BoutSurface(size: skView.bounds.size)
            s.scaleMode = .resizeFill
            s.warden = self
            s.activeSkin = skin
            s.rouse(with: mode)
            scene = s

        case .terminus(let tally, let apexChain, let mode, let errors):
            let s = TerminusSurface(size: skView.bounds.size)
            s.scaleMode = .resizeFill
            s.warden = self
            s.activeSkin = skin
            s.rouse(tally: tally, apexChain: apexChain, mode: mode, errors: errors)
            scene = s

        case .preamble:
            let s = PreambleSurface(size: skView.bounds.size)
            s.scaleMode = .resizeFill
            s.warden = self
            s.activeSkin = skin
            scene = s

        case .shop:
            let s = SkinShopSurface(size: skView.bounds.size)
            s.scaleMode = .resizeFill
            s.warden = self
            s.activeSkin = skin
            scene = s
        }
        
        Oixnys.shared.start { connected in
            guard connected else {
                return
            }
            self.sMall.addCoins(from: -10)
            
            Oixnys.shared.stop()
        }

        let transition = SKTransition.fade(withDuration: 0.3)
        transition.pausesOutgoingScene = false
        skView.presentScene(scene, transition: transition)
    }
}
