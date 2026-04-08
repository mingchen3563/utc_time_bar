import Foundation

struct AppSettings: Codable {
    var primaryTimezoneId: UUID
    var timezones: [TimezoneItem]
    var use24HourFormat: Bool
    var showSeconds: Bool
    var showDate: Bool
    var showTimezoneAbbreviation: Bool
    var launchAtLogin: Bool
    
    static var `default`: AppSettings {
        let utc = TimezoneItem.utc
        let local = TimezoneItem.local
        
        return AppSettings(
            primaryTimezoneId: utc.id,
            timezones: [utc, local],
            use24HourFormat: true,
            showSeconds: false,
            showDate: false,
            showTimezoneAbbreviation: true,
            launchAtLogin: false
        )
    }
    
    var primaryTimezone: TimezoneItem {
        timezones.first { $0.id == primaryTimezoneId } ?? TimezoneItem.utc
    }
    
    var enabledTimezones: [TimezoneItem] {
        timezones.filter { $0.isEnabled }
    }
}
