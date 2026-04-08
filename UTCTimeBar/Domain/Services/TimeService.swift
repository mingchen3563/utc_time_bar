import Foundation
import Combine

final class TimeService: ObservableObject {
    @Published private(set) var currentDate: Date = Date()
    
    private var timer: AnyCancellable?
    private var formattersCache: [String: DateFormatter] = [:]
    
    init() {
        startTimer()
    }
    
    private func startTimer() {
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] date in
                self?.currentDate = date
            }
    }
    
    func formattedTime(
        for timezone: TimeZone,
        use24Hour: Bool = true,
        showSeconds: Bool = false,
        showDate: Bool = false
    ) -> String {
        let formatter = getFormatter(
            for: timezone,
            use24Hour: use24Hour,
            showSeconds: showSeconds,
            showDate: showDate
        )
        return formatter.string(from: currentDate)
    }
    
    func formattedTime(for item: TimezoneItem, settings: AppSettings) -> String {
        return formattedTime(
            for: item.timezone,
            use24Hour: settings.use24HourFormat,
            showSeconds: settings.showSeconds,
            showDate: settings.showDate
        )
    }
    
    func statusBarText(for item: TimezoneItem, settings: AppSettings) -> String {
        let time = formattedTime(for: item, settings: settings)
        if settings.showTimezoneAbbreviation {
            return "\(item.abbreviation) \(time)"
        }
        return time
    }
    
    private func getFormatter(
        for timezone: TimeZone,
        use24Hour: Bool,
        showSeconds: Bool,
        showDate: Bool
    ) -> DateFormatter {
        let key = "\(timezone.identifier)-\(use24Hour)-\(showSeconds)-\(showDate)"
        
        if let cached = formattersCache[key] {
            return cached
        }
        
        let formatter = DateFormatter()
        formatter.timeZone = timezone
        
        var format = ""
        if showDate {
            format += "MM/dd "
        }
        if use24Hour {
            format += showSeconds ? "HH:mm:ss" : "HH:mm"
        } else {
            format += showSeconds ? "hh:mm:ss a" : "hh:mm a"
        }
        
        formatter.dateFormat = format
        formattersCache[key] = formatter
        
        return formatter
    }
    
    func clearCache() {
        formattersCache.removeAll()
    }
}
