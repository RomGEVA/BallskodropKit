import SpriteKit

// MARK: - GameScene
class GameScene: BaseScene, SKPhysicsContactDelegate {
    private var paddle: SKSpriteNode!
    private var ball: SKSpriteNode!
    private var bricks: [SKSpriteNode] = []
    private var bricksContainer: SKSpriteNode!
    private var scoreLabel: SKLabelNode!
    private var highScoreLabel: SKLabelNode!
    private var score = 0
    private var isGameStarted = false
    private var isGameOver = false
    var currentLevel: Int
    private var topSafeArea: CGFloat = 0
    private var highScore: Int {
        get { UserDefaults.standard.integer(forKey: "highScore") }
        set { UserDefaults.standard.set(newValue, forKey: "highScore") }
    }

    private var scoreAreaY: CGFloat {
        size.height - topSafeArea - 50
    }
    
    // --- Для открытия уровней ---
    private var unlockScores: [Int] {
        var arr = [0, 100, 250, 500, 1000, 2000, 4000, 8000, 16000, 32000]
        while arr.count < 30 { arr.append(arr.last! * 2) }
        return arr
    }
    private var openedLevels: [Bool] {
        get {
            if let arr = UserDefaults.standard.array(forKey: "openedLevels") as? [Bool], arr.count == unlockScores.count {
                return arr
            } else {
                var arr = Array(repeating: false, count: unlockScores.count)
                arr[0] = true
                UserDefaults.standard.set(arr, forKey: "openedLevels")
                return arr
            }
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "openedLevels")
        }
    }
    
    // MARK: - Initializer
    init(size: CGSize, level: Int, viewModel: GameViewModel) {
        self.currentLevel = level
        super.init(size: size, viewModel: viewModel)
    }
    
    required init(size: CGSize, viewModel: GameViewModel) {
        self.currentLevel = 1 // Fallback
        super.init(size: size, viewModel: viewModel)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Scene Lifecycle
    override func didMove(to view: SKView) {
        super.didMove(to: view)
        topSafeArea = view.safeAreaInsets.top
        
        physicsWorld.gravity = CGVector(dx: 0, dy: -2.0)
        physicsWorld.contactDelegate = self
        
        view.showsPhysics = false
        
        let frameAsPath = CGMutablePath()
        frameAsPath.addRect(frame)
        self.physicsBody = SKPhysicsBody(edgeLoopFrom: frameAsPath)
        self.physicsBody?.categoryBitMask = PhysicsCategory.edge
        self.physicsBody?.friction = 0.0
        self.physicsBody?.restitution = 1.0
        
        setupUI()
    }
    
    override func update(_ currentTime: TimeInterval) {
        // Update glow and shadow positions
        if let ballGlow = ball.childNode(withName: "ballGlow") {
            ballGlow.position = .zero
        }
        if let paddleShadow = childNode(withName: "paddleShadow") {
            paddleShadow.position = CGPoint(x: paddle.position.x, y: paddle.position.y - 5)
        }
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let location = touch.location(in: self)
            if atPoint(location).name == "Menu" {
                transition(to: MainMenuScene.self)
                return // Exit early
            }
        }

        if isGameOver {
            handleGameOverTouch(touches)
            return
        }
        
        if !isGameStarted {
            startBallMovement()
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isGameStarted, !isGameOver, let touch = touches.first else { return }
        movePaddle(to: touch.location(in: self))
    }
    
    // MARK: - Setup Methods
    private func setupUI() {
        setupBricks()
        setupPaddle()
        setupBall()
        setupScoreLabel()
        setupHighScoreLabel()
        setupMenuButton()
    }
    
    private func setupBricks() {
        let layout = LevelLayout.layouts[min(currentLevel - 1, LevelLayout.layouts.count - 1)]
        let screenWidth = size.width
        let cols = layout.first?.count ?? 8
        let rows = layout.count
        
        let sideMargin = screenWidth * 0.05
        let horizontalSpacing = screenWidth * 0.015
        let verticalSpacing = horizontalSpacing
        let totalHorizontalSpacing = horizontalSpacing * CGFloat(cols - 1)
        let availableWidthForBricks = screenWidth - (sideMargin * 2) - totalHorizontalSpacing
        let brickWidth = availableWidthForBricks / CGFloat(cols)
        let brickHeight = brickWidth / 2.5
        let totalGridHeight = (brickHeight * CGFloat(rows)) + (verticalSpacing * CGFloat(rows - 1))
        
        let containerSize = CGSize(width: screenWidth, height: totalGridHeight * 1.5)
        bricksContainer = SKSpriteNode(color: .clear, size: containerSize)
        
        let scoreLabelHeight = size.width * 0.06 // Approximation of score label height
        let padding: CGFloat = 20
        let topOfBricksContainer = scoreAreaY - (scoreLabelHeight / 2) - padding
        
        bricksContainer.position = CGPoint(x: frame.midX, y: topOfBricksContainer - containerSize.height / 2)
        bricksContainer.zPosition = -1
        addChild(bricksContainer)
        
        let totalBricksWidth = availableWidthForBricks + totalHorizontalSpacing
        let startX = -totalBricksWidth / 2 + brickWidth / 2
        let startY = containerSize.height/2 - brickHeight/2 - totalGridHeight * 0.2
        
        for (rowIndex, row) in layout.enumerated() {
            for (colIndex, brickType) in row.enumerated() {
                guard brickType == 1 else { continue }
                let brick = createBrick(row: rowIndex, size: CGSize(width: brickWidth, height: brickHeight))
                let x = startX + CGFloat(colIndex) * (brickWidth + horizontalSpacing)
                let y = startY - CGFloat(rowIndex) * (brickHeight + verticalSpacing)
                brick.position = CGPoint(x: x, y: y)
                bricksContainer.addChild(brick)
                bricks.append(brick)
            }
        }
    }
    
    private func setupPaddle() {
        let paddleWidth = size.width * 0.28
        let paddleHeight = paddleWidth / 6.0
        let cornerRadius = paddleHeight / 2
        let paddleSize = CGSize(width: paddleWidth, height: paddleHeight)
        
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = CGRect(origin: .zero, size: paddleSize)
        gradientLayer.colors = [UIColor.systemBlue.cgColor, UIColor.systemIndigo.cgColor]
        gradientLayer.cornerRadius = cornerRadius
        let paddleImage = UIImage.gradientImage(from: gradientLayer)
        
        paddle = SKSpriteNode(texture: SKTexture(image: paddleImage), size: paddleSize)
        paddle.position = CGPoint(x: size.width / 2, y: size.height * 0.15)
        paddle.zPosition = 5
        paddle.name = "paddle"
        
        paddle.physicsBody = SKPhysicsBody(rectangleOf: paddleSize)
        paddle.physicsBody?.isDynamic = false
        paddle.physicsBody?.categoryBitMask = PhysicsCategory.paddle
        paddle.physicsBody?.contactTestBitMask = PhysicsCategory.powerUp
        paddle.physicsBody?.restitution = 1.0
        paddle.physicsBody?.friction = 0.0
        addChild(paddle)
    }
    
    private func setupBall() {
        let ballRadius: CGFloat = 8
        ball = SKSpriteNode(color: .white, size: CGSize(width: ballRadius * 2, height: ballRadius * 2))
        ball.texture = createBallTexture(radius: ballRadius)
        ball.position = CGPoint(x: paddle.position.x, y: paddle.position.y + paddle.size.height + ballRadius * 1.5)
        ball.zPosition = 10
        ball.name = "ball"
        
        let ballBody = SKPhysicsBody(circleOfRadius: ballRadius)
        ballBody.affectedByGravity = false
        ballBody.isDynamic = true
        ballBody.categoryBitMask = PhysicsCategory.ball
        ballBody.contactTestBitMask = PhysicsCategory.block | PhysicsCategory.paddle | PhysicsCategory.edge | PhysicsCategory.shield
        ballBody.collisionBitMask = PhysicsCategory.paddle | PhysicsCategory.block | PhysicsCategory.edge | PhysicsCategory.shield
        ballBody.restitution = 1.0
        ballBody.friction = 0.0
        ballBody.linearDamping = 0.0
        ballBody.angularDamping = 0.0
        ballBody.allowsRotation = true
        ball.physicsBody = ballBody
        
        ball.addChild(createGlowNode(for: ball))
        addChild(ball)
    }

    private func setupScoreLabel() {
        scoreLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        scoreLabel.fontSize = size.width * 0.06
        scoreLabel.fontColor = .white
        scoreLabel.text = "Score: \(score)"
        scoreLabel.position = CGPoint(x: size.width / 2, y: scoreAreaY)
        scoreLabel.zPosition = 100
        addChild(scoreLabel)
    }

    private func setupHighScoreLabel() {
        highScoreLabel = SKLabelNode(fontNamed: "AvenirNext-Regular")
        highScoreLabel.fontSize = size.width * 0.045
        highScoreLabel.fontColor = .yellow
        highScoreLabel.text = "High Score: \(highScore)"
        highScoreLabel.position = CGPoint(x: size.width / 2, y: scoreAreaY - scoreLabel.frame.height - 8)
        highScoreLabel.zPosition = 100
        addChild(highScoreLabel)
    }

    private func setupMenuButton() {
        let menuButton = SKLabelNode(fontNamed: "AvenirNext-Regular")
        menuButton.text = "Menu"
        menuButton.fontSize = 20
        menuButton.fontColor = .white.withAlphaComponent(0.8)
        menuButton.position = CGPoint(x: 50, y: scoreAreaY)
        menuButton.name = "Menu"
        menuButton.zPosition = 100
        addChild(menuButton)
    }

    private func createBrick(row: Int, size: CGSize) -> SKSpriteNode {
        let rowColors: [[CGColor]] = [
            [UIColor(red: 0.1, green: 0.8, blue: 0.3, alpha: 1.0).cgColor, UIColor(red: 0.05, green: 0.6, blue: 0.2, alpha: 1.0).cgColor],
            [UIColor(red: 0.2, green: 0.5, blue: 1.0, alpha: 1.0).cgColor, UIColor(red: 0.1, green: 0.3, blue: 0.8, alpha: 1.0).cgColor],
            [UIColor(red: 0.8, green: 0.2, blue: 0.9, alpha: 1.0).cgColor, UIColor(red: 0.6, green: 0.1, blue: 0.7, alpha: 1.0).cgColor],
        ]
        let colors = rowColors[row % rowColors.count]
        
        let brickImage = UIImage.beautifulBrickImage(size: size, colors: colors)
        let brick = SKSpriteNode(texture: SKTexture(image: brickImage), size: size)
        brick.name = "brick"
        
        brick.physicsBody = SKPhysicsBody(rectangleOf: size)
        brick.physicsBody?.isDynamic = false
        brick.physicsBody?.friction = 0
        brick.physicsBody?.restitution = 1
        brick.physicsBody?.categoryBitMask = PhysicsCategory.block
        brick.physicsBody?.contactTestBitMask = PhysicsCategory.ball
        return brick
    }

    private func createBallTexture(radius: CGFloat) -> SKTexture {
        let size = CGSize(width: radius * 2, height: radius * 2)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { context in
            let rect = CGRect(origin: .zero, size: size)
            let gradient = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: [UIColor.white.cgColor, UIColor.lightGray.cgColor] as CFArray,
                locations: [0.0, 1.0]
            )!
            let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
            context.cgContext.drawRadialGradient(gradient, startCenter: center, startRadius: 0, endCenter: center, endRadius: radius, options: [])
        }
        return SKTexture(image: image)
    }
    
    private func createGlowNode(for ball: SKSpriteNode) -> SKEffectNode {
        let glowNode = SKEffectNode()
        glowNode.name = "ballGlow"
        let glowSprite = SKSpriteNode(texture: createBallTexture(radius: ball.size.width * 1.5))
        glowSprite.alpha = 0.5
        glowNode.addChild(glowSprite)
        glowNode.zPosition = -1
        let pulse = SKAction.sequence([.fadeAlpha(to: 0.2, duration: 1), .fadeAlpha(to: 0.5, duration: 1)])
        glowNode.run(.repeatForever(pulse))
        return glowNode
    }
    
    // MARK: - Game Logic & Touches
    private func startBallMovement() {
        isGameStarted = true
        let speed = size.height * 0.8
        let angle = CGFloat.pi / 4
        ball.physicsBody?.velocity = CGVector(dx: speed * sin(angle), dy: speed * cos(angle))
    }

    private func movePaddle(to location: CGPoint) {
        let newX = max(paddle.size.width/2, min(location.x, size.width - paddle.size.width/2))
        paddle.position.x = newX
    }

    private func handleGameOverTouch(_ touches: Set<UITouch>) {
        guard let touch = touches.first else { return }
        for node in nodes(at: touch.location(in: self)) {
            let nodeName = node.name ?? node.parent?.name
            if nodeName == "Restart" {
                restartGame()
            } else if nodeName == "Menu" {
                transition(to: MainMenuScene.self)
            } else if nodeName == "NextLevel" {
                goToNextLevel()
            }
        }
    }
    
    private func goToNextLevel() {
        if currentLevel < LevelLayout.layouts.count {
            guard let viewModel = self.viewModel else { return }
            let nextScene = GameScene(size: size, level: currentLevel + 1, viewModel: viewModel)
            view?.presentScene(nextScene, transition: .fade(withDuration: 0.5))
        } else {
            transition(to: MainMenuScene.self)
        }
    }

    private func restartGame() {
        guard let viewModel = self.viewModel else { return }
        let newScene = GameScene(size: self.size, level: self.currentLevel, viewModel: viewModel)
        self.view?.presentScene(newScene, transition: .fade(withDuration: 0.5))
    }
    
    // MARK: - Collision Handling
    func didBegin(_ contact: SKPhysicsContact) {
        let contactMask = contact.bodyA.categoryBitMask | contact.bodyB.categoryBitMask
        switch contactMask {
        case PhysicsCategory.ball | PhysicsCategory.block: handleBallBlockCollision(contact)
        case PhysicsCategory.ball | PhysicsCategory.paddle: handleBallPaddleCollision(contact)
        case PhysicsCategory.paddle | PhysicsCategory.powerUp: handlePaddlePowerUpCollision(contact)
        case PhysicsCategory.ball | PhysicsCategory.shield:
            let shieldNode = (contact.bodyA.categoryBitMask == PhysicsCategory.shield) ? contact.bodyA.node : contact.bodyB.node
            shieldNode?.removeFromParent()
        case PhysicsCategory.ball | PhysicsCategory.edge:
            if let ballNode = (contact.bodyA.categoryBitMask == PhysicsCategory.ball ? contact.bodyA.node : contact.bodyB.node) as? SKSpriteNode {
                 if ballNode.position.y < 20 { // Bottom edge
                    ballNode.removeFromParent()
                    // Check if other balls exist
                    if self.children.first(where: { $0.name == "ball" }) == nil {
                        gameOver()
                    }
                }
            }
        default: break
        }
    }
    
    private func handleBallPaddleCollision(_ contact: SKPhysicsContact) {
        guard let ballBody = (contact.bodyA.categoryBitMask == PhysicsCategory.ball ? contact.bodyA : contact.bodyB).node?.physicsBody else { return }
        let paddlePos = paddle.position
        let contactPoint = contact.contactPoint
        
        let relativeHitPoint = (contactPoint.x - paddlePos.x) / (paddle.size.width / 2)
        let angle = relativeHitPoint * (CGFloat.pi / 2.5) // Max angle ~72 degrees
        
        let speed = size.height * 0.9
        let velocityX = speed * sin(angle)
        let velocityY = speed * cos(angle)
        ballBody.velocity = CGVector(dx: velocityX, dy: velocityY)
    }
    
    private func handlePaddlePowerUpCollision(_ contact: SKPhysicsContact) {
        guard let powerUpNode = (contact.bodyA.categoryBitMask == PhysicsCategory.powerUp ? contact.bodyA.node : contact.bodyB.node) as? PowerUpNode else { return }
        
        // Add effects at the power-up's position before applying the effect
        addExplosionEffect(at: powerUpNode.position)
        addScorePopup(at: powerUpNode.position, points: 25)
        
        // Increase score
        updateScore(25)
        
        applyPowerUp(powerUpNode)
    }
    
    private func handleBallBlockCollision(_ contact: SKPhysicsContact) {
        guard let blockNode = (contact.bodyA.categoryBitMask == PhysicsCategory.block ? contact.bodyA.node : contact.bodyB.node) as? SKSpriteNode else { return }
        
        let positionInScene = convert(blockNode.position, from: blockNode.parent!)
        spawnPowerUp(at: positionInScene)
        
        updateScore(10)
        
        blockNode.removeFromParent()
        if let index = bricks.firstIndex(of: blockNode) {
            bricks.remove(at: index)
        }
        
        addScorePopup(at: positionInScene, points: 10)
        
        if bricks.isEmpty {
            let maxUnlockedLevel = UserDefaults.standard.integer(forKey: "maxUnlockedLevel")
            if currentLevel == maxUnlockedLevel && currentLevel < LevelLayout.layouts.count {
                UserDefaults.standard.set(maxUnlockedLevel + 1, forKey: "maxUnlockedLevel")
            }
            showWinScreen()
        }
    }
    
    // MARK: - Game Over & Win Screens
    private func showWinScreen() {
        isGameOver = true
        // --- Открытие следующего уровня, если набрано достаточно очков ---
        if currentLevel < unlockScores.count {
            let requiredScore = unlockScores[currentLevel]
            if score >= requiredScore {
                var arr = openedLevels
                if arr.count <= currentLevel { // safety
                    arr += Array(repeating: false, count: currentLevel - arr.count + 1)
                }
                arr[currentLevel] = true // открываем следующий уровень (индекс = номер - 1)
                openedLevels = arr
            }
        }
        showOverlayScreen(title: "Level \(currentLevel) Cleared!", isWin: true)
    }
    
    private func gameOver() {
        if isGameOver { return } // Prevent multiple calls
        isGameOver = true
        showOverlayScreen(title: "Game Over", isWin: false)
    }

    private func showOverlayScreen(title: String, isWin: Bool) {
        let overlay = SKSpriteNode(color: .black, size: frame.size)
        overlay.position = CGPoint(x: frame.midX, y: frame.midY)
        overlay.alpha = 0.8
        overlay.zPosition = 199
        overlay.name = "overlay" // Name for easy removal
        addChild(overlay)

        let overlayNode = SKNode()
        overlayNode.zPosition = 200
        overlayNode.name = "overlayNode" // Name for easy removal
        
        let titleLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        titleLabel.text = title
        titleLabel.fontSize = 40
        titleLabel.fontColor = isWin ? .systemGreen : .systemRed
        titleLabel.position = CGPoint(x: 0, y: 80)
        
        let buttonSize = CGSize(width: 200, height: 50)
        
        if isWin {
            let nextLevelButton = createStyledButton(text: "Next Level", size: buttonSize, name: "NextLevel")
            nextLevelButton.position = CGPoint(x: 0, y: 0)
            overlayNode.addChild(nextLevelButton)
        } else {
            let restartButton = createStyledButton(text: "Restart", size: buttonSize, name: "Restart")
            restartButton.position = CGPoint(x: 0, y: 0)
            overlayNode.addChild(restartButton)
        }
        
        let menuButton = createStyledButton(text: "Menu", size: buttonSize, name: "Menu")
        menuButton.position = CGPoint(x: 0, y: -70)
        
        overlayNode.addChild(titleLabel)
        overlayNode.addChild(menuButton)
        overlayNode.position = CGPoint(x: frame.midX, y: frame.midY)
        addChild(overlayNode)
    }
    
    private func addScorePopup(at position: CGPoint, points: Int) {
        let scorePopup = SKLabelNode(fontNamed: "AvenirNext-Bold")
        scorePopup.text = "+\(points)"
        scorePopup.fontSize = size.width * 0.05
        scorePopup.fontColor = .yellow
        scorePopup.position = position
        scorePopup.zPosition = 150

        let moveUp = SKAction.moveBy(x: 0, y: size.height * 0.06, duration: 0.8)
        moveUp.timingMode = .easeOut
        let fadeOut = SKAction.fadeOut(withDuration: 0.8)
        
        scorePopup.run(SKAction.group([moveUp, fadeOut]), completion: {
            scorePopup.removeFromParent()
        })
        
        addChild(scorePopup)
    }
    
    private func addExplosionEffect(at position: CGPoint) {
        let explosionEmitter = SKEmitterNode()
        explosionEmitter.particleTexture = SKTexture(image: UIImage(color: .white, size: CGSize(width: 5, height: 5))!)
        explosionEmitter.particleBirthRate = 200
        explosionEmitter.numParticlesToEmit = 50
        explosionEmitter.particleLifetime = 0.75
        explosionEmitter.emissionAngleRange = .pi * 2
        explosionEmitter.particleSpeed = 100
        explosionEmitter.particleSpeedRange = 50
        explosionEmitter.particleAlpha = 0.8
        explosionEmitter.particleAlphaSpeed = -1.5
        explosionEmitter.particleScale = 0.5
        explosionEmitter.particleScaleRange = 0.3
        explosionEmitter.particleColorBlendFactor = 1
        explosionEmitter.particleColor = .orange
        
        explosionEmitter.position = position
        addChild(explosionEmitter)
        
        explosionEmitter.run(.sequence([.wait(forDuration: 2.0), .removeFromParent()]))
    }

    private func updateScore(_ points: Int) {
        score += points
        scoreLabel.text = "Score: \(score)"
        if score > highScore {
            highScore = score
            highScoreLabel.text = "High Score: \(highScore)"
        }
    }
}

// MARK: - Power-Up Logic
extension GameScene {
    func spawnPowerUp(at position: CGPoint) {
        guard Int.random(in: 1...10) <= 3, let randomType = PowerUpType.allCases.randomElement() else { return }
        
        let powerUpSize = CGSize(width: size.width * 0.08, height: size.width * 0.08)
        let powerUp = PowerUpNode(type: randomType, size: powerUpSize)
        powerUp.position = position
        addChild(powerUp)
        
        // Remove the power-up after some time if it's not collected
        let lifetimeAction = SKAction.sequence([.wait(forDuration: 10.0), .removeFromParent()])
        powerUp.run(lifetimeAction)
    }
    
    func applyPowerUp(_ powerUp: PowerUpNode) {
        switch powerUp.type {
        case .paddleSize: increasePaddleSize()
        case .multiBall: addAnotherBall()
        case .shield: addShield()
        }
        powerUp.run(.sequence([.scale(to: 1.5, duration: 0.1), .fadeOut(withDuration: 0.1), .removeFromParent()]))
    }
    
    func increasePaddleSize() {
        paddle.removeAction(forKey: "paddleSize")
        let sequence = SKAction.sequence([.scaleX(to: 1.5, duration: 0.2), .wait(forDuration: 10.0), .scaleX(to: 1.0, duration: 0.2)])
        paddle.run(sequence, withKey: "paddleSize")
    }
    
    func addAnotherBall() {
        let newBall = SKSpriteNode(color: .white, size: ball.size)
        newBall.texture = createBallTexture(radius: ball.size.width / 2)
        newBall.position = CGPoint(x: paddle.position.x, y: paddle.position.y + 30)
        newBall.zPosition = 10
        newBall.name = "ball"
        
        newBall.physicsBody = SKPhysicsBody(circleOfRadius: newBall.size.width/2)
        newBall.physicsBody?.affectedByGravity = false
        newBall.physicsBody?.isDynamic = true
        newBall.physicsBody?.categoryBitMask = PhysicsCategory.ball
        newBall.physicsBody?.contactTestBitMask = PhysicsCategory.block | PhysicsCategory.paddle | PhysicsCategory.edge | PhysicsCategory.shield
        newBall.physicsBody?.collisionBitMask = PhysicsCategory.paddle | PhysicsCategory.block | PhysicsCategory.edge | PhysicsCategory.shield
        newBall.physicsBody?.restitution = 1.0
        newBall.physicsBody?.friction = 0.0
        newBall.physicsBody?.linearDamping = 0.0
        newBall.physicsBody?.angularDamping = 0.0
        newBall.physicsBody?.allowsRotation = true
        
        newBall.addChild(createGlowNode(for: newBall))
        addChild(newBall)

        let angle: CGFloat = .random(in: .pi/4 ... .pi*3/4)
        let speed = size.height * 0.8
        newBall.physicsBody?.velocity = CGVector(dx: speed * cos(angle), dy: speed * sin(angle))
    }
    
    func addShield() {
        childNode(withName: "shield")?.removeFromParent()
        
        let shieldSize = CGSize(width: size.width, height: 8)
        let shieldNode = SKShapeNode(rectOf: shieldSize, cornerRadius: 4)
        shieldNode.name = "shield"
        shieldNode.fillColor = UIColor.cyan.withAlphaComponent(0.6)
        shieldNode.strokeColor = .white.withAlphaComponent(0.8)
        shieldNode.lineWidth = 1.5
        shieldNode.glowWidth = 15.0 // This creates a nice soft glow
        
        shieldNode.position = CGPoint(x: size.width / 2, y: 4) // Positioned at the very bottom
        
        shieldNode.physicsBody = SKPhysicsBody(rectangleOf: shieldNode.frame.size)
        shieldNode.physicsBody?.isDynamic = false
        shieldNode.physicsBody?.categoryBitMask = PhysicsCategory.shield
        shieldNode.physicsBody?.contactTestBitMask = PhysicsCategory.ball
        
        // Add a pulsing animation to make it feel more alive
        let pulseOut = SKAction.fadeAlpha(to: 0.4, duration: 0.9)
        let pulseIn = SKAction.fadeAlpha(to: 0.8, duration: 0.9)
        pulseOut.timingMode = .easeInEaseOut
        pulseIn.timingMode = .easeInEaseOut
        shieldNode.run(.repeatForever(.sequence([pulseOut, pulseIn])))
        
        addChild(shieldNode)
    }
} 