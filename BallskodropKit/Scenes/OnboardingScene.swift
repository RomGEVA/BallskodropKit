import SpriteKit

// MARK: - OnboardingScene
class OnboardingScene: BaseScene {
    private var currentPage = 0
    private var contentNode = SKNode()

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        
        addChild(contentNode)
        showPage(at: 0)
    }
    
    private func showPage(at index: Int) {
        currentPage = index
        contentNode.removeAllChildren()

        let title: SKLabelNode
        let instruction: SKLabelNode
        let icon: SKNode

        switch index {
        case 0:
            title = SKLabelNode(fontNamed: "AvenirNext-Bold")
            title.text = "Welcome to BallskoDrop!"
            instruction = SKLabelNode(fontNamed: "AvenirNext-Regular")
            instruction.text = "Tap to continue"
            
            // Create a simple ball and paddle icon
            let paddle = SKShapeNode(rectOf: CGSize(width: 80, height: 15), cornerRadius: 7.5)
            paddle.fillColor = .systemBlue
            paddle.strokeColor = .clear
            let ball = SKShapeNode(circleOfRadius: 8)
            ball.fillColor = .white
            ball.strokeColor = .clear
            ball.position = CGPoint(x: 0, y: 20)
            icon = SKNode()
            icon.addChild(paddle)
            icon.addChild(ball)

        case 1:
            title = SKLabelNode(fontNamed: "AvenirNext-Bold")
            title.text = "Move the Paddle"
            instruction = SKLabelNode(fontNamed: "AvenirNext-Regular")
            instruction.text = "Slide your finger to control the paddle"
            
            let finger = SKLabelNode(text: "👆")
            finger.fontSize = 50
            let moveAction = SKAction.sequence([
                .move(by: CGVector(dx: -40, dy: 0), duration: 0.5),
                .move(by: CGVector(dx: 80, dy: 0), duration: 1.0),
                .move(by: CGVector(dx: -40, dy: 0), duration: 0.5)
            ])
            finger.run(.repeatForever(moveAction))
            icon = finger

        case 2:
            title = SKLabelNode(fontNamed: "AvenirNext-Bold")
            title.text = "Break all the Bricks"
            instruction = SKLabelNode(fontNamed: "AvenirNext-Regular")
            instruction.text = "Use the ball to clear the field and win"

            let brickContainer = SKNode()
            for i in 0..<3 {
                let brick = SKShapeNode(rectOf: CGSize(width: 50, height: 20), cornerRadius: 5)
                brick.fillColor = .systemGreen
                brick.strokeColor = .clear
                brick.position = CGPoint(x: (i - 1) * 60, y: 0)
                brickContainer.addChild(brick)
            }
            icon = brickContainer

        case 3:
            title = SKLabelNode(fontNamed: "AvenirNext-Bold")
            title.text = "Catch Power-Ups!"
            instruction = SKLabelNode(fontNamed: "AvenirNext-Regular")
            instruction.text = "They give you special abilities. Tap to play!"
            
            let powerUp = PowerUpNode(type: .multiBall, size: CGSize(width: 50, height: 50))
            powerUp.physicsBody = nil // prevent it from falling
            icon = powerUp

        default:
            completeOnboarding()
            return
        }

        title.fontSize = 30
        title.position = CGPoint(x: frame.midX, y: frame.height * 0.7)
        contentNode.addChild(title)

        icon.position = CGPoint(x: frame.midX, y: frame.midY)
        contentNode.addChild(icon)

        instruction.fontSize = 20
        instruction.position = CGPoint(x: frame.midX, y: frame.height * 0.3)
        contentNode.addChild(instruction)
    }
    
    private func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: "onboardingCompleted")
        transition(to: MainMenuScene.self)
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        showPage(at: currentPage + 1)
    }
} 