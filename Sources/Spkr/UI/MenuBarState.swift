import Foundation
import Combine

final class MenuBarState: ObservableObject {
    static let shared = MenuBarState()
    
    @Published var isAddingPreset = false
    @Published var newPresetName = ""
    
    private init() {}
}