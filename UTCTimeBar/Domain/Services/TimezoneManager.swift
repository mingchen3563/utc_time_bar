import Foundation

final class TimezoneManager {
    static let shared = TimezoneManager()
    
    private init() {}
    
    var allTimezones: [String] {
        TimeZone.knownTimeZoneIdentifiers.sorted()
    }
    
    var groupedTimezones: [String: [String]] {
        var groups: [String: [String]] = [:]
        
        for identifier in allTimezones {
            let components = identifier.split(separator: "/")
            let region = components.first.map(String.init) ?? "Other"
            
            if groups[region] == nil {
                groups[region] = []
            }
            groups[region]?.append(identifier)
        }
        
        return groups
    }
    
    var regions: [String] {
        groupedTimezones.keys.sorted()
    }
    
    func timezones(in region: String) -> [String] {
        groupedTimezones[region] ?? []
    }
    
    func createTimezoneItem(from identifier: String) -> TimezoneItem {
        TimezoneItem(identifier: identifier)
    }
    
    func searchTimezones(query: String) -> [String] {
        guard !query.isEmpty else { return allTimezones }
        
        let lowercasedQuery = query.lowercased()
        return allTimezones.filter { identifier in
            identifier.lowercased().contains(lowercasedQuery) ||
            TimeZone(identifier: identifier)?.abbreviation()?.lowercased().contains(lowercasedQuery) == true
        }
    }
}
