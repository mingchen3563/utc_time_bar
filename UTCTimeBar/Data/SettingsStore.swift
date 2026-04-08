import Foundation
import Combine

final class SettingsStore: ObservableObject {
    static let shared = SettingsStore()
    
    private let userDefaults = UserDefaults.standard
    private let settingsKey = "com.utctimebar.settings"
    
    @Published var settings: AppSettings {
        didSet {
            saveSettings()
        }
    }
    
    private init() {
        self.settings = Self.loadSettings() ?? .default
    }
    
    private static func loadSettings() -> AppSettings? {
        guard let data = UserDefaults.standard.data(forKey: "com.utctimebar.settings") else {
            return nil
        }
        
        do {
            return try JSONDecoder().decode(AppSettings.self, from: data)
        } catch {
            print("Failed to decode settings: \(error)")
            return nil
        }
    }
    
    private func saveSettings() {
        do {
            let data = try JSONEncoder().encode(settings)
            userDefaults.set(data, forKey: settingsKey)
        } catch {
            print("Failed to encode settings: \(error)")
        }
    }
    
    // MARK: - Timezone Management
    
    func addTimezone(_ item: TimezoneItem) {
        guard !settings.timezones.contains(where: { $0.identifier == item.identifier }) else {
            return
        }
        settings.timezones.append(item)
    }
    
    func removeTimezone(_ item: TimezoneItem) {
        settings.timezones.removeAll { $0.id == item.id }
        
        if settings.primaryTimezoneId == item.id,
           let first = settings.timezones.first {
            settings.primaryTimezoneId = first.id
        }
    }
    
    func moveTimezone(from source: IndexSet, to destination: Int) {
        settings.timezones.move(fromOffsets: source, toOffset: destination)
    }
    
    func setPrimaryTimezone(_ item: TimezoneItem) {
        settings.primaryTimezoneId = item.id
    }
    
    func toggleTimezone(_ item: TimezoneItem) {
        guard let index = settings.timezones.firstIndex(where: { $0.id == item.id }) else {
            return
        }
        
        let willDisable = settings.timezones[index].isEnabled
        
        if willDisable && item.id == settings.primaryTimezoneId {
            if let firstEnabled = settings.timezones.first(where: { $0.isEnabled && $0.id != item.id }) {
                settings.primaryTimezoneId = firstEnabled.id
            } else {
                return
            }
        }
        
        settings.timezones[index].isEnabled.toggle()
    }
    
    // MARK: - Format Settings
    
    func setUse24HourFormat(_ value: Bool) {
        settings.use24HourFormat = value
    }
    
    func setShowSeconds(_ value: Bool) {
        settings.showSeconds = value
    }
    
    func setShowDate(_ value: Bool) {
        settings.showDate = value
    }
    
    func setShowTimezoneAbbreviation(_ value: Bool) {
        settings.showTimezoneAbbreviation = value
    }
    
    func setLaunchAtLogin(_ value: Bool) {
        settings.launchAtLogin = value
    }
    
    // MARK: - Reset
    
    func resetToDefaults() {
        settings = .default
    }
}
