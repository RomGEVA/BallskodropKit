import SpriteKit

// MARK: - MainMenuScene
class MainMenuScene: BaseScene {
     override func didMove(to view: SKView) {
        super.didMove(to: view)
        
        let title = SKLabelNode(fontNamed: "AvenirNext-Bold")
        title.text = "BallskoDrop"
        title.fontSize = 50
        title.position = CGPoint(x: frame.midX, y: frame.height * 0.75)
        addChild(title)
        
        let playButton = createStyledButton(text: "Play", size: CGSize(width: 200, height: 60), name: "Play")
        playButton.position = CGPoint(x: frame.midX, y: frame.midY + 40)
        addChild(playButton)

        let settingsButton = createStyledButton(text: "Settings", size: CGSize(width: 200, height: 60), name: "Settings")
        settingsButton.position = CGPoint(x: frame.midX, y: frame.midY - 40)
        addChild(settingsButton)

        let howToPlayButton = createStyledButton(text: "How to Play", size: CGSize(width: 200, height: 60), name: "How to Play")
        howToPlayButton.position = CGPoint(x: frame.midX, y: frame.midY - 120)
        addChild(howToPlayButton)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        
        for node in nodes(at: location) {
            switch node.name ?? (node.parent?.name ?? "") {
            case "Play": transition(to: LevelSelectionScene.self)
            case "Settings": transition(to: SettingsScene.self)
            case "How to Play": transition(to: HowToPlayScene.self)
            default: break
            }
        }
    }
} 