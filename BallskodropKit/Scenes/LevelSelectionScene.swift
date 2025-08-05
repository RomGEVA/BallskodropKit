import SpriteKit

// MARK: - LevelSelectionScene
class LevelSelectionScene: BaseScene {
    let totalLevels = 30
    var maxUnlockedLevel: Int = UserDefaults.standard.integer(forKey: "maxUnlockedLevel") > 0 ? UserDefaults.standard.integer(forKey: "maxUnlockedLevel") : 1
    
    // unlockScores теперь всегда длиной с totalLevels
    var unlockScores: [Int] {
        var arr = [0, 100, 250, 500, 1000, 2000, 4000, 8000, 16000, 32000]
        while arr.count < totalLevels { arr.append(arr.last! * 2) }
        return arr
    }
    var openedLevels: [Bool] {
        get {
            if let arr = UserDefaults.standard.array(forKey: "openedLevels") as? [Bool], arr.count == totalLevels {
                return arr
            } else {
                // Первый уровень всегда открыт
                var arr = Array(repeating: false, count: totalLevels)
                arr[0] = true
                UserDefaults.standard.set(arr, forKey: "openedLevels")
                return arr
            }
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "openedLevels")
        }
    }
    
    override func didMove(to view: SKView) {
        super.didMove(to: view)
        let titleLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        titleLabel.text = "Select Level"
        titleLabel.fontSize = 40
        titleLabel.position = CGPoint(x: frame.midX, y: frame.height * 0.85)
        addChild(titleLabel)

        setupLevelGrid()

        let backButton = createStyledButton(text: "Back", size: CGSize(width: 150, height: 50), name: "Back")
        backButton.position = CGPoint(x: frame.midX, y: frame.height * 0.1)
        addChild(backButton)
    }

    func setupLevelGrid() {
        // Grid layout configuration
        let cols = 5
        _ = (totalLevels + cols - 1) / cols
        let buttonSize = CGSize(width: 60, height: 60)
        let horizontalSpacing: CGFloat = 20
        let verticalSpacing: CGFloat = 20
        let gridWidth = CGFloat(cols) * buttonSize.width + CGFloat(cols - 1) * horizontalSpacing
        let startX = frame.midX - gridWidth / 2 + buttonSize.width / 2
        let startY = frame.height * 0.7

        for i in 1...totalLevels {
            let row = (i - 1) / cols
            let col = (i - 1) % cols
            
            let levelButton = SKNode()
            levelButton.name = "level_\(i)"
            levelButton.position = CGPoint(
                x: startX + CGFloat(col) * (buttonSize.width + horizontalSpacing),
                y: startY - CGFloat(row) * (buttonSize.height + verticalSpacing)
            )

            let isLocked = !openedLevels[i-1]
            
            let background = SKShapeNode(rectOf: buttonSize, cornerRadius: 10)
            background.fillColor = isLocked ? .gray : .systemBlue
            background.strokeColor = .white
            background.lineWidth = 1
            
            let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
            label.text = isLocked ? "🔒" : "\(i)"
            label.fontSize = 24
            label.verticalAlignmentMode = .center
            
            levelButton.addChild(background)
            levelButton.addChild(label)
            addChild(levelButton)
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        
        for node in nodes(at: location) {
            let nodeName = node.name ?? node.parent?.name ?? ""
            if nodeName == "Back" {
                transition(to: MainMenuScene.self)
            } else if nodeName.starts(with: "level_") {
                let levelNumber = Int(nodeName.dropFirst(6)) ?? 1
                if openedLevels[levelNumber-1] {
                    guard let viewModel = self.viewModel else { return }
                    let gameScene = GameScene(size: size, level: levelNumber, viewModel: viewModel)
                    gameScene.scaleMode = scaleMode
                    view?.presentScene(gameScene, transition: .fade(withDuration: 0.5))
                }
            }
        }
    }
} 
