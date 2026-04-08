import AppKit
import Combine
import SwiftUI

final class StatusBarController: NSObject {
    private var statusItem: NSStatusItem
    private var settingsWindow: NSWindow?
    private let timeService = TimeService()
    private let settingsStore = SettingsStore.shared
    private var cancellables = Set<AnyCancellable>()
    
    override init() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        super.init()
        
        setupStatusItem()
        setupMenu()
        bindUpdates()
    }
    
    private func setupStatusItem() {
        if let button = statusItem.button {
            button.font = NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .regular)
            updateButtonTitle()
        }
    }
    
    private func setupMenu() {
        let menu = NSMenu()
        statusItem.menu = menu
        updateMenu()
    }
    
    private func bindUpdates() {
        timeService.$currentDate
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.updateButtonTitle()
                self?.updateMenuTitles()
            }
            .store(in: &cancellables)

        settingsStore.$settings
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.timeService.clearCache()
                self?.updateButtonTitle()
                self?.updateMenu()
            }
            .store(in: &cancellables)
    }
    
    private func updateButtonTitle() {
        guard let button = statusItem.button else { return }
        
        let settings = settingsStore.settings
        let primary = settings.primaryTimezone
        button.title = timeService.statusBarText(for: primary, settings: settings)
    }
    
    private static let utcTimeItemTag = 1000
    private static let timezoneItemTagBase = 2000

    private func menuFormattedTime(for timezone: TimezoneItem) -> String {
        let settings = settingsStore.settings
        return timeService.formattedTime(
            for: timezone.timezone,
            use24Hour: settings.use24HourFormat,
            showSeconds: settings.showSeconds,
            showDate: true
        )
    }

    private func updateMenu() {
        guard let menu = statusItem.menu else { return }

        menu.removeAllItems()

        let settings = settingsStore.settings

        for (index, timezone) in settings.enabledTimezones.enumerated() {
            let time = menuFormattedTime(for: timezone)

            if timezone.identifier == "UTC" {
                let nameItem = NSMenuItem(title: "\(timezone.displayName) (\(timezone.abbreviation))", action: #selector(selectPrimaryTimezone(_:)), keyEquivalent: "")
                nameItem.target = self
                nameItem.representedObject = timezone
                if timezone.id == settings.primaryTimezoneId {
                    nameItem.state = .on
                }

                let timeItem = NSMenuItem(title: "    \(time)  (click: sec / ⌘click: ms)", action: #selector(copyTimestamp(_:)), keyEquivalent: "")
                timeItem.target = self
                timeItem.tag = Self.utcTimeItemTag

                menu.addItem(nameItem)
                menu.addItem(timeItem)
            } else {
                let item = NSMenuItem(title: "\(timezone.displayName) (\(timezone.abbreviation))  \(time)", action: #selector(selectPrimaryTimezone(_:)), keyEquivalent: "")
                item.target = self
                item.representedObject = timezone
                item.tag = Self.timezoneItemTagBase + index
                if timezone.id == settings.primaryTimezoneId {
                    item.state = .on
                }

                menu.addItem(item)
            }
        }
        
        menu.addItem(NSMenuItem.separator())
        
        let settingsItem = NSMenuItem(title: "Preferences...", action: #selector(openSettings), keyEquivalent: ",")
        settingsItem.target = self
        menu.addItem(settingsItem)
        
        menu.addItem(NSMenuItem.separator())
        
        let quitItem = NSMenuItem(title: "Quit", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
    }
    
    private func updateMenuTitles() {
        guard let menu = statusItem.menu else { return }
        let settings = settingsStore.settings

        // Update UTC time row
        if let utcTimeItem = menu.item(withTag: Self.utcTimeItemTag) {
            if let tz = settings.enabledTimezones.first(where: { $0.identifier == "UTC" }) {
                let time = menuFormattedTime(for: tz)
                utcTimeItem.title = "    \(time)  (click: sec / ⌘click: ms)"
            }
        }

        // Update other timezone rows
        for (index, timezone) in settings.enabledTimezones.enumerated() {
            if timezone.identifier == "UTC" { continue }
            if let item = menu.item(withTag: Self.timezoneItemTagBase + index) {
                let time = menuFormattedTime(for: timezone)
                item.title = "\(timezone.displayName) (\(timezone.abbreviation))  \(time)"
            }
        }
    }

    @objc private func copyTimestamp(_ sender: NSMenuItem) {
        let now = Date()
        let isMilliseconds = NSApp.currentEvent?.modifierFlags.contains(.command) ?? false
        let timestamp: String
        if isMilliseconds {
            timestamp = String(Int64(now.timeIntervalSince1970 * 1000))
        } else {
            timestamp = String(Int64(now.timeIntervalSince1970))
        }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(timestamp, forType: .string)
    }

    @objc private func selectPrimaryTimezone(_ sender: NSMenuItem) {
        guard let timezone = sender.representedObject as? TimezoneItem else { return }
        settingsStore.setPrimaryTimezone(timezone)
    }
    
    @objc private func openSettings() {
        if settingsWindow == nil {
            let settingsView = SettingsView()
                .environmentObject(settingsStore)
            
            settingsWindow = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 500, height: 400),
                styleMask: [.titled, .closable, .miniaturizable, .resizable],
                backing: .buffered,
                defer: false
            )
            settingsWindow?.title = "UTC Time Bar Preferences"
            settingsWindow?.contentView = NSHostingView(rootView: settingsView)
            settingsWindow?.center()
            settingsWindow?.setFrameAutosaveName("SettingsWindow")
            settingsWindow?.isReleasedWhenClosed = false
        }
        
        settingsWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    
    @objc private func quitApp() {
        NSApp.terminate(nil)
    }
}
