import Foundation
import AppKit
import HotKey

final class ShortcutManager: ObservableObject {
    static let shared = ShortcutManager()
    
    @Published var registeredShortcuts: [HotKey] = []
    
    private var shortcutIdentifiers: [String: HotKey] = [:]
    private var shortcutCallbacks: [String: () -> Void] = [:]
    
    private init() {}
    
    func registerShortcut(key: Key, modifiers: NSEvent.ModifierFlags, callback: @escaping () -> Void, identifier: String) {
        let hotKey = HotKey(key: key, modifiers: modifiers)
        
        hotKey.keyDownHandler = {
            callback()
        }
        
        registeredShortcuts.append(hotKey)
        shortcutIdentifiers[identifier] = hotKey
        shortcutCallbacks[identifier] = callback
    }
    
    func unregisterAll() {
        registeredShortcuts.removeAll()
        shortcutIdentifiers.removeAll()
        shortcutCallbacks.removeAll()
    }
    
    func unregisterShortcut(identifier: String) {
        shortcutCallbacks.removeValue(forKey: identifier)
        if let hotKey = shortcutIdentifiers.removeValue(forKey: identifier) {
            registeredShortcuts.removeAll { $0 === hotKey }
        }
    }
}