import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var settingsStore: SettingsStore
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            GeneralSettingsView()
                .tabItem {
                    Label("General", systemImage: "gear")
                }
                .tag(0)
            
            TimezoneSettingsView()
                .tabItem {
                    Label("Timezones", systemImage: "globe")
                }
                .tag(1)
        }
        .padding()
        .frame(minWidth: 450, minHeight: 350)
    }
}

#Preview {
    SettingsView()
        .environmentObject(SettingsStore.shared)
}
