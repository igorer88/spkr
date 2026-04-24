import Foundation

struct AudioPreset: Codable, Identifiable, Hashable {
    let id: UUID
    var name: String
    var deviceUID: String
    var volume: Float
    
    init(name: String, deviceUID: String, volume: Float = 1.0) {
        self.id = UUID()
        self.name = name
        self.deviceUID = deviceUID
        self.volume = volume
    }
}