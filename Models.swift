import Foundation
import SwiftData

// MARK: - Company
@Model
final class Company {
    var name: String = ""
    var address: String = ""
    var phone: String = ""
    var email: String = ""
    var password: String = ""
    var logoData: Data?
    var setupDone: Bool = false
    var regularHoursLimit: Double = 8.0

    @Relationship(deleteRule: .cascade, inverse: \Project.company)
    var projects: [Project] = []

    @Relationship(deleteRule: .cascade, inverse: \Employee.company)
    var employees: [Employee] = []

    init(name: String = "", address: String = "", phone: String = "", email: String = "",
         password: String = "", logoData: Data? = nil, setupDone: Bool = false, regularHoursLimit: Double = 8.0) {
        self.name = name; self.address = address; self.phone = phone; self.email = email
        self.password = password; self.logoData = logoData; self.setupDone = setupDone
        self.regularHoursLimit = regularHoursLimit
    }

    var activeEmployees: [Employee] {
        employees.filter { $0.isActive }.sorted { $0.name < $1.name }
    }
}

// MARK: - Project
@Model
final class Project {
    var name: String = ""
    var address: String = ""
    var status: String = "active"
    var startDate: Date = Date.now
    var endDate: Date?
    var createdAt: Date = Date.now
    var managerName: String = ""
    var managerPhone: String = ""
    var managerEmail: String = ""

    var company: Company?

    @Relationship(deleteRule: .cascade, inverse: \ProjectAssignment.project)
    var assignments: [ProjectAssignment] = []

    @Relationship(deleteRule: .cascade, inverse: \AttendanceRecord.project)
    var attendanceRecords: [AttendanceRecord] = []

    @Relationship(deleteRule: .cascade, inverse: \IncidentReport.project)
    var incidentReports: [IncidentReport] = []

    @Relationship(deleteRule: .cascade, inverse: \RFIRequest.project)
    var rfiRequests: [RFIRequest] = []

    @Relationship(deleteRule: .cascade, inverse: \DailyWorkLog.project)
    var dailyWorkLogs: [DailyWorkLog] = []

    init(name: String, address: String, status: String = "active", startDate: Date = .now,
         managerName: String = "", managerPhone: String = "", managerEmail: String = "") {
        self.name = name; self.address = address; self.status = status; self.startDate = startDate
        self.managerName = managerName; self.managerPhone = managerPhone; self.managerEmail = managerEmail
        self.createdAt = .now
    }

    var assignedEmployees: [Employee] {
        assignments.compactMap { $0.employee }.filter { $0.isActive }.sorted { $0.name < $1.name }
    }

    var totalWorkDays: Int {
        Set(attendanceRecords.map { Calendar.current.startOfDay(for: $0.date) }).count
    }

    var totalHoursWorked: Double {
        attendanceRecords.compactMap { $0.hoursWorked }.reduce(0, +)
    }
}

// MARK: - ProjectAssignment (Junction: Employee <-> Project)
@Model
final class ProjectAssignment {
    var assignedAt: Date = Date.now
    var employee: Employee?
    var project: Project?

    init(employee: Employee, project: Project) {
        self.assignedAt = .now
        self.employee = employee
        self.project = project
    }
}

// MARK: - Employee (Company-level)
@Model
final class Employee: Identifiable {
    var name: String = ""
    var trade: String = ""
    var badgeID: String = ""
    var phone: String = ""
    var isActive: Bool = true
    var addedAt: Date = Date.now

    var company: Company?

    @Relationship(deleteRule: .cascade, inverse: \ProjectAssignment.employee)
    var assignments: [ProjectAssignment] = []

    var profilePhoto: Data?
    var idPhoto1: Data?; var idPhoto2: Data?; var idPhoto3: Data?
    var idPhoto4: Data?; var idPhoto5: Data?; var idPhoto6: Data?
    var idLabel1: String?; var idLabel2: String?; var idLabel3: String?
    var idLabel4: String?; var idLabel5: String?; var idLabel6: String?

    init(name: String, trade: String, badgeID: String = "", phone: String = "", isActive: Bool = true) {
        self.name = name; self.trade = trade; self.badgeID = badgeID; self.phone = phone
        self.isActive = isActive; self.addedAt = .now
    }

    var initials: String {
        let p = name.split(separator: " ")
        return ((p.first.map { String($0.prefix(1)) } ?? "") + (p.count > 1 ? String(p.last!.prefix(1)) : "")).uppercased()
    }

    var assignedProjects: [Project] {
        assignments.compactMap { $0.project }.sorted { $0.name < $1.name }
    }

    var idPhotos: [(label: String, data: Data)] {
        var r: [(String, Data)] = []
        if let d = idPhoto1 { r.append((idLabel1 ?? "ID 1", d)) }
        if let d = idPhoto2 { r.append((idLabel2 ?? "ID 2", d)) }
        if let d = idPhoto3 { r.append((idLabel3 ?? "ID 3", d)) }
        if let d = idPhoto4 { r.append((idLabel4 ?? "ID 4", d)) }
        if let d = idPhoto5 { r.append((idLabel5 ?? "ID 5", d)) }
        if let d = idPhoto6 { r.append((idLabel6 ?? "ID 6", d)) }
        return r
    }

    var idPhotoCount: Int { idPhotos.count }

    func setIdPhoto(at index: Int, data: Data?, label: String?) {
        switch index {
        case 0: idPhoto1 = data; idLabel1 = label
        case 1: idPhoto2 = data; idLabel2 = label
        case 2: idPhoto3 = data; idLabel3 = label
        case 3: idPhoto4 = data; idLabel4 = label
        case 4: idPhoto5 = data; idLabel5 = label
        case 5: idPhoto6 = data; idLabel6 = label
        default: break
        }
    }

    func removeIdPhoto(at index: Int) { setIdPhoto(at: index, data: nil, label: nil) }

    func isAssigned(to project: Project) -> Bool {
        assignments.contains { $0.project?.persistentModelID == project.persistentModelID }
    }
}

// MARK: - Attendance Record
@Model
final class AttendanceRecord: Identifiable {
    var date: Date = Date.now
    var inTime: Date = Date.now
    var outTime: Date?
    var photoData: Data?
    var signatureData: Data?
    var notes: String = ""
    var employeeName: String = ""
    var employeeTrade: String = ""
    var snapshotCompanyName: String = ""
    var snapshotProjectName: String = ""
    var snapshotProjectAddress: String = ""
    var snapshotPMName: String = ""

    var employee: Employee?
    var project: Project?

    init(employee: Employee, project: Project, photoData: Data? = nil, signatureData: Data? = nil) {
        self.date = Calendar.current.startOfDay(for: .now); self.inTime = .now
        self.photoData = photoData; self.signatureData = signatureData; self.notes = ""
        self.employeeName = employee.name; self.employeeTrade = employee.trade
        self.snapshotCompanyName = project.company?.name ?? ""
        self.snapshotProjectName = project.name; self.snapshotProjectAddress = project.address
        self.snapshotPMName = project.managerName
        self.employee = employee; self.project = project
    }

    var inTimeFormatted: String { inTime.formatted(date: .omitted, time: .shortened) }
    var outTimeFormatted: String? { outTime?.formatted(date: .omitted, time: .shortened) }
    var hoursWorked: Double? { guard let out = outTime else { return nil }; return out.timeIntervalSince(inTime) / 3600.0 }
    var hoursWorkedFormatted: String { guard let h = hoursWorked else { return "\u{2014}" }; return String(format: "%.1f", h) }
    var isCheckedOut: Bool { outTime != nil }
    func regularHours(limit: Double = 8.0) -> Double { guard let t = hoursWorked else { return 0 }; return min(t, limit) }
    func overtimeHours(limit: Double = 8.0) -> Double { guard let t = hoursWorked else { return 0 }; return max(t - limit, 0) }
}

// MARK: - Incident Report
@Model
final class IncidentReport: Identifiable {
    var type: String = ""
    var severity: String = ""
    var desc: String = ""
    var witnesses: String = ""
    var createdAt: Date = Date.now
    var snapshotCompanyName: String = ""
    var snapshotProjectName: String = ""
    var snapshotPMName: String = ""
    var photo1: Data?; var photo2: Data?; var photo3: Data?; var photo4: Data?; var photo5: Data?

    var project: Project?

    init(type: String, severity: String, desc: String, witnesses: String = "", project: Project) {
        self.type = type; self.severity = severity; self.desc = desc; self.witnesses = witnesses
        self.createdAt = .now
        self.snapshotCompanyName = project.company?.name ?? ""
        self.snapshotProjectName = project.name; self.snapshotPMName = project.managerName
        self.project = project
    }

    var photos: [Data] { [photo1, photo2, photo3, photo4, photo5].compactMap { $0 } }
    var photoCount: Int { photos.count }
}

// MARK: - RFI Request
@Model
final class RFIRequest: Identifiable {
    var subject: String = ""
    var category: String = ""
    var priority: String = ""
    var desc: String = ""
    var requestedFrom: String = ""
    var status: String = "Open"
    var createdAt: Date = Date.now
    var dueDate: Date?
    var snapshotCompanyName: String = ""
    var snapshotProjectName: String = ""
    var snapshotPMName: String = ""
    var photo1: Data?; var photo2: Data?; var photo3: Data?; var photo4: Data?; var photo5: Data?

    var project: Project?

    init(subject: String, category: String, priority: String, desc: String, requestedFrom: String = "", project: Project) {
        self.subject = subject; self.category = category; self.priority = priority; self.desc = desc
        self.requestedFrom = requestedFrom; self.status = "Open"; self.createdAt = .now
        self.snapshotCompanyName = project.company?.name ?? ""
        self.snapshotProjectName = project.name; self.snapshotPMName = project.managerName
        self.project = project
    }

    var photos: [Data] { [photo1, photo2, photo3, photo4, photo5].compactMap { $0 } }
    var photoCount: Int { photos.count }
}

// MARK: - Daily Work Log
@Model
final class DailyWorkLog: Identifiable {
    var date: Date = Date.now
    var createdAt: Date = Date.now
    var workDescription: String = ""
    var weatherCondition: String = ""
    var delayNotes: String = ""
    var safetyNotes: String = ""
    var materialsUsed: String = ""
    var equipmentUsed: String = ""
    var visitorsOnSite: String = ""
    var snapshotCompanyName: String = ""
    var snapshotCompanyAddress: String = ""
    var snapshotCompanyPhone: String = ""
    var snapshotCompanyEmail: String = ""
    var snapshotProjectName: String = ""
    var snapshotProjectAddress: String = ""
    var snapshotPMName: String = ""
    var snapshotPMPhone: String = ""

    var project: Project?

    @Relationship(deleteRule: .cascade, inverse: \WorkLogPhoto.workLog)
    var photoEntries: [WorkLogPhoto] = []

    init(project: Project) {
        self.date = Calendar.current.startOfDay(for: .now); self.createdAt = .now
        self.snapshotCompanyName = project.company?.name ?? ""
        self.snapshotCompanyAddress = project.company?.address ?? ""
        self.snapshotCompanyPhone = project.company?.phone ?? ""
        self.snapshotCompanyEmail = project.company?.email ?? ""
        self.snapshotProjectName = project.name; self.snapshotProjectAddress = project.address
        self.snapshotPMName = project.managerName; self.snapshotPMPhone = project.managerPhone
        self.project = project
    }

    var photos: [Data] { photoEntries.sorted { $0.capturedAt < $1.capturedAt }.map { $0.imageData } }
    var photoCount: Int { photoEntries.count }
}

// MARK: - Work Log Photo
@Model
final class WorkLogPhoto: Identifiable {
    var imageData: Data = Data()
    var capturedAt: Date = Date.now
    var workLog: DailyWorkLog?

    init(imageData: Data) {
        self.imageData = imageData; self.capturedAt = .now
    }
}
