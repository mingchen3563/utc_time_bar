import Foundation

struct TimezoneItem: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    let identifier: String
    var displayName: String
    var abbreviation: String
    var isEnabled: Bool
    
    private static let utcId = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!
    private static let localId = UUID(uuidString: "00000000-0000-0000-0000-000000000002")!
    
    init(
        id: UUID = UUID(),
        identifier: String,
        displayName: String? = nil,
        abbreviation: String? = nil,
        isEnabled: Bool = true
    ) {
        self.id = id
        self.identifier = identifier
        
        let timezone = TimeZone(identifier: identifier) ?? TimeZone.current
        self.displayName = displayName ?? timezone.localizedName(for: .standard, locale: .current) ?? identifier
        self.abbreviation = abbreviation ?? timezone.abbreviation() ?? "UTC"
        self.isEnabled = isEnabled
    }
    
    var timezone: TimeZone {
        TimeZone(identifier: identifier) ?? TimeZone(identifier: "UTC")!
    }
    
    static let utc = TimezoneItem(
        id: utcId,
        identifier: "UTC",
        displayName: "Coordinated Universal Time",
        abbreviation: "UTC"
    )
    
    static var local: TimezoneItem {
        TimezoneItem(
            id: localId,
            identifier: TimeZone.current.identifier,
            displayName: TimeZone.current.localizedName(for: .standard, locale: .current),
            abbreviation: TimeZone.current.abbreviation()
        )
    }
}
