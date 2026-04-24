import Foundation

final class PresetManager: ObservableObject {
    static let shared = PresetManager()
    
    private let presetsKey = "com.spkr.presets"
    private let userDefaults = UserDefaults.standard
    
    @Published private(set) var presets: [AudioPreset] = []
    @Published private(set) var activePreset: AudioPreset?
    
    private init() {
        loadPresets()
    }
    
    func savePreset(name: String, deviceUID: String, volume: Float = 1.0) {
        let preset = AudioPreset(name: name, deviceUID: deviceUID, volume: volume)
        presets.append(preset)
        persistPresets()
    }
    
    func deletePreset(_ preset: AudioPreset) {
        presets.removeAll { $0.id == preset.id }
        if activePreset?.id == preset.id {
            activePreset = nil
        }
        persistPresets()
    }
    
    func setActivePreset(_ preset: AudioPreset) {
        activePreset = preset
    }
    
    func updatePreset(_ preset: AudioPreset, name: String? = nil, deviceUID: String? = nil, volume: Float? = nil) {
        guard let index = presets.firstIndex(where: { $0.id == preset.id }) else { return }
        
        var updated = preset
        if let name = name { updated.name = name }
        if let deviceUID = deviceUID { updated.deviceUID = deviceUID }
        if let volume = volume { updated.volume = volume }
        
        presets[index] = updated
        persistPresets()
    }
    
    private func loadPresets() {
        guard let data = userDefaults.data(forKey: presetsKey),
              let decoded = try? JSONDecoder().decode([AudioPreset].self, from: data) else {
            return
        }
        presets = decoded
    }
    
    private func persistPresets() {
        guard let data = try? JSONEncoder().encode(presets) else { return }
        userDefaults.set(data, forKey: presetsKey)
    }
    
    func preset(for deviceUID: String) -> AudioPreset? {
        presets.first { $0.deviceUID == deviceUID }
    }
}