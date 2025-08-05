import SwiftUI

// MARK: - ViewModel
class GameViewModel: ObservableObject {
    @Published var isResetAlertPresented = false
    
    func requestReset() {
        isResetAlertPresented = true
    }
    
    func confirmReset() {
        print("Data reset confirmed!")
        UserDefaults.standard.set(1, forKey: "maxUnlockedLevel")
        UserDefaults.standard.removeObject(forKey: "onboardingCompleted")
        isResetAlertPresented = false
    }
    
    func cancelReset() {
        isResetAlertPresented = false
    }
} 