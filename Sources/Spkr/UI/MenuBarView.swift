import SwiftUI

struct MenuBarView: View {
    @ObservedObject var audioManager = AudioDeviceManager.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            devicesSection
            optionsSection
        }
        .frame(width: 280)
    }
    
    private var devicesSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Dispositivos de Salida")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal, 4)
            
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 2) {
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
}