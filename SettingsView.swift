import SwiftUI
import SwiftData
import PhotosUI

struct SettingsView: View {
    let company: Company; @Environment(\.modelContext) private var modelContext; @AppStorage("isLoggedIn") private var isLoggedIn = false
    @State private var showEditCompany = false; @State private var showAddProject = false; @State private var showLogoutConfirm = false; @State private var projectToDelete: Project?; @State private var projectToEdit: Project?
    private var trialExpiry: String {
        let expiry = Calendar.current.date(byAdding: .day, value: 14, to: company.projects.first?.createdAt ?? Date()) ?? Date()
        return expiry.formatted(date: .abbreviated, time: .omitted)
    }
    var body: some View {
        ZStack { Theme.background.ignoresSafeArea()
            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 3) { Text("NEXBILD ATTENDANCE").font(.system(size: 10, weight: .bold)).tracking(2).foregroundColor(Theme.primary); Text(L.settings).font(.system(size: 24, weight: .bold)).foregroundColor(.white) }.frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 20).padding(.vertical, 14).background(Color(hex: "0F172A"))
                ScrollView {
                    VStack(spacing: 10) {
                        Button { showEditCompany = true } label: {
                            HStack(spacing: 12) { if let d = company.logoData, let img = UIImage(data: d) { Image(uiImage: img).resizable().scaledToFit().frame(width: 50, height: 50).clipShape(RoundedRectangle(cornerRadius: 12)) } else { RoundedRectangle(cornerRadius: 12).fill(Theme.primaryLight).frame(width: 50, height: 50).overlay(Text("🏢").font(.system(size: 24))) }
                                VStack(alignment: .leading, spacing: 2) { Text(company.name).font(.system(size: 15, weight: .bold)).foregroundColor(Theme.textPrimary); Text(company.address).font(.system(size: 11)).foregroundColor(Theme.textSecondary) }; Spacer(); Image(systemName: "chevron.right").foregroundColor(Theme.textMuted) }.padding(14).background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL)).overlay(RoundedRectangle(cornerRadius: Theme.radiusXL).stroke(Theme.border, lineWidth: 1))
                        }
                        CardView { HStack { VStack(alignment: .leading, spacing: 2) { Text("Regular Hours Limit").font(.system(size: 13, weight: .semibold)).foregroundColor(Theme.textPrimary); Text("Beyond this = overtime").font(.system(size: 10)).foregroundColor(Theme.textMuted) }; Spacer()
                            HStack(spacing: 8) { Button { if company.regularHoursLimit > 4 { company.regularHoursLimit -= 0.5; try? modelContext.save() } } label: { Image(systemName: "minus.circle.fill").font(.system(size: 22)).foregroundColor(Theme.textSecondary) }; Text("\(String(format: "%.1f", company.regularHoursLimit))h").font(.system(size: 16, weight: .bold)).foregroundColor(Theme.primary).frame(width: 44); Button { if company.regularHoursLimit < 12 { company.regularHoursLimit += 0.5; try? modelContext.save() } } label: { Image(systemName: "plus.circle.fill").font(.system(size: 22)).foregroundColor(Theme.primary) } } } }
                        Text(L.projects).font(.system(size: 13, weight: .bold)).foregroundColor(Theme.textPrimary).frame(maxWidth: .infinity, alignment: .leading).padding(.top, 10)
                        ForEach(company.projects) { project in
                            Button { projectToEdit = project } label: {
                                HStack { VStack(alignment: .leading, spacing: 2) { Text(project.name).font(.system(size: 13, weight: .semibold)).foregroundColor(Theme.textPrimary); Text(project.address).font(.system(size: 11)).foregroundColor(Theme.textSecondary)
                                    HStack(spacing: 6) { Text("\(project.assignedEmployees.count) emp").font(.system(size: 10)).foregroundColor(Theme.primary)
                                        if !project.managerName.isEmpty { HStack(spacing: 2) { Image(systemName: "person.badge.shield.checkmark.fill").font(.system(size: 8)); Text("PM: \(project.managerName)") }.font(.system(size: 10)).foregroundColor(Theme.success) } } }; Spacer()
                                    Text(project.status.uppercased()).font(.system(size: 9, weight: .bold)).foregroundColor(project.status == "active" ? Theme.success : Theme.textSecondary).padding(.horizontal, 8).padding(.vertical, 4).background(project.status == "active" ? Theme.successLight : Theme.primaryLight).clipShape(RoundedRectangle(cornerRadius: 8))
                                    Image(systemName: "chevron.right").foregroundColor(Theme.textMuted).font(.system(size: 11))
                                }.padding(14).background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL)).overlay(RoundedRectangle(cornerRadius: Theme.radiusXL).stroke(Theme.border, lineWidth: 1))
                            }
                        }
                        Button { showAddProject = true } label: { HStack { Image(systemName: "plus.circle.fill").foregroundColor(Theme.primary); Text(L.addProject).font(.system(size: 13, weight: .semibold)).foregroundColor(Theme.textPrimary) }.frame(maxWidth: .infinity).padding(.vertical, 14).background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL)).overlay(RoundedRectangle(cornerRadius: Theme.radiusXL).stroke(Theme.border, lineWidth: 1)) }
                        Text(L.subscription).font(.system(size: 13, weight: .bold)).foregroundColor(Theme.textPrimary).frame(maxWidth: .infinity, alignment: .leading).padding(.top, 10)
                        VStack(spacing: 0) {
                            HStack(spacing: 10) {
                                ZStack { RoundedRectangle(cornerRadius: 10).fill(Theme.primary.opacity(0.1)).frame(width: 40, height: 40); Image(systemName: "crown.fill").font(.system(size: 16)).foregroundColor(Theme.primary) }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Free Trial").font(.system(size: 14, weight: .bold)).foregroundColor(Theme.textPrimary)
                                    Text("14-day trial active").font(.system(size: 11)).foregroundColor(Theme.success)
                                }
                                Spacer()
                                Text("ACTIVE").font(.system(size: 9, weight: .bold)).foregroundColor(Theme.success).padding(.horizontal, 8).padding(.vertical, 4).background(Theme.successLight).clipShape(RoundedRectangle(cornerRadius: 6))
                            }.padding(14)
                            Rectangle().fill(Theme.border).frame(height: 1).padding(.horizontal, 14)
                            HStack { Text("Plan").font(.system(size: 12)).foregroundColor(Theme.textSecondary); Spacer(); Text("Nexbild Pro").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textPrimary) }.padding(.horizontal, 14).padding(.vertical, 8)
                            HStack { Text("Trial Expires").font(.system(size: 12)).foregroundColor(Theme.textSecondary); Spacer(); Text(trialExpiry).font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.primary) }.padding(.horizontal, 14).padding(.vertical, 8)
                            HStack { Text("Workers Limit").font(.system(size: 12)).foregroundColor(Theme.textSecondary); Spacer(); Text("Unlimited (Trial)").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textPrimary) }.padding(.horizontal, 14).padding(.vertical, 8)
                            HStack { Text("Projects Limit").font(.system(size: 12)).foregroundColor(Theme.textSecondary); Spacer(); Text("Unlimited (Trial)").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textPrimary) }.padding(.horizontal, 14).padding(.vertical, 8)
                            Button { } label: {
                                Text("Upgrade to Pro").font(.system(size: 13, weight: .bold)).foregroundColor(.white)
                                    .frame(maxWidth: .infinity).padding(.vertical, 12)
                                    .background(Theme.primary).clipShape(RoundedRectangle(cornerRadius: 10))
                            }.padding(14)
                        }.background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL)).overlay(RoundedRectangle(cornerRadius: Theme.radiusXL).stroke(Theme.border, lineWidth: 1))

                        Text(L.language).font(.system(size: 13, weight: .bold)).foregroundColor(Theme.textPrimary).frame(maxWidth: .infinity, alignment: .leading).padding(.top, 10)
                        LanguageSelectorView()

                        Text("App").font(.system(size: 13, weight: .bold)).foregroundColor(Theme.textPrimary).frame(maxWidth: .infinity, alignment: .leading).padding(.top, 10)
                        CardView { HStack { Text("Version").font(.system(size: 13)).foregroundColor(Theme.textPrimary); Spacer(); Text("2.0.0 (MVP)").font(.system(size: 11)).foregroundColor(Theme.textMuted) } }
                        CardView { HStack { Text("Built by").font(.system(size: 13)).foregroundColor(Theme.textPrimary); Spacer(); Text("Nexbild LLC").font(.system(size: 11, weight: .semibold)).foregroundColor(Theme.primary) } }
                        Button { showLogoutConfirm = true } label: { HStack { Image(systemName: "rectangle.portrait.and.arrow.right").foregroundColor(Theme.danger); Text(L.signOut).font(.system(size: 14, weight: .semibold)).foregroundColor(Theme.danger) }.frame(maxWidth: .infinity).padding(.vertical, 14).background(Theme.dangerLight).clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL)) }.padding(.top, 10)
                    }.padding(16).padding(.bottom, 30)
                }
            }
        }
        .sheet(isPresented: $showEditCompany) { EditCompanyView(company: company) }
        .sheet(isPresented: $showAddProject) { AddProjectView(company: company) }
        .sheet(item: $projectToEdit) { p in EditProjectView(project: p) }
        .alert("Sign Out?", isPresented: $showLogoutConfirm) { Button("Sign Out", role: .destructive) { isLoggedIn = false }; Button("Cancel", role: .cancel) {} }
    }
}

struct EditCompanyView: View {
    let company: Company; @Environment(\.modelContext) private var modelContext; @Environment(\.dismiss) private var dismiss
    @State private var name = ""; @State private var address = ""; @State private var phone = ""; @State private var email = ""; @State private var selectedPhoto: PhotosPickerItem?
    var body: some View {
        NavigationStack {
            ScrollView { VStack(spacing: 14) { ThemedTextField(label: "Company Name", text: $name); ThemedTextField(label: "Address", text: $address); ThemedTextField(label: "Phone", text: $phone, keyboardType: .phonePad); ThemedTextField(label: "Email", text: $email, keyboardType: .emailAddress)
                PhotosPicker(selection: $selectedPhoto, matching: .images) { HStack { if let d = company.logoData, let img = UIImage(data: d) { Image(uiImage: img).resizable().scaledToFit().frame(height: 50).clipShape(RoundedRectangle(cornerRadius: 8)) }; Text("Change Logo").foregroundColor(Theme.primary) }.frame(maxWidth: .infinity).padding(.vertical, 16).background(Theme.background).clipShape(RoundedRectangle(cornerRadius: 12)) }
            }.padding(20) }.background(Theme.background).navigationTitle("Edit Company").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() } }; ToolbarItem(placement: .topBarTrailing) { Button("Save") { company.name = name; company.address = address; company.phone = phone; company.email = email; try? modelContext.save(); dismiss() }.fontWeight(.bold).foregroundColor(Theme.primary) } }
            .onAppear { name = company.name; address = company.address; phone = company.phone; email = company.email }
            .onChange(of: selectedPhoto) { _, v in Task { if let d = try? await v?.loadTransferable(type: Data.self) { company.logoData = d } } }
        }
    }
}

struct AddProjectView: View {
    let company: Company; @Environment(\.modelContext) private var modelContext; @Environment(\.dismiss) private var dismiss
    @State private var name = ""; @State private var address = ""; @State private var pmName = ""; @State private var pmPhone = ""; @State private var pmEmail = ""
    var body: some View {
        NavigationStack {
            ScrollView { VStack(spacing: 14) { ThemedTextField(label: "Project Name *", text: $name); ThemedTextField(label: "Project Address *", text: $address)
                Text("Project Manager").font(.system(size: 13, weight: .bold)).foregroundColor(Theme.textPrimary).frame(maxWidth: .infinity, alignment: .leading).padding(.top, 8)
                ThemedTextField(label: "PM Name", text: $pmName); ThemedTextField(label: "PM Phone", text: $pmPhone, keyboardType: .phonePad); ThemedTextField(label: "PM Email", text: $pmEmail, keyboardType: .emailAddress)
            }.padding(20) }.background(Theme.background).navigationTitle("Create Project").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() } }; ToolbarItem(placement: .topBarTrailing) { Button("Create") { let p = Project(name: name.trimmed, address: address.trimmed, managerName: pmName.trimmed, managerPhone: pmPhone.trimmed, managerEmail: pmEmail.trimmed); company.projects.append(p); modelContext.insert(p); try? modelContext.save(); dismiss() }.fontWeight(.bold).foregroundColor(Theme.primary).disabled(name.trimmed.isEmpty || address.trimmed.isEmpty) } }
        }
    }
}

struct EditProjectView: View {
    let project: Project; @Environment(\.modelContext) private var modelContext; @Environment(\.dismiss) private var dismiss
    @State private var name = ""; @State private var address = ""; @State private var pmName = ""; @State private var pmPhone = ""; @State private var pmEmail = ""; @State private var status = ""
    var body: some View {
        NavigationStack {
            ScrollView { VStack(spacing: 14) { ThemedTextField(label: "Project Name", text: $name); ThemedTextField(label: "Address", text: $address)
                VStack(alignment: .leading, spacing: 5) { Text("Status").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textSecondary)
                    HStack(spacing: 8) { ForEach(["active", "paused", "completed"], id: \.self) { s in Button { status = s } label: { Text(s.capitalized).font(.system(size: 11, weight: .semibold)).foregroundColor(status == s ? Theme.primary : Theme.textSecondary).padding(.horizontal, 14).padding(.vertical, 8).background(status == s ? Theme.primary.opacity(0.12) : .white).clipShape(Capsule()).overlay(Capsule().stroke(status == s ? Theme.primary : Theme.border, lineWidth: 1)) } } } }
                Text("Project Manager").font(.system(size: 13, weight: .bold)).foregroundColor(Theme.textPrimary).frame(maxWidth: .infinity, alignment: .leading).padding(.top, 8)
                ThemedTextField(label: "PM Name", text: $pmName); ThemedTextField(label: "PM Phone", text: $pmPhone, keyboardType: .phonePad); ThemedTextField(label: "PM Email", text: $pmEmail, keyboardType: .emailAddress)
            }.padding(20) }.background(Theme.background).navigationTitle("Edit Project").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() } }; ToolbarItem(placement: .topBarTrailing) { Button("Save") { project.name = name; project.address = address; project.status = status; project.managerName = pmName; project.managerPhone = pmPhone; project.managerEmail = pmEmail; try? modelContext.save(); dismiss() }.fontWeight(.bold).foregroundColor(Theme.primary) } }
            .onAppear { name = project.name; address = project.address; pmName = project.managerName; pmPhone = project.managerPhone; pmEmail = project.managerEmail; status = project.status }
        }
    }
}

// MARK: - Incident Report
struct IncidentReportView: View {
    let project: Project; @Environment(\.modelContext) private var modelContext; @Environment(\.dismiss) private var dismiss
    @State private var type = "Injury"; @State private var severity = "Minor"; @State private var desc = ""; @State private var witnesses = ""
    @State private var selectedPhotos: [PhotosPickerItem] = []; @State private var photoImages: [UIImage] = []
    let types = ["Injury","Near Miss","Equipment Damage","Environmental","Other"]; let severities = ["Minor","Moderate","Serious","Critical"]
    var body: some View {
        NavigationStack {
            ScrollView { VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 6) { Text("Type").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textSecondary)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 6)], spacing: 6) { ForEach(types, id: \.self) { t in Button { type = t } label: { Text(t).font(.system(size: 11, weight: .semibold)).foregroundColor(type == t ? Theme.primary : Theme.textSecondary).padding(.horizontal, 12).padding(.vertical, 6).frame(maxWidth: .infinity).background(type == t ? Theme.primary.opacity(0.12) : .white).clipShape(Capsule()).overlay(Capsule().stroke(type == t ? Theme.primary : Theme.border, lineWidth: 1)) } } } }
                VStack(alignment: .leading, spacing: 6) { Text("Severity").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textSecondary)
                    HStack(spacing: 6) { ForEach(severities, id: \.self) { s in Button { severity = s } label: { Text(s).font(.system(size: 11, weight: .semibold)).foregroundColor(severity == s ? Theme.primary : Theme.textSecondary).frame(maxWidth: .infinity).padding(.vertical, 8).background(severity == s ? Theme.primary.opacity(0.12) : .white).clipShape(RoundedRectangle(cornerRadius: 10)).overlay(RoundedRectangle(cornerRadius: 10).stroke(severity == s ? Theme.primary : Theme.border, lineWidth: 1)) } } } }
                ThemedTextField(label: "Description *", text: $desc, placeholder: "Describe the incident..."); ThemedTextField(label: "Witnesses", text: $witnesses)
                photoSection(images: $photoImages, selection: $selectedPhotos)
                PrimaryButton("Submit Report", isDisabled: desc.trimmed.isEmpty) {
                    let r = IncidentReport(type: type, severity: severity, desc: desc, witnesses: witnesses, project: project)
                    let pd = photoImages.map { $0.jpegData(compressionQuality: 0.6) }
                    if pd.count > 0 { r.photo1 = pd[0] }; if pd.count > 1 { r.photo2 = pd[1] }; if pd.count > 2 { r.photo3 = pd[2] }; if pd.count > 3 { r.photo4 = pd[3] }; if pd.count > 4 { r.photo5 = pd[4] }
                    project.incidentReports.append(r); modelContext.insert(r); try? modelContext.save(); dismiss()
                }
            }.padding(20) }.background(Theme.background).navigationTitle("Incident Report").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() } } }
            .onChange(of: selectedPhotos) { _, items in Task { for item in items { if let d = try? await item.loadTransferable(type: Data.self), let img = UIImage(data: d), photoImages.count < 5 { photoImages.append(img) } }; selectedPhotos = [] } }
        }
    }
}

// MARK: - RFI Form
struct RFIFormView: View {
    let project: Project; @Environment(\.modelContext) private var modelContext; @Environment(\.dismiss) private var dismiss
    @State private var subject = ""; @State private var category = "Design"; @State private var priority = "Normal"; @State private var desc = ""; @State private var requestedFrom = ""
    @State private var selectedPhotos: [PhotosPickerItem] = []; @State private var photoImages: [UIImage] = []
    let categories = ["Design","Structural","MEP","Safety","Schedule","Material","Other"]
    let priorities = ["Low","Normal","High","Urgent"]
    var body: some View {
        NavigationStack {
            ScrollView { VStack(spacing: 16) {
                ThemedTextField(label: "Subject *", text: $subject, placeholder: "Brief title for this RFI")
                VStack(alignment: .leading, spacing: 6) { Text("Category").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textSecondary)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 80), spacing: 6)], spacing: 6) { ForEach(categories, id: \.self) { c in Button { category = c } label: { Text(c).font(.system(size: 11, weight: .semibold)).foregroundColor(category == c ? Theme.purple : Theme.textSecondary).padding(.horizontal, 10).padding(.vertical, 6).frame(maxWidth: .infinity).background(category == c ? Theme.purple.opacity(0.12) : .white).clipShape(Capsule()).overlay(Capsule().stroke(category == c ? Theme.purple : Theme.border, lineWidth: 1)) } } } }
                VStack(alignment: .leading, spacing: 6) { Text("Priority").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textSecondary)
                    HStack(spacing: 6) { ForEach(priorities, id: \.self) { p in Button { priority = p } label: { Text(p).font(.system(size: 11, weight: .semibold)).foregroundColor(priority == p ? Theme.purple : Theme.textSecondary).frame(maxWidth: .infinity).padding(.vertical, 8).background(priority == p ? Theme.purple.opacity(0.12) : .white).clipShape(RoundedRectangle(cornerRadius: 10)).overlay(RoundedRectangle(cornerRadius: 10).stroke(priority == p ? Theme.purple : Theme.border, lineWidth: 1)) } } } }
                ThemedTextField(label: "Description *", text: $desc, placeholder: "Detailed information request...")
                ThemedTextField(label: "Requested From", text: $requestedFrom, placeholder: "Architect / Engineer / etc.")
                photoSection(images: $photoImages, selection: $selectedPhotos)
                PrimaryButton("Submit RFI", isDisabled: subject.trimmed.isEmpty || desc.trimmed.isEmpty) {
                    let r = RFIRequest(subject: subject, category: category, priority: priority, desc: desc, requestedFrom: requestedFrom, project: project)
                    let pd = photoImages.map { $0.jpegData(compressionQuality: 0.6) }
                    if pd.count > 0 { r.photo1 = pd[0] }; if pd.count > 1 { r.photo2 = pd[1] }; if pd.count > 2 { r.photo3 = pd[2] }; if pd.count > 3 { r.photo4 = pd[3] }; if pd.count > 4 { r.photo5 = pd[4] }
                    project.rfiRequests.append(r); modelContext.insert(r); try? modelContext.save(); dismiss()
                }
            }.padding(20) }.background(Theme.background).navigationTitle("Request for Information").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() } } }
            .onChange(of: selectedPhotos) { _, items in Task { for item in items { if let d = try? await item.loadTransferable(type: Data.self), let img = UIImage(data: d), photoImages.count < 5 { photoImages.append(img) } }; selectedPhotos = [] } }
        }
    }
}

// MARK: - Language Selector
struct LanguageSelectorView: View {
    @AppStorage("appLanguage") private var appLanguage = "en"
    @State private var refreshID = UUID()

    private var currentLanguage: AppLanguage {
        AppLanguage(rawValue: appLanguage) ?? .english
    }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(AppLanguage.allCases) { lang in
                Button {
                    appLanguage = lang.rawValue
                    refreshID = UUID()
                } label: {
                    HStack(spacing: 12) {
                        Text(lang.flag).font(.system(size: 22))
                        VStack(alignment: .leading, spacing: 1) {
                            Text(lang.displayName)
                                .font(.system(size: 14, weight: currentLanguage == lang ? .bold : .medium))
                                .foregroundColor(Theme.textPrimary)
                        }
                        Spacer()
                        if currentLanguage == lang {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 20)).foregroundColor(Theme.primary)
                        }
                    }
                    .padding(.horizontal, 14).padding(.vertical, 12)
                    .background(currentLanguage == lang ? Theme.primary.opacity(0.06) : .clear)
                }
                if lang != AppLanguage.allCases.last {
                    Rectangle().fill(Theme.border).frame(height: 1).padding(.horizontal, 14)
                }
            }
        }
        .id(refreshID)
        .background(Theme.surface)
        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Theme.radiusXL, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }
}
