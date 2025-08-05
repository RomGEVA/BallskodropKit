import SpriteKit

// MARK: - BaseScene
class BaseScene: SKScene {
    weak var viewModel: GameViewModel?

    required init(size: CGSize, viewModel: GameViewModel) {
        self.viewModel = viewModel
        super.init(size: size)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func didMove(to view: SKView) {
        super.didMove(to: view)
        setupBackground()
    }
    
    func setupBackground() {
        let gradientNode = SKSpriteNode(color: .clear, size: frame.size)
        gradientNode.position = CGPoint(x: frame.midX, y: frame.midY)
        gradientNode.zPosition = -10
        
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = CGRect(origin: .zero, size: frame.size)
        gradientLayer.colors = [
            UIColor(red: 0.1, green: 0.1, blue: 0.3, alpha: 1.0).cgColor,
            UIColor(red: 0.2, green: 0.1, blue: 0.4, alpha: 1.0).cgColor,
            UIColor(red: 0.1, green: 0.1, blue: 0.2, alpha: 1.0).cgColor
        ]
        gradientLayer.locations = [0.0, 0.5, 1.0]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1.0)
        
        gradientNode.texture = SKTexture(image: .gradientImage(from: gradientLayer))
        addChild(gradientNode)
        
        // setupStarfield() // Removed due to a critical bug in iOS 16.0-16.3
    }
    
    private func createStarTexture() -> SKTexture {
        let size = CGSize(width: 4, height: 4)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { ctx in
            let path = UIBezierPath(ovalIn: CGRect(origin: .zero, size: size))
            UIColor.white.setFill()
            path.fill()
        }
        return SKTexture(image: image)
    }

    /*
    private func setupStarfield() {
        let starsEmitter = SKEmitterNode()
        starsEmitter.particleTexture = createStarTexture()
        starsEmitter.particleBirthRate = 5
        starsEmitter.particleLifetime = frame.height / 10
        starsEmitter.particleLifetimeRange = 0
        starsEmitter.emissionAngle = .pi * 1.5 // Downwards
        starsEmitter.emissionAngleRange = .pi * 0.2
        starsEmitter.particleSpeed = 10
        starsEmitter.particleSpeedRange = 5
        starsEmitter.particleAlpha = 0.5
        starsEmitter.particleAlphaRange = 0.3
        starsEmitter.particleAlphaSpeed = -0.1
        starsEmitter.particleScale = 0.2
        starsEmitter.particleScaleRange = 0.3
        starsEmitter.particleColorBlendFactor = 1
        starsEmitter.particleColor = .white
        
        starsEmitter.position = CGPoint(x: frame.midX, y: frame.height)
        starsEmitter.particlePositionRange = CGVector(dx: frame.width, dy: 0)
        starsEmitter.zPosition = -9
        
        addChild(starsEmitter)
    }
    */
    
    func createStyledButton(text: String, size: CGSize, name: String) -> SKNode {
        let button = SKNode()
        button.name = name

        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = CGRect(origin: .zero, size: size)
        gradientLayer.cornerRadius = 15
        gradientLayer.colors = [
            UIColor(red: 0.2, green: 0.4, blue: 0.9, alpha: 1.0).cgColor,
            UIColor(red: 0.4, green: 0.6, blue: 1.0, alpha: 1.0).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0.0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1.0, y: 0.5)

        let backgroundImage = UIImage.gradientImage(from: gradientLayer)
        let background = SKSpriteNode(texture: SKTexture(image: backgroundImage))
        background.size = size
        
        let border = SKShapeNode(rectOf: size, cornerRadius: 15)
        border.fillColor = .clear
        border.strokeColor = .white.withAlphaComponent(0.8)
        border.lineWidth = 1.5
        
        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.text = text
        label.fontSize = 22
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        
        button.addChild(background)
        button.addChild(border)
        button.addChild(label)
        
        return button
    }
    
    func transition(to sceneType: BaseScene.Type) {
        guard let viewModel = self.viewModel else { return }
        let newScene = sceneType.init(size: size, viewModel: viewModel)
        newScene.scaleMode = scaleMode
        let transition = SKTransition.fade(withDuration: 0.5)
        view?.presentScene(newScene, transition: transition)
    }
} 