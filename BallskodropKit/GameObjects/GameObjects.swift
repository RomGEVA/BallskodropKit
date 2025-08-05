import SpriteKit

// MARK: - Global Definitions
struct PhysicsCategory {
    static let none: UInt32 = 0
    static let ball: UInt32 = 0x1 << 0
    static let block: UInt32 = 0x1 << 1
    static let paddle: UInt32 = 0x1 << 2
    static let edge: UInt32 = 0x1 << 3
    static let powerUp: UInt32 = 0x1 << 4
    static let shield: UInt32 = 0x1 << 5
}

enum PowerUpType: CaseIterable {
    case paddleSize
    case multiBall
    case shield
}

class PowerUpNode: SKSpriteNode {
    let type: PowerUpType

    init(type: PowerUpType, size: CGSize) {
        self.type = type
        
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { context in
            let rect = CGRect(origin: .zero, size: size)
            let path = UIBezierPath(ovalIn: rect).cgPath

            let color: UIColor
            switch type {
            case .paddleSize: color = .systemBlue
            case .multiBall: color = .systemOrange
            case .shield: color = .systemTeal
            }
            color.setFill()
            context.cgContext.addPath(path)
            context.cgContext.fillPath()

            context.cgContext.addPath(path)
            UIColor.white.setStroke()
            context.cgContext.setLineWidth(2)
            context.cgContext.strokePath()
        }
        
        let texture = SKTexture(image: image)

        super.init(texture: texture, color: .clear, size: size)

        self.name = "powerUp"
        self.physicsBody = SKPhysicsBody(circleOfRadius: size.width / 2)
        self.physicsBody?.isDynamic = true
        self.physicsBody?.affectedByGravity = true
        self.physicsBody?.categoryBitMask = PhysicsCategory.powerUp
        self.physicsBody?.contactTestBitMask = PhysicsCategory.paddle
        self.physicsBody?.collisionBitMask = 0
        self.physicsBody?.linearDamping = 0.8
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
} 