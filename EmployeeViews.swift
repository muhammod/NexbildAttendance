import SwiftUI
import AVFoundation
import SwiftData
import PhotosUI

// MARK: - Central Employee Hub (Tab 2)
struct EmployeeTabView: View {
    let company: Company
    @Binding var activeProject: Project?
    @Environment(\.modelContext) private var modelContext
    @State private var showAddEmployee = false
    @State private var searchText = ""
    @State private var sortMode: SortMode = .name
    @State private var filterTrade = "All"

    enum SortMode: String, CaseIterable { case name = "Name", trade = "Trade", date = "Date Added" }

    private var allTrades: [String] {
        let trades = Set(company.activeEmployees.map { $0.trade })
        return ["All"] + trades.sorted()
    }

    private var filteredEmployees: [Employee] {
        var list = company.activeEmployees
        if !searchText.isEmpty {
            let q = searchText.lowercased()
            list = list.filter { $0.name.lowercased().contains(q) || $0.trade.lowercased().contains(q) || $0.badgeID.lowercased().contains(q) }
        }
        if filterTrade != "All" { list = list.filter { $0.trade == filterTrade } }
        switch sortMode {
        case .name: list.sort { $0.name < $1.name }
        case .trade: list.sort { $0.trade == $1.trade ? $0.name < $1.name : $0.trade < $1.trade }
        case .date: list.sort { $0.addedAt > $1.addedAt }
        }
        return list
    }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("NEXBILD ATTENDANCE").font(.system(size: 10, weight: .bold)).tracking(2).foregroundColor(Theme.primary)
                    HStack {
                        Text(L.employees).font(.system(size: 24, weight: .bold)).foregroundColor(.white)
                        Spacer()
                        Text("\(company.activeEmployees.count)").font(.system(size: 14, weight: .bold)).foregroundColor(Theme.primary)
                            .padding(.horizontal, 10).padding(.vertical, 4).background(Theme.primary.opacity(0.2)).clipShape(Capsule())
                        Button { showAddEmployee = true } label: {
                            HStack(spacing: 3) { Image(systemName: "plus"); Text("Add") }
                                .font(.system(size: 11, weight: .bold)).foregroundColor(.white)
                                .padding(.horizontal, 10).padding(.vertical, 6)
                                .background(Theme.primary).clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                    Text("\(L.centralHub) · \(company.name)").font(.system(size: 11)).foregroundColor(Theme.textMuted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20).padding(.vertical, 14).background(Color(hex: "0F172A"))

                ScrollView {
                    VStack(spacing: 10) {
                        // Search
                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass").foregroundColor(Theme.textMuted)
                            TextField("Search employees...", text: $searchText).font(.system(size: 14)).foregroundColor(Theme.textPrimary)
                        }.padding(12).background(Theme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusMD, style: .continuous))
                        .shadow(color: Theme.shadowColor, radius: 4, y: 2)

                        // Sort & Filter
                        HStack(spacing: 8) {
                            Menu {
                                ForEach(SortMode.allCases, id: \.self) { mode in
                                    Button { sortMode = mode } label: {
                                        HStack { Text(mode.rawValue); if sortMode == mode { Image(systemName: "checkmark") } }
                                    }
                                }
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: "arrow.up.arrow.down").font(.system(size: 10))
                                    Text(sortMode.rawValue).font(.system(size: 11, weight: .semibold))
                                }.foregroundColor(Theme.primary).padding(.horizontal, 10).padding(.vertical, 6)
                                .background(Theme.primary.opacity(0.08)).clipShape(Capsule())
                            }
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 6) {
                                    ForEach(allTrades, id: \.self) { t in
                                        Button { filterTrade = t } label: {
                                            Text(t).font(.system(size: 11, weight: filterTrade == t ? .bold : .medium))
                                                .foregroundColor(filterTrade == t ? .white : Theme.textSecondary)
                                                .padding(.horizontal, 10).padding(.vertical, 5)
                                                .background(filterTrade == t ? Theme.primary : Theme.surface)
                                                .clipShape(Capsule())
                                                .overlay(Capsule().stroke(filterTrade == t ? Theme.primary : Theme.border, lineWidth: 1))
                                        }
                                    }
                                }
                            }
                        }

                        if filteredEmployees.isEmpty {
                            EmptyStateView(icon: "\u{1F477}", title: searchText.isEmpty ? "No Employees" : "No Results", subtitle: searchText.isEmpty ? "Tap + Add to create your first employee" : "Try a different search term")
                        }
                        ForEach(filteredEmployees) { emp in
                            NavigationLink { EmployeeDetailView(employee: emp, company: company) } label: {
                                EmployeeRowView(employee: emp)
                            }
                        }
                    }.padding(16).padding(.bottom, 30)
                }
            }
        }
        .sheet(isPresented: $showAddEmployee) { AddEmployeeView(company: company) }
    }
}

// MARK: - Employee Row
struct EmployeeRowView: View {
    let employee: Employee
    var body: some View {
        HStack(spacing: 12) {
            if let pd = employee.profilePhoto, let img = UIImage(data: pd) {
                Image(uiImage: img).resizable().scaledToFill().frame(width: 44, height: 44).clipShape(Circle())
            } else { EmployeeAvatar(name: employee.name, status: .pending, size: 44) }
            VStack(alignment: .leading, spacing: 2) {
                Text(employee.name).font(.system(size: 14, weight: .semibold)).foregroundColor(Theme.textPrimary)
                Text("\(employee.trade) \u{00B7} \(employee.badgeID.isEmpty ? "No ID" : employee.badgeID)")
                    .font(.system(size: 11)).foregroundColor(Theme.textSecondary)
                let projects = employee.assignedProjects
                if projects.isEmpty {
                    Text("Not assigned to any project").font(.system(size: 10)).foregroundColor(Theme.warning)
                } else {
                    Text(projects.map(\.name).joined(separator: ", ")).font(.system(size: 10)).foregroundColor(Theme.primary).lineLimit(1)
                }
                if employee.idPhotoCount > 0 {
                    HStack(spacing: 3) {
                        Image(systemName: "creditcard.fill").font(.system(size: 9))
                        Text("\(employee.idPhotoCount) ID\(employee.idPhotoCount > 1 ? "s" : "") on file")
                    }.font(.system(size: 10)).foregroundColor(Theme.success)
                }
            }
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 11)).foregroundColor(Theme.textMuted)
        }.padding(12).background(Theme.surface)
        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL, style: .continuous))
        .shadow(color: Theme.shadowColor, radius: 4, y: 2)
    }
}

// MARK: - Add Employee (Central Hub)
struct AddEmployeeView: View {
    let company: Company
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""; @State private var trade = ""; @State private var badgeID = ""; @State private var phone = ""
    @State private var profileImage: UIImage?; @State private var showProfilePicker = false
    @State private var idEntries: [IDEntry] = []; @State private var showIDCapture = false
    let trades = ["Carpenter","Electrician","Plumber","Iron Worker","Laborer","Mason","Painter","Welder","HVAC Tech","Foreman","Operator","Roofer","Other"]

    struct IDEntry: Identifiable { let id = UUID(); var label: String; var image: UIImage }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    profilePhotoButton; ThemedTextField(label: "Full Name *", text: $name, placeholder: "e.g., John Smith")
                    tradeSelector; ThemedTextField(label: "Badge / Employee ID", text: $badgeID, placeholder: "EMP-001")
                    ThemedTextField(label: "Phone", text: $phone, placeholder: "(555) 123-4567", keyboardType: .phonePad)
                    idSection; saveButton
                }.padding(20)
            }.background(Theme.background)
            .navigationTitle("Add Employee").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() } } }
            .sheet(isPresented: $showProfilePicker) { SimplePhotoCaptureView { img in profileImage = img } }
            .sheet(isPresented: $showIDCapture) { IDPhotoCaptureView(title: "Capture ID") { img, lbl in if idEntries.count < 6 { idEntries.append(IDEntry(label: lbl, image: img)) } } }
        }
    }

    private var profilePhotoButton: some View {
        Button { showProfilePicker = true } label: {
            if let img = profileImage {
                Image(uiImage: img).resizable().scaledToFill().frame(width: 80, height: 80).clipShape(Circle()).overlay(Circle().stroke(Theme.primary, lineWidth: 2))
            } else {
                ZStack { Circle().fill(Theme.primaryLight).frame(width: 80, height: 80)
                    VStack(spacing: 2) { Image(systemName: "camera.fill").font(.system(size: 20)).foregroundColor(Theme.primary); Text("Photo").font(.system(size: 9)).foregroundColor(Theme.textSecondary) } }
            }
        }
    }

    private var tradeSelector: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("Trade *").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textSecondary)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 90), spacing: 6)], spacing: 6) {
                ForEach(trades, id: \.self) { t in
                    Button { trade = t } label: {
                        Text(t).font(.system(size: 11, weight: .medium)).foregroundColor(trade == t ? Theme.primary : Theme.textSecondary)
                            .padding(.horizontal, 10).padding(.vertical, 6).frame(maxWidth: .infinity)
                            .background(trade == t ? Theme.primary.opacity(0.12) : .white).clipShape(Capsule())
                            .overlay(Capsule().stroke(trade == t ? Theme.primary : Theme.border, lineWidth: 1))
                    }
                }
            }
        }
    }

    private var idSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack { Text("OSHA Cards & IDs").font(.system(size: 13, weight: .bold)).foregroundColor(Theme.textPrimary); Spacer()
                Text("\(idEntries.count)/6").font(.system(size: 11)).foregroundColor(Theme.textMuted) }
            ForEach(Array(idEntries.enumerated()), id: \.element.id) { idx, entry in
                HStack(spacing: 10) {
                    Image(uiImage: entry.image).resizable().scaledToFill().frame(width: 60, height: 40).clipShape(RoundedRectangle(cornerRadius: 6))
                    Text(entry.label).font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textPrimary); Spacer()
                    Button { idEntries.remove(at: idx) } label: { Image(systemName: "trash.circle.fill").font(.system(size: 20)).foregroundColor(Theme.danger.opacity(0.6)) }
                }.padding(8).background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: 8))
            }
            if idEntries.count < 6 {
                Button { showIDCapture = true } label: {
                    HStack(spacing: 6) { Image(systemName: "plus.circle.fill").foregroundColor(Theme.primary)
                        Text("Add ID / OSHA Card").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textPrimary); Spacer() }
                    .padding(12).background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL))
                    .overlay(RoundedRectangle(cornerRadius: Theme.radiusXL).strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [8])).foregroundColor(Theme.border))
                }
            }
        }.padding(14).background(Theme.background).clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL))
    }

    private var saveButton: some View {
        PrimaryButton("Add Employee", isDisabled: name.trimmed.isEmpty || trade.isEmpty) {
            let emp = Employee(name: name.trimmed, trade: trade, badgeID: badgeID.trimmed, phone: phone.trimmed)
            emp.profilePhoto = profileImage?.jpegData(compressionQuality: 0.7)
            for (i, e) in idEntries.enumerated() { emp.setIdPhoto(at: i, data: e.image.jpegData(compressionQuality: 0.7), label: e.label) }
            emp.company = company
            company.employees.append(emp)
            modelContext.insert(emp)
            try? modelContext.save()
            dismiss()
        }
    }
}

// MARK: - Project Employee List (Assign/Remove)
struct ProjectEmployeeListView: View {
    let project: Project; let company: Company
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showAddFromHub = false
    @State private var showRemoveConfirm = false
    @State private var employeeToRemove: Employee?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack(spacing: 10) {
                    Image(systemName: "folder.fill").foregroundColor(Theme.primary)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(project.name).font(.system(size: 14, weight: .bold)).foregroundColor(Theme.textPrimary)
                        Text("\(project.assignedEmployees.count) employees assigned").font(.system(size: 11)).foregroundColor(Theme.textSecondary)
                    }; Spacer()
                    Button { showAddFromHub = true } label: {
                        HStack(spacing: 3) { Image(systemName: "plus.circle.fill"); Text("Add") }
                            .font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.primary)
                    }
                }.padding(16).background(Theme.primaryLight)

                ScrollView {
                    VStack(spacing: 8) {
                        if project.assignedEmployees.isEmpty {
                            EmptyStateView(icon: "\u{1F477}", title: "No Workers Assigned", subtitle: "Tap + Add to assign from the central hub")
                        }
                        ForEach(project.assignedEmployees) { emp in
                            HStack(spacing: 12) {
                                if let pd = emp.profilePhoto, let img = UIImage(data: pd) {
                                    Image(uiImage: img).resizable().scaledToFill().frame(width: 36, height: 36).clipShape(Circle())
                                } else { EmployeeAvatar(name: emp.name, status: .present, size: 36) }
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(emp.name).font(.system(size: 13, weight: .semibold)).foregroundColor(Theme.textPrimary)
                                    Text(emp.trade).font(.system(size: 11)).foregroundColor(Theme.textSecondary)
                                }; Spacer()
                                Button { employeeToRemove = emp; showRemoveConfirm = true } label: {
                                    Image(systemName: "minus.circle.fill").font(.system(size: 20)).foregroundColor(Theme.danger.opacity(0.6))
                                }
                            }.padding(12).background(Theme.surface)
                            .clipShape(RoundedRectangle(cornerRadius: Theme.radiusMD, style: .continuous))
                            .shadow(color: Theme.shadowColor, radius: 4, y: 2)
                        }
                    }.padding(16).padding(.bottom, 30)
                }
            }.background(Theme.background)
            .navigationTitle("Project Team").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Done") { dismiss() } } }
            .sheet(isPresented: $showAddFromHub) { AssignEmployeesSheet(company: company, project: project) }
            .alert("Remove from Project?", isPresented: $showRemoveConfirm) {
                Button("Remove", role: .destructive) {
                    if let emp = employeeToRemove, let a = project.assignments.first(where: { $0.employee?.persistentModelID == emp.persistentModelID }) {
                        modelContext.delete(a); try? modelContext.save()
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: { Text("This only removes them from this project. They stay in the central hub.") }
        }
    }
}

// MARK: - Assign Employees from Hub to Project
struct AssignEmployeesSheet: View {
    let company: Company; let project: Project
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var selectedIds: Set<PersistentIdentifier> = []

    private var unassigned: [Employee] {
        company.activeEmployees.filter { !$0.isAssigned(to: project) }.filter {
            searchText.isEmpty || $0.name.lowercased().contains(searchText.lowercased()) || $0.trade.lowercased().contains(searchText.lowercased())
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").foregroundColor(Theme.textMuted)
                    TextField("Search...", text: $searchText).font(.system(size: 14))
                }.padding(12).background(Theme.background).clipShape(RoundedRectangle(cornerRadius: Theme.radiusMD)).padding(.horizontal, 16).padding(.top, 8)

                HStack {
                    Text("\(unassigned.count) available").font(.system(size: 12)).foregroundColor(Theme.textSecondary); Spacer()
                    if !selectedIds.isEmpty { Text("\(selectedIds.count) selected").font(.system(size: 12, weight: .bold)).foregroundColor(Theme.primary) }
                }.padding(.horizontal, 16).padding(.top, 8)

                List {
                    if unassigned.isEmpty {
                        Text("All employees are already assigned").font(.system(size: 13)).foregroundColor(Theme.textMuted).listRowBackground(Color.clear)
                    }
                    ForEach(unassigned) { emp in
                        Button {
                            if selectedIds.contains(emp.persistentModelID) { selectedIds.remove(emp.persistentModelID) }
                            else { selectedIds.insert(emp.persistentModelID) }
                        } label: {
                            HStack(spacing: 12) {
                                if let pd = emp.profilePhoto, let img = UIImage(data: pd) {
                                    Image(uiImage: img).resizable().scaledToFill().frame(width: 36, height: 36).clipShape(Circle())
                                } else { EmployeeAvatar(name: emp.name, size: 36) }
                                VStack(alignment: .leading) {
                                    Text(emp.name).font(.system(size: 14, weight: .semibold)).foregroundColor(Theme.textPrimary)
                                    Text(emp.trade).font(.system(size: 11)).foregroundColor(Theme.textSecondary)
                                }; Spacer()
                                Image(systemName: selectedIds.contains(emp.persistentModelID) ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(selectedIds.contains(emp.persistentModelID) ? Theme.primary : Theme.border).font(.system(size: 22))
                            }
                        }
                    }
                }

                if !unassigned.isEmpty {
                    PrimaryButton("Assign \(selectedIds.count) Employee\(selectedIds.count == 1 ? "" : "s")", isDisabled: selectedIds.isEmpty) {
                        for emp in company.activeEmployees where selectedIds.contains(emp.persistentModelID) {
                            let a = ProjectAssignment(employee: emp, project: project)
                            modelContext.insert(a)
                        }
                        try? modelContext.save(); dismiss()
                    }.padding(16)
                }
            }
            .navigationTitle("Add to \(project.name)").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } } }
        }
    }
}

// MARK: - Employee Detail
struct EmployeeDetailView: View {
    let employee: Employee; let company: Company
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showAddID = false; @State private var selectedIDImage: UIImage?; @State private var selectedIDLabel = ""
    @State private var showFullImage = false; @State private var showDeactivate = false; @State private var refreshID = UUID()

    var body: some View {
        ScrollView {
            VStack(spacing: 16) { profileHeader; projectsSection; idPhotosSection; deactivateButton }.padding(20)
        }.id(refreshID).background(Theme.background)
        .navigationTitle("Employee Details").navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showAddID) {
            IDPhotoCaptureView(title: "Capture ID") { img, lbl in
                let i = employee.idPhotoCount
                if i < 6 { employee.setIdPhoto(at: i, data: img.jpegData(compressionQuality: 0.7), label: lbl); try? modelContext.save(); refreshID = UUID() }
            }
        }
        .sheet(isPresented: $showFullImage) { IDFullImageView(image: selectedIDImage, label: selectedIDLabel) }
        .alert("Deactivate?", isPresented: $showDeactivate) {
            Button("Deactivate", role: .destructive) { employee.isActive = false; try? modelContext.save(); dismiss() }
            Button("Cancel", role: .cancel) {}
        } message: { Text("This employee will be hidden but records remain.") }
    }

    private var profileHeader: some View {
        VStack(spacing: 10) {
            if let pd = employee.profilePhoto, let img = UIImage(data: pd) {
                Image(uiImage: img).resizable().scaledToFill().frame(width: 90, height: 90).clipShape(Circle()).overlay(Circle().stroke(Theme.primary, lineWidth: 2))
            } else {
                ZStack { Circle().fill(Theme.primaryLight).frame(width: 90, height: 90)
                    Text(employee.initials).font(.system(size: 28, weight: .bold)).foregroundColor(Theme.textPrimary) }
            }
            Text(employee.name).font(.system(size: 20, weight: .bold)).foregroundColor(Theme.textPrimary)
            HStack(spacing: 6) {
                Text(employee.trade).font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.primary)
                    .padding(.horizontal, 10).padding(.vertical, 4).background(Theme.primary.opacity(0.1)).clipShape(Capsule())
                if !employee.badgeID.isEmpty {
                    Text(employee.badgeID).font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                        .padding(.horizontal, 10).padding(.vertical, 4).background(Theme.primaryLight).clipShape(Capsule())
                }
            }
            if !employee.phone.isEmpty {
                HStack(spacing: 4) { Image(systemName: "phone.fill").font(.system(size: 10)); Text(employee.phone).font(.system(size: 12)) }.foregroundColor(Theme.textSecondary)
            }
        }.padding(.vertical, 10)
    }

    private var projectsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack { Image(systemName: "folder.fill").font(.system(size: 13)).foregroundColor(Theme.primary)
                Text("Assigned Projects").font(.system(size: 13, weight: .bold)).foregroundColor(Theme.textPrimary); Spacer()
                Text("\(employee.assignedProjects.count)").font(.system(size: 11)).foregroundColor(Theme.textMuted) }
            if employee.assignedProjects.isEmpty {
                Text("Not assigned to any project").font(.system(size: 12)).foregroundColor(Theme.warning).padding(.vertical, 8)
            } else {
                ForEach(employee.assignedProjects, id: \.persistentModelID) { p in
                    HStack(spacing: 8) { Image(systemName: "building.2").font(.system(size: 11)).foregroundColor(Theme.primary)
                        Text(p.name).font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textPrimary); Spacer()
                        Text(p.address).font(.system(size: 10)).foregroundColor(Theme.textSecondary).lineLimit(1)
                    }.padding(8).background(Theme.primaryLight.opacity(0.5)).clipShape(RoundedRectangle(cornerRadius: Theme.radiusSM))
                }
            }
        }.padding(14).background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL, style: .continuous))
        .shadow(color: Theme.shadowColor, radius: 4, y: 2)
    }

    private var idPhotosSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack { Image(systemName: "creditcard.fill").font(.system(size: 14)).foregroundColor(Theme.primary)
                Text("OSHA Cards & IDs").font(.system(size: 14, weight: .bold)).foregroundColor(Theme.textPrimary); Spacer()
                Text("\(employee.idPhotoCount)/6").font(.system(size: 11)).foregroundColor(Theme.textMuted) }
            if employee.idPhotos.isEmpty {
                VStack(spacing: 6) { Image(systemName: "creditcard").font(.system(size: 28)).foregroundColor(Theme.textMuted)
                    Text("No IDs on file").font(.system(size: 12)).foregroundColor(Theme.textMuted) }.frame(maxWidth: .infinity).padding(.vertical, 20)
            } else {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                    ForEach(Array(employee.idPhotos.enumerated()), id: \.offset) { idx, idP in
                        Button { if let img = UIImage(data: idP.data) { selectedIDImage = img; selectedIDLabel = idP.label; showFullImage = true } } label: {
                            VStack(spacing: 4) {
                                if let img = UIImage(data: idP.data) { Image(uiImage: img).resizable().scaledToFill().frame(height: 100).clipShape(RoundedRectangle(cornerRadius: 8)) }
                                HStack { Text(idP.label).font(.system(size: 10, weight: .semibold)).foregroundColor(Theme.textPrimary).lineLimit(1); Spacer()
                                    Button { employee.removeIdPhoto(at: idx); try? modelContext.save(); refreshID = UUID() } label: { Image(systemName: "trash").font(.system(size: 10)).foregroundColor(Theme.danger) } }
                            }.padding(6).background(.white).clipShape(RoundedRectangle(cornerRadius: 10)).overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border, lineWidth: 1))
                        }
                    }
                }
            }
            if employee.idPhotoCount < 6 {
                Button { showAddID = true } label: {
                    HStack(spacing: 6) { Image(systemName: "plus.circle.fill").foregroundColor(Theme.primary)
                        Text("Add ID / OSHA Card").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textPrimary); Spacer() }
                    .padding(10).background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [8])).foregroundColor(Theme.border))
                }
            }
        }.padding(14).background(Theme.background).clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL))
    }

    private var deactivateButton: some View {
        Button { showDeactivate = true } label: {
            HStack { Image(systemName: "person.slash.fill").foregroundColor(Theme.danger)
                Text("Deactivate").font(.system(size: 13, weight: .semibold)).foregroundColor(Theme.danger) }
            .frame(maxWidth: .infinity).padding(.vertical, 14).background(Theme.dangerLight).clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL))
        }
    }
}

// MARK: - ID Full Image
struct IDFullImageView: View {
    let image: UIImage?; let label: String
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ZStack { Color.black.ignoresSafeArea(); if let img = image { Image(uiImage: img).resizable().scaledToFit().padding(8) } }
            .navigationTitle(label).navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Close") { dismiss() }.foregroundColor(.white) } }
            .toolbarBackground(.hidden, for: .navigationBar)
        }
    }
}

// MARK: - ID Photo Capture
struct IDPhotoCaptureView: View {
    let title: String; let onSave: (UIImage, String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var capturedImage: UIImage?; @State private var label = ""
    @State private var showCamera = false; @State private var showLibrary = false; @State private var selectedPhotoItem: PhotosPickerItem?
    let idTypes = ["OSHA 10","OSHA 30","Driver's License","Union Card","SST Card","Hard Hat Sticker","Other"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if let img = capturedImage {
                        Image(uiImage: img).resizable().scaledToFit().frame(maxHeight: 260).clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.success, lineWidth: 2))
                        Button { capturedImage = nil } label: { Text("Retake / Change").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.primary) }
                        idTypeSelector
                        ThemedTextField(label: "Custom Label", text: $label, placeholder: "e.g., OSHA 30 - Exp 2027")
                        PrimaryButton("Save ID Photo", isDisabled: label.trimmed.isEmpty) { onSave(img, label); dismiss() }
                    } else {
                        VStack(spacing: 6) { Image(systemName: "creditcard.fill").font(.system(size: 40)).foregroundColor(Theme.primary)
                            Text(title).font(.system(size: 16, weight: .bold)).foregroundColor(Theme.textPrimary) }.padding(.top, 20)
                        Button { openCameraSafely() } label: { captureOptionRow(icon: "camera.fill", color: Theme.primary, text: "Take Photo") }
                        PhotosPicker(selection: $selectedPhotoItem, matching: .images) { captureOptionRow(icon: "photo.fill", color: Theme.primary, text: "Upload from Device") }
                    }
                }.padding(20)
            }.background(Theme.background)
            .navigationTitle(title).navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() } } }
            .fullScreenCover(isPresented: $showCamera) { IDCameraWrapperView(capturedImage: $capturedImage).ignoresSafeArea() }
            .sheet(isPresented: $showLibrary) { CameraPickerView(image: $capturedImage) }
            .onChange(of: selectedPhotoItem) { _, v in Task { if let d = try? await v?.loadTransferable(type: Data.self), let img = UIImage(data: d) { capturedImage = img } } }
        }
    }

    private var idTypeSelector: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("ID Type").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textSecondary)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 90), spacing: 6)], spacing: 6) {
                ForEach(idTypes, id: \.self) { t in
                    Button { label = t } label: {
                        Text(t).font(.system(size: 11, weight: .medium)).foregroundColor(label == t ? Theme.primary : Theme.textSecondary)
                            .padding(.horizontal, 10).padding(.vertical, 6).frame(maxWidth: .infinity)
                            .background(label == t ? Theme.primary.opacity(0.12) : .white).clipShape(Capsule())
                            .overlay(Capsule().stroke(label == t ? Theme.primary : Theme.border, lineWidth: 1))
                    }
                }
            }
        }
    }

    private func captureOptionRow(icon: String, color: Color, text: String) -> some View {
        HStack(spacing: 10) {
            ZStack { Circle().fill(color.opacity(0.1)).frame(width: 44, height: 44); Image(systemName: icon).font(.system(size: 18)).foregroundColor(color) }
            Text(text).font(.system(size: 14, weight: .semibold)).foregroundColor(Theme.textPrimary); Spacer()
            Image(systemName: "chevron.right").foregroundColor(Theme.textMuted)
        }.padding(14).background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL))
        .shadow(color: Theme.shadowColor, radius: 4, y: 2)
    }

    private func openCameraSafely() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else { showLibrary = true; return }
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized: showCamera = true
        case .notDetermined: AVCaptureDevice.requestAccess(for: .video) { granted in DispatchQueue.main.async { if granted { showCamera = true } else { showLibrary = true } } }
        default: showLibrary = true
        }
    }
}

// MARK: - Photo Library Picker
struct CameraPickerView: UIViewControllerRepresentable {
    @Binding var image: UIImage?; @Environment(\.dismiss) private var dismiss
    func makeUIViewController(context: Context) -> UIImagePickerController { let p = UIImagePickerController(); p.sourceType = .photoLibrary; p.delegate = context.coordinator; return p }
    func updateUIViewController(_ vc: UIImagePickerController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPickerView; init(_ p: CameraPickerView) { parent = p }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) { if let img = info[.originalImage] as? UIImage { parent.image = img }; parent.dismiss() }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { parent.dismiss() }
    }
}

// MARK: - Camera Wrapper (safe UIKit presentation)
struct IDCameraWrapperView: UIViewControllerRepresentable {
    @Binding var capturedImage: UIImage?; @Environment(\.dismiss) private var dismiss
    func makeUIViewController(context: Context) -> IDCameraHostVC { let vc = IDCameraHostVC(); vc.onImage = { img in capturedImage = img; dismiss() }; vc.onCancel = { dismiss() }; return vc }
    func updateUIViewController(_ vc: IDCameraHostVC, context: Context) {}
}

// MARK: - Simple Photo Capture (profile photo)
struct SimplePhotoCaptureView: View {
    let onSave: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var capturedImage: UIImage?; @State private var showCamera = false; @State private var showLibrary = false
    @State private var selectedPhotoItem: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Spacer()
                if let img = capturedImage {
                    Image(uiImage: img).resizable().scaledToFill().frame(width: 200, height: 200).clipShape(Circle()).overlay(Circle().stroke(Theme.success, lineWidth: 3))
                    HStack(spacing: 16) {
                        Button { capturedImage = nil } label: { Text("Retake").font(.system(size: 14, weight: .semibold)).foregroundColor(Theme.textPrimary)
                            .padding(.horizontal, 24).padding(.vertical, 12).background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: 12))
                            .shadow(color: Theme.shadowColor, radius: 4, y: 2) }
                        Button { onSave(img); dismiss() } label: { Text("Use Photo").font(.system(size: 14, weight: .bold)).foregroundColor(.white)
                            .padding(.horizontal, 24).padding(.vertical, 12).background(Theme.primary).clipShape(RoundedRectangle(cornerRadius: 12)) }
                    }.padding(.top, 12)
                } else {
                    ZStack { Circle().fill(Theme.primaryLight).frame(width: 200, height: 200)
                        VStack(spacing: 8) { Image(systemName: "person.crop.circle.fill").font(.system(size: 60)).foregroundColor(Theme.primary)
                            Text("Employee Photo").font(.system(size: 13, weight: .semibold)).foregroundColor(Theme.textSecondary) } }
                    VStack(spacing: 10) {
                        Button { openCameraSafe() } label: {
                            HStack(spacing: 8) { Image(systemName: "camera.fill"); Text("Take Photo").font(.system(size: 14, weight: .semibold)) }
                            .foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 14).background(Theme.primary).clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                            HStack(spacing: 8) { Image(systemName: "photo.fill"); Text("Choose from Library").font(.system(size: 14, weight: .semibold)) }
                            .foregroundColor(Theme.textPrimary).frame(maxWidth: .infinity).padding(.vertical, 14).background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: 12))
                            .shadow(color: Theme.shadowColor, radius: 4, y: 2)
                        }
                    }.padding(.horizontal, 40)
                }
                Spacer()
            }.background(Theme.background)
            .navigationTitle("Employee Photo").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() } } }
            .fullScreenCover(isPresented: $showCamera) { IDCameraWrapperView(capturedImage: $capturedImage).ignoresSafeArea() }
            .sheet(isPresented: $showLibrary) { CameraPickerView(image: $capturedImage) }
            .onChange(of: selectedPhotoItem) { _, v in Task { if let d = try? await v?.loadTransferable(type: Data.self), let img = UIImage(data: d) { capturedImage = img } } }
        }
    }

    private func openCameraSafe() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else { showLibrary = true; return }
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized: showCamera = true
        case .notDetermined: AVCaptureDevice.requestAccess(for: .video) { granted in DispatchQueue.main.async { if granted { showCamera = true } else { showLibrary = true } } }
        default: showLibrary = true
        }
    }
}

class IDCameraHostVC: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    var onImage: ((UIImage) -> Void)?; var onCancel: (() -> Void)?; private var didPresent = false; private var isPickerActive = false
    override func viewDidLoad() { super.viewDidLoad(); view.backgroundColor = .black }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated); guard !didPresent, !isPickerActive else { return }; didPresent = true; isPickerActive = true
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else { onCancel?(); return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            guard let self = self, self.presentedViewController == nil else { return }
            let picker = UIImagePickerController(); picker.sourceType = .camera; picker.delegate = self; picker.modalPresentationStyle = .fullScreen
            self.present(picker, animated: true)
        }
    }
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        isPickerActive = false
        picker.dismiss(animated: true) { [weak self] in if let img = info[.originalImage] as? UIImage { self?.onImage?(img) } else { self?.onCancel?() } }
    }
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { isPickerActive = false; picker.dismiss(animated: true) { [weak self] in self?.onCancel?() } }
}
