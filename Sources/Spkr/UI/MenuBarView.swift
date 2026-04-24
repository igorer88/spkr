import SwiftUI
import CoreAudio

struct MenuBarView: View {
    @ObservedObject var audioManager = AudioDeviceManager.shared
    @ObservedObject var presetManager = PresetManager.shared
    @ObservedObject var state = MenuBarState.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if state.isAddingPreset {
                newPresetField
            } else {
                devicesSection
                presetsSection
                optionsSection
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .frame(width: 280)
    }
    
    private var newPresetField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Nuevo Preset")
                .font(.caption)
                .foregroundColor(.secondary)
            
            HStack {
                TextField("Nombre", text: $state.newPresetName)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 150)
                
                Spacer()
                
                Button("✓") {
                    savePreset()
                }
                .disabled(state.newPresetName.isEmpty)
                
                Button("✕") {
                    cancelAddPreset()
                }
            }
        }
        .padding(4)
    }
    
    private var devicesSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Dispositivos de Salida")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal, 4)
            
            ForEach(audioManager.outputDevices) { device in
                Button(action: {
                    selectDevice(device)
                }) {
                    HStack {
                        Text(device.name)
                            .lineLimit(1)
                        Spacer()
                        if audioManager.defaultOutputDevice?.id == device.id {
                            Image(systemName: "checkmark")
                                .foregroundColor(.accentColor)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    private var presetsSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            Divider()
                .padding(.vertical, 4)
            
            Text("Presets")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal, 4)
            
            if presetManager.presets.isEmpty {
                Text("Sin presets")
                    .foregroundColor(.secondary)
                    .font(.caption)
                    .padding(.horizontal, 4)
            } else {
                ForEach(presetManager.presets) { preset in
                    Button(action: {
                        activatePreset(preset)
                    }) {
                        HStack {
                            Text(preset.name)
                            Spacer()
                            if presetManager.activePreset?.id == preset.id {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.accentColor)
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            
            Divider()
                .padding(.vertical, 4)
            
            if state.isAddingPreset {
                EmptyView()
            } else {
                Button("Guardar Preset...") {
                    startAddPreset()
                }
            }
        }
    }
    
    private var optionsSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            Divider()
                .padding(.vertical, 4)
            
            Button("Recargar Dispositivos") {
                audioManager.refreshDevices()
            }
            
            Button("Salir") {
                NSApplication.shared.terminate(nil)
            }
        }
    }
    
    private func selectDevice(_ device: AudioDevice) {
        do {
            try audioManager.setDefaultOutput(device)
        } catch {
            print("Error setting device: \(error)")
        }
    }
    
    private func activatePreset(_ preset: AudioPreset) {
        presetManager.setActivePreset(preset)
        if let device = audioManager.outputDevices.first(where: { $0.uid == preset.deviceUID }) {
            selectDevice(device)
        }
    }
    
    private func startAddPreset() {
        state.newPresetName = ""
        state.isAddingPreset = true
    }
    
    private func cancelAddPreset() {
        state.newPresetName = ""
        state.isAddingPreset = false
    }
    
    private func savePreset() {
        guard let device = audioManager.defaultOutputDevice else {
            cancelAddPreset()
            return
        }
        guard !state.newPresetName.isEmpty else {
            cancelAddPreset()
            return
        }
        
        presetManager.savePreset(name: state.newPresetName, deviceUID: device.uid)
        
        state.newPresetName = ""
        state.isAddingPreset = false
    }
}