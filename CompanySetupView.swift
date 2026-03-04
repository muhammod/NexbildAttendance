import SwiftUI
import SwiftData
import PhotosUI

struct CompanySetupView: View {
    @Environment(\.modelContext) private var modelContext
    @AppStorage("isLoggedIn") private var isLoggedIn = false
    @State private var name = ""
    @State private var address = ""
    @State private var phone = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var logoData: Data?

    private var passwordValid: Bool {
        password.count >= 6 &&
        password.range(of: "[A-Z]", options: .regularExpression) != nil &&
        password.range(of: "[0-9]", options: .regularExpression) != nil &&
        password.range(of: "[!@#$%&*]", options: .regularExpression) != nil
    }
    private var passwordsMatch: Bool { !confirmPassword.isEmpty && password == confirmPassword }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    // Nexbild logo
                    VStack(spacing: 8) {
                        Image("nexbild_logo").resizable().scaledToFit().frame(height: 70)
                        Text("NEXBILD ATTENDANCE").font(.system(size: 10, weight: .bold)).tracking(3).foregroundColor(Theme.primary)
                    }.padding(.top, 10)

                    Text("Company Registration").font(.system(size: 22, weight: .bold)).foregroundColor(Theme.textPrimary)
                    Text("Create your account to get started").font(.system(size: 12)).foregroundColor(Theme.textSecondary)

                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        if let d = logoData, let img = UIImage(data: d) {
                            Image(uiImage: img).resizable().scaledToFit().frame(width: 70, height: 70)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        } else {
                            VStack(spacing: 4) {
                                Image(systemName: "camera.fill").font(.system(size: 20)).foregroundColor(Theme.primary)
                                Text("Company Logo").font(.system(size: 10)).foregroundColor(Theme.textSecondary)
                            }.frame(width: 70, height: 70).background(Theme.primaryLight)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }

                    ThemedTextField(label: "Company Name *", text: $name)
                    ThemedTextField(label: "Address *", text: $address)
                    ThemedTextField(label: "Phone *", text: $phone, keyboardType: .phonePad)
                    ThemedTextField(label: "Email *", text: $email, keyboardType: .emailAddress)
                    SecureThemedTextField(label: "Password *", text: $password)

                    VStack(alignment: .leading, spacing: 3) {
                        ruleRow("6+ characters", password.count >= 6)
                        ruleRow("One uppercase (A-Z)", password.range(of: "[A-Z]", options: .regularExpression) != nil)
                        ruleRow("One number (0-9)", password.range(of: "[0-9]", options: .regularExpression) != nil)
                        ruleRow("One special (!@#$%&*)", password.range(of: "[!@#$%&*]", options: .regularExpression) != nil)
                    }

                    SecureThemedTextField(label: "Confirm Password *", text: $confirmPassword)
                    if !confirmPassword.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: passwordsMatch ? "checkmark.circle.fill" : "xmark.circle.fill")
                            Text(passwordsMatch ? "Passwords match" : "Passwords don't match")
                        }.font(.system(size: 11)).foregroundColor(passwordsMatch ? Theme.success : Theme.danger)
                    }

                    PrimaryButton("Create Account", isDisabled: !canSubmit) { createCompany() }
                        .padding(.top, 8)
                }.padding(24).padding(.bottom, 40)
            }
        }
        .onChange(of: selectedPhoto) { _, v in
            Task { if let d = try? await v?.loadTransferable(type: Data.self) { logoData = d } }
        }
    }

    private var canSubmit: Bool {
        !name.trimmed.isEmpty && !address.trimmed.isEmpty &&
        !phone.trimmed.isEmpty && !email.trimmed.isEmpty &&
        passwordValid && passwordsMatch
    }

    private func createCompany() {
        let c = Company(name: name.trimmed, address: address.trimmed, phone: phone.trimmed,
                        email: email.trimmed, password: password, logoData: logoData, setupDone: true)
        modelContext.insert(c)
        try? modelContext.save()
        isLoggedIn = true
    }

    private func ruleRow(_ text: String, _ met: Bool) -> some View {
        HStack(spacing: 4) {
            Image(systemName: met ? "checkmark.circle.fill" : "circle").font(.system(size: 10))
                .foregroundColor(met ? Theme.success : Theme.textMuted)
            Text(text).font(.system(size: 10)).foregroundColor(met ? Theme.success : Theme.textMuted)
        }
    }
}


// MARK: - First Project Creation (shown once after registration)
struct FirstProjectView: View {
    let company: Company
    @Environment(\.modelContext) private var modelContext
    @State private var name = ""
    @State private var address = ""
    @State private var pmName = ""
    @State private var pmPhone = ""
    @State private var pmEmail = ""

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    VStack(spacing: 8) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 20).fill(Theme.primary).frame(width: 60, height: 60)
                            VStack(spacing: 0) {
                                Text("N").font(.system(size: 26, weight: .black, design: .rounded)).foregroundColor(.white)
                                Text("BUILD").font(.system(size: 6, weight: .bold)).tracking(2).foregroundColor(.white.opacity(0.8))
                            }
                        }
                        Text("NEXBILD ATTENDANCE").font(.system(size: 10, weight: .bold)).tracking(3).foregroundColor(Theme.primary)
                    }.padding(.top, 10)

                    Image(systemName: "building.2.crop.circle.fill").font(.system(size: 44)).foregroundColor(Theme.primary)
                    Text("Create Your First Project").font(.system(size: 22, weight: .bold)).foregroundColor(Theme.textPrimary)
                    Text("Set up a project to start tracking attendance").font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                        .multilineTextAlignment(.center)

                    VStack(spacing: 14) {
                        ThemedTextField(label: "Project Name *", text: $name, placeholder: "e.g., 123 Main St Renovation")
                        ThemedTextField(label: "Project Address *", text: $address, placeholder: "Full site address")

                        Text("Project Manager (Optional)").font(.system(size: 13, weight: .bold)).foregroundColor(Theme.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading).padding(.top, 8)
                        ThemedTextField(label: "PM Name", text: $pmName, placeholder: "John Doe")
                        ThemedTextField(label: "PM Phone", text: $pmPhone, keyboardType: .phonePad)
                        ThemedTextField(label: "PM Email", text: $pmEmail, keyboardType: .emailAddress)
                    }

                    PrimaryButton("Create Project & Continue", isDisabled: name.trimmed.isEmpty || address.trimmed.isEmpty) {
                        let p = Project(name: name.trimmed, address: address.trimmed,
                                       managerName: pmName.trimmed, managerPhone: pmPhone.trimmed, managerEmail: pmEmail.trimmed)
                        company.projects.append(p)
                        modelContext.insert(p)
                        try? modelContext.save()
                    }.padding(.top, 8)
                }.padding(24).padding(.bottom, 40)
            }
        }
    }
}
