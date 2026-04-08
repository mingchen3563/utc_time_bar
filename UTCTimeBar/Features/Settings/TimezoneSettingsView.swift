import SwiftUI

struct TimezoneSettingsView: View {
    @EnvironmentObject var settingsStore: SettingsStore
    @State private var showAddSheet = false
    
    var body: some View {
        VStack(spacing: 0) {
            List {
                ForEach(settingsStore.settings.timezones) { timezone in
                    TimezoneRow(
                        timezone: timezone,
                        isPrimary: timezone.id == settingsStore.settings.primaryTimezoneId,
                        onToggle: { settingsStore.toggleTimezone(timezone) },
                        onSetPrimary: { settingsStore.setPrimaryTimezone(timezone) },
                        onDelete: { settingsStore.removeTimezone(timezone) }
                    )
                }
                .onMove { source, destination in
                    settingsStore.moveTimezone(from: source, to: destination)
                }
            }
            .listStyle(.inset(alternatesRowBackgrounds: true))
            
            Divider()
            
            HStack {
                Button(action: { showAddSheet = true }) {
                    Image(systemName: "plus")
                }
                .buttonStyle(.borderless)
                
                Spacer()
                
                Text("\(settingsStore.settings.timezones.count) timezone(s)")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }
            .padding(8)
        }
        .sheet(isPresented: $showAddSheet) {
            AddTimezoneSheet(isPresented: $showAddSheet)
        }
    }
}

struct TimezoneRow: View {
    let timezone: TimezoneItem
    let isPrimary: Bool
    let onToggle: () -> Void
    let onSetPrimary: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack {
            Toggle("", isOn: Binding(
                get: { timezone.isEnabled },
                set: { _ in onToggle() }
            ))
            .labelsHidden()
            .toggleStyle(.checkbox)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(timezone.displayName)
                    .fontWeight(isPrimary ? .semibold : .regular)
                
                Text(timezone.identifier)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(timezone.abbreviation)
                .font(.system(.body, design: .monospaced))
                .foregroundColor(.secondary)
            
            if isPrimary {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
                    .help("Primary timezone (shown in menu bar)")
            } else {
                Button(action: onSetPrimary) {
                    Image(systemName: "star")
                        .foregroundColor(.gray)
                }
                .buttonStyle(.borderless)
                .help("Set as primary")
            }
            
            Button(action: onDelete) {
                Image(systemName: "trash")
                    .foregroundColor(.red)
            }
            .buttonStyle(.borderless)
            .disabled(isPrimary && settingsStore.settings.timezones.count == 1)
        }
        .padding(.vertical, 4)
    }
    
    @EnvironmentObject private var settingsStore: SettingsStore
}

struct AddTimezoneSheet: View {
    @Binding var isPresented: Bool
    @EnvironmentObject var settingsStore: SettingsStore
    @State private var searchText = ""
    @State private var selectedIdentifier: String?
    
    private let timezoneManager = TimezoneManager.shared
    
    var filteredTimezones: [String] {
        timezoneManager.searchTimezones(query: searchText)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Add Timezone")
                    .font(.headline)
                Spacer()
                Button("Cancel") {
                    isPresented = false
                }
            }
            .padding()
            
            TextField("Search timezones...", text: $searchText)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)
            
            List(filteredTimezones, id: \.self, selection: $selectedIdentifier) { identifier in
                TimezoneListRow(identifier: identifier)
            }
            .listStyle(.inset)
            
            Divider()
            
            HStack {
                Spacer()
                Button("Add") {
                    addSelectedTimezone()
                }
                .disabled(selectedIdentifier == nil)
                .keyboardShortcut(.return)
            }
            .padding()
        }
        .frame(width: 400, height: 500)
    }
    
    private func addSelectedTimezone() {
        guard let identifier = selectedIdentifier else { return }
        let item = timezoneManager.createTimezoneItem(from: identifier)
        settingsStore.addTimezone(item)
        isPresented = false
    }
}

struct TimezoneListRow: View {
    let identifier: String
    
    var timezone: TimeZone? {
        TimeZone(identifier: identifier)
    }
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(timezone?.localizedName(for: .standard, locale: .current) ?? identifier)
                Text(identifier)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if let abbr = timezone?.abbreviation() {
                Text(abbr)
                    .font(.system(.body, design: .monospaced))
                    .foregroundColor(.secondary)
            }
        }
    }
}

#Preview {
    TimezoneSettingsView()
        .environmentObject(SettingsStore.shared)
}
