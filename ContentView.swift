import SwiftUI
import SwiftData

struct ContentView: View {
    @Query private var companies: [Company]
    @AppStorage("isLoggedIn") private var isLoggedIn = false

    var body: some View {
        if let company = companies.first, company.setupDone {
            if company.projects.isEmpty {
                FirstProjectView(company: company)
            } else if isLoggedIn {
                MainTabView(company: company)
            } else {
                LoginView(company: company)
            }
        } else {
            CompanySetupView()
        }
    }
}
