import SwiftUI
import ServiceManagement

struct GeneralSettingsView: View {
    @EnvironmentObject var settingsStore: SettingsStore
    
    var body: some View {
        Form {
            Section {
                Picker("Primary Timezone", selection: primaryTimezoneBinding) {
                    ForEach(settingsStore.settings.timezones) { timezone in
                        Text("\(timezone.displayName) (\(timezone.abbreviation))")
                            .tag(timezone.id)
                    }
                }
            } header: {
                Text("Display")
            }
            
            Section {
                Toggle("Use 24-hour format", isOn: use24HourBinding)
                Toggle("Show seconds", isOn: showSecondsBinding)
                Toggle("Show date", isOn: showDateBinding)
                Toggle("Show timezone abbreviation in menu bar", isOn: showAbbreviationBinding)
            } header: {
                Text("Time Format")
            }
            
            Section {
                Toggle("Launch at login", isOn: launchAtLoginBinding)
            } header: {
                Text("Startup")
            }
            
            Section {
                Button("Reset to Defaults") {
                    if settingsStore.settings.launchAtLogin {
                        updateLaunchAtLogin(false)
                    }
                    settingsStore.resetToDefaults()
                }
                .foregroundColor(.red)
            }
        }
        .formStyle(.grouped)
        .padding()
    }
    
    private var primaryTimezoneBinding: Binding<UUID> {
        Binding(
            get: { settingsStore.settings.primaryTimezoneId },
            set: { newValue in
                if let timezone = settingsStore.settings.timezones.first(where: { $0.id == newValue }) {
                    settingsStore.setPrimaryTimezone(timezone)
                }
            }
        )
    }
    
    private var use24HourBinding: Binding<Bool> {
        Binding(
            get: { settingsStore.settings.use24HourFormat },
            set: { settingsStore.setUse24HourFormat($0) }
        )
    }
    
    private var showSecondsBinding: Binding<Bool> {
        Binding(
            get: { settingsStore.settings.showSeconds },
            set: { settingsStore.setShowSeconds($0) }
        )
    }
    
    private var showDateBinding: Binding<Bool> {
        Binding(
            get: { settingsStore.settings.showDate },
            set: { settingsStore.setShowDate($0) }
        )
    }
    
    private var showAbbreviationBinding: Binding<Bool> {
        Binding(
            get: { settingsStore.settings.showTimezoneAbbreviation },
            set: { settingsStore.setShowTimezoneAbbreviation($0) }
        )
    }
    
    private var launchAtLoginBinding: Binding<Bool> {
        Binding(
            get: { settingsStore.settings.launchAtLogin },
            set: { newValue in
                settingsStore.setLaunchAtLogin(newValue)
                updateLaunchAtLogin(newValue)
            }
        )
    }
    
    private func updateLaunchAtLogin(_ enabled: Bool) {
        if #available(macOS 13.0, *) {
            do {
                if enabled {
                    try SMAppService.mainApp.register()
                } else {
                    try SMAppService.mainApp.unregister()
                }
            } catch {
                print("Failed to update launch at login: \(error)")
            }
        }
    }
}

#Preview {
    GeneralSettingsView()
        .environmentObject(SettingsStore.shared)
}
