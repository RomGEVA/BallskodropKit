import SwiftUI
import SpriteKit

// MARK: - SwiftUI View
struct ContentView: View {
    @StateObject private var viewModel = GameViewModel()
    @State private var scene: SKScene?

    var body: some View {
        Group {
            if let scene = scene {
                SpriteView(scene: scene)
                    .ignoresSafeArea()
            } else {
                Color.black.ignoresSafeArea() // Placeholder view
            }
        }
        .onAppear(perform: setupScene)
        .alert("Reset All Data?", isPresented: $viewModel.isResetAlertPresented) {
            Button("Reset Data", role: .destructive, action: viewModel.confirmReset)
            Button("Cancel", role: .cancel, action: viewModel.cancelReset)
        } message: {
            Text("This action cannot be undone.")
        }
    }
    
    private func setupScene() {
        if scene == nil {
            let onboardingCompleted = UserDefaults.standard.bool(forKey: "onboardingCompleted")
            let initialScene: BaseScene = onboardingCompleted
                ? MainMenuScene(size: UIScreen.main.bounds.size, viewModel: viewModel)
                : OnboardingScene(size: UIScreen.main.bounds.size, viewModel: viewModel)
            
            initialScene.scaleMode = .aspectFill
            self.scene = initialScene
        }
    }
}

#Preview {
    ContentView()
} 