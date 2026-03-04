import SwiftUI
import SwiftData

struct LoginView: View {
    let company: Company
    @AppStorage("isLoggedIn") private var isLoggedIn = false
    @State private var email = ""; @State private var password = ""; @State private var error = ""

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: "0F172A"), Color(hex: "1E3A5F"), Color(hex: "0F172A")], startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
            Circle().fill(Theme.primary.opacity(0.08)).frame(width: 300).offset(x: 120, y: -200)
            Circle().fill(Theme.secondary.opacity(0.06)).frame(width: 250).offset(x: -100, y: 300)

            VStack(spacing: 0) {
                Spacer()
                // Logo
                Image("nexbild_logo").resizable().scaledToFit().frame(height: 70)
                Text("NEXBILD ATTENDANCE").font(.system(size: 10, weight: .bold)).foregroundColor(Theme.primary).tracking(4).padding(.top, 12)
                Text(company.name).font(.system(size: 15, weight: .medium)).foregroundColor(.white.opacity(0.5)).padding(.top, 4)

                // Glass form
                VStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(L.email).font(.system(size: 12, weight: .medium)).foregroundColor(.white.opacity(0.7))
                        TextField(L.enterEmail, text: $email).textInputAutocapitalization(.never).keyboardType(.emailAddress)
                            .padding(.horizontal, 16).padding(.vertical, 14)
                            .background(Color(hex: "1E293B"))
                            .clipShape(RoundedRectangle(cornerRadius: Theme.radiusMD, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: Theme.radiusMD, style: .continuous).stroke(Color(hex: "334155"), lineWidth: 1))
                            .foregroundColor(.white)
                            .tint(Theme.primary)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text(L.password).font(.system(size: 12, weight: .medium)).foregroundColor(.white.opacity(0.7))
                        SecureField(L.enterPassword, text: $password)
                            .padding(.horizontal, 16).padding(.vertical, 14)
                            .background(Color(hex: "1E293B"))
                            .clipShape(RoundedRectangle(cornerRadius: Theme.radiusMD, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: Theme.radiusMD, style: .continuous).stroke(Color(hex: "334155"), lineWidth: 1))
                            .foregroundColor(.white)
                            .tint(Theme.primary)
                    }
                    if !error.isEmpty {
                        Text(error).font(.system(size: 12, weight: .medium)).foregroundColor(Theme.danger)
                            .padding(10).frame(maxWidth: .infinity)
                            .background(Theme.danger.opacity(0.1)).clipShape(RoundedRectangle(cornerRadius: Theme.radiusSM))
                    }
                    Button {
                        if email.lowercased() == company.email.lowercased() && password == company.password {
                            error = ""; isLoggedIn = true
                        } else { error = L.invalidCredentials }
                    } label: {
                        Text(L.signIn).font(.system(size: 15, weight: .bold)).foregroundColor(.white)
                            .frame(maxWidth: .infinity).frame(height: 52)
                            .background(LinearGradient(colors: [Theme.primary, Theme.primaryDark], startPoint: .leading, endPoint: .trailing))
                            .clipShape(RoundedRectangle(cornerRadius: Theme.radiusLG, style: .continuous))
                            .shadow(color: Theme.primary.opacity(0.4), radius: 12, y: 6)
                    }
                }
                .padding(24).glassCard()
                .padding(.horizontal, 24).padding(.top, 32)

                Spacer(); Spacer()
            }
        }
    }
}
