import SpriteKit
import StoreKit

// MARK: - SettingsScene
class SettingsScene: BaseScene {
    override func didMove(to view: SKView) {
        super.didMove(to: view)
        
        let title = SKLabelNode(fontNamed: "AvenirNext-Bold")
        title.text = "Settings"
        title.fontSize = 40
        title.position = CGPoint(x: frame.midX, y: frame.height * 0.85)
        addChild(title)

        let resetDataButton = createStyledButton(text: "Reset Data", size: CGSize(width: 250, height: 60), name: "Reset Data")
        resetDataButton.position = CGPoint(x: frame.midX, y: frame.midY + 80)
        addChild(resetDataButton)

        let privacyButton = createStyledButton(text: "Privacy Policy", size: CGSize(width: 250, height: 60), name: "Privacy Policy")
        privacyButton.position = CGPoint(x: frame.midX, y: frame.midY)
        addChild(privacyButton)

        let rateButton = createStyledButton(text: "Rate App", size: CGSize(width: 250, height: 60), name: "Rate App")
        rateButton.position = CGPoint(x: frame.midX, y: frame.midY - 80)
        addChild(rateButton)

        let backButton = createStyledButton(text: "Back", size: CGSize(width: 150, height: 50), name: "Back")
        backButton.position = CGPoint(x: frame.midX, y: frame.height * 0.15)
        addChild(backButton)
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        
        for node in nodes(at: location) {
            switch node.name ?? node.parent?.name {
            case "Back": transition(to: MainMenuScene.self)
            case "Reset Data": viewModel?.requestReset()
            case "Privacy Policy":
                if let url = URL(string: "https://telegra.ph/Privacy-Policy-for-BallskoDrop-08-05") {
                    UIApplication.shared.open(url)
                }
            case "Rate App":
                if let scene = view?.window?.windowScene {
                    SKStoreReviewController.requestReview(in: scene)
                }
            default: break
            }
        }
    }
} 
