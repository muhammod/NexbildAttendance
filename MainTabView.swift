import SwiftUI
import SwiftData

struct MainTabView: View {
    let company: Company
    @State private var selectedTab = 0
    @State private var activeProject: Project?
    @AppStorage("appLanguage") private var appLanguage = "en"

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView(company: company, activeProject: $activeProject)
                .tabItem { Label(L.dashboard, systemImage: "house.fill") }.tag(0)
            NavigationStack {
                EmployeeTabView(company: company, activeProject: $activeProject)
            }
                .tabItem { Label(L.employees, systemImage: "person.3.fill") }.tag(1)
            HistoryView(company: company, activeProject: $activeProject)
                .tabItem { Label(L.history, systemImage: "chart.bar.fill") }.tag(2)
            SettingsView(company: company)
                .tabItem { Label(L.settings, systemImage: "gearshape.fill") }.tag(3)
        }
        .id(appLanguage)
        .tint(Theme.primary)
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(Color(hex: "0F172A"))
            let item = UITabBarItemAppearance()
            item.normal.iconColor = UIColor(Theme.textMuted)
            item.normal.titleTextAttributes = [.foregroundColor: UIColor(Theme.textMuted)]
            item.selected.iconColor = UIColor(Theme.primary)
            item.selected.titleTextAttributes = [.foregroundColor: UIColor(Theme.primary)]
            appearance.stackedLayoutAppearance = item
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
            if activeProject == nil {
                activeProject = company.projects.first(where: { $0.status == "active" }) ?? company.projects.first
            }
        }
    }
}
