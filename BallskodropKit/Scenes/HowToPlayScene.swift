import SpriteKit

// MARK: - HowToPlayScene
class HowToPlayScene: BaseScene {
     override func didMove(to view: SKView) {
        super.didMove(to: view)
        
        setupContent()
        
        let backButton = createStyledButton(text: "Back", size: CGSize(width: 150, height: 50), name: "Back")
        backButton.position = CGPoint(x: frame.midX, y: frame.height * 0.1)
        addChild(backButton)
    }

    private func setupContent() {
        let title = SKLabelNode(fontNamed: "AvenirNext-Bold")
        title.text = "How to Play"
        title.fontSize = 40
        title.position = CGPoint(x: frame.midX, y: frame.height * 0.85)
        addChild(title)
        
        let content = [
            ("Slide your finger to move the paddle.", "👆"),
            ("Use the ball to break all the bricks.", "💥"),
            ("Catch falling power-ups for help!", "⚡️")
        ]
        
        for (index, item) in content.enumerated() {
            let yPos = frame.height * 0.7 - CGFloat(index) * 120
            
            let icon = SKLabelNode(text: item.1)
            icon.fontSize = 40
            icon.position = CGPoint(x: frame.width * 0.2, y: yPos)
            addChild(icon)
            
            let label = SKLabelNode(fontNamed: "AvenirNext-Regular")
            label.text = item.0
            label.fontSize = 20
            label.horizontalAlignmentMode = .left
            label.position = CGPoint(x: frame.width * 0.3, y: yPos)
            label.preferredMaxLayoutWidth = frame.width * 0.6
            label.numberOfLines = 0
            addChild(label)
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        
        for node in nodes(at: location) {
            if node.name == "Back" || node.parent?.name == "Back" {
                transition(to: MainMenuScene.self)
                return
            }
        }
    }
} 