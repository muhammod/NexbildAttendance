import SwiftUI
import SwiftData

struct HistoryView: View {
    let company: Company
    @Binding var activeProject: Project?
    @State private var selectedDate: Date = Date()
    @State private var showDailyReport = false
    @State private var showIncidentExport = false
    @State private var showRFIExport = false
    @State private var showAllRFIs = false
    @State private var showExportCenter = false
    @State private var viewMode = 0

    private var allRecords: [AttendanceRecord] { activeProject?.attendanceRecords ?? [] }
    private var allIncidents: [IncidentReport] { activeProject?.incidentReports ?? [] }
    private var allRFIs: [RFIRequest] { activeProject?.rfiRequests ?? [] }
    private var recordsForDate: [AttendanceRecord] { allRecords.filter { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) } }
    private var incidentsForDate: [IncidentReport] { allIncidents.filter { Calendar.current.isDate($0.createdAt, inSameDayAs: selectedDate) } }
    private var rfisForDate: [RFIRequest] { allRFIs.filter { Calendar.current.isDate($0.createdAt, inSameDayAs: selectedDate) } }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("NEXBILD ATTENDANCE").font(.system(size: 10, weight: .bold)).tracking(2).foregroundColor(Theme.primary)
                    HStack {
                        Text(L.history).font(.system(size: 24, weight: .bold)).foregroundColor(.white)
                        Spacer()
                        HStack(spacing: 0) {
                            tabButton(icon: "calendar", idx: 0)
                            tabButton(icon: "list.bullet", idx: 1)
                            tabButton(icon: "chart.bar.doc.horizontal", idx: 2)
                            tabButton(icon: "square.and.arrow.up", idx: 3)
                        }.background(Color.white.opacity(0.05)).clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    if let p = activeProject { Text(p.name).font(.system(size: 12)).foregroundColor(Theme.textMuted) }
                }.frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 20).padding(.vertical, 14).background(Color(hex: "0F172A"))

                if viewMode == 0 { calendarView }
                else if viewMode == 1 { listView }
                else if viewMode == 2 { projectSummaryView }
                else { exportCenterView }
            }
        }
        .sheet(isPresented: $showDailyReport) {
            if let p = activeProject { DailyReportView(company: company, project: p, date: selectedDate.formatted(date: .abbreviated, time: .omitted), records: recordsForDate) }
        }
        .sheet(isPresented: $showIncidentExport) {
            if let p = activeProject { IncidentPDFView(company: company, project: p, incidents: incidentsForDate) }
        }
        .sheet(isPresented: $showRFIExport) {
            if let p = activeProject { RFIPDFView(company: company, project: p, rfis: rfisForDate) }
        }
        .sheet(isPresented: $showAllRFIs) {
            if let p = activeProject { RFIPDFView(company: company, project: p, rfis: p.rfiRequests) }
        }
    }

    private func tabButton(icon: String, idx: Int) -> some View {
        Button { viewMode = idx } label: {
            Image(systemName: icon).font(.system(size: 12, weight: .semibold))
                .foregroundColor(viewMode == idx ? Theme.primary : .white)
                .padding(8).background(viewMode == idx ? Color.white.opacity(0.15) : .clear)
                .clipShape(RoundedRectangle(cornerRadius: 6))
        }
    }

    // MARK: - Calendar View
    private var calendarView: some View {
        ScrollView {
            VStack(spacing: 12) {
                DatePicker("", selection: $selectedDate, displayedComponents: .date)
                    .datePickerStyle(.graphical).tint(Theme.primary)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Color.white)
                    .environment(\.colorScheme, .light)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL))
                    .overlay(RoundedRectangle(cornerRadius: Theme.radiusXL).stroke(Theme.border, lineWidth: 1))

                Text(selectedDate.formatted(.dateTime.weekday(.wide).month(.wide).day().year()))
                    .font(.system(size: 14, weight: .bold)).foregroundColor(Theme.textPrimary)

                HStack(spacing: 12) {
                    dateTile(icon: "person.3.fill", iconColor: recordsForDate.isEmpty ? Theme.textMuted : Theme.success,
                             title: "Attendance", count: "\(recordsForDate.count) records",
                             bg: recordsForDate.isEmpty ? Theme.surface : Theme.successLight.opacity(0.5),
                             enabled: !recordsForDate.isEmpty) { showDailyReport = true }
                    dateTile(icon: "exclamationmark.triangle.fill", iconColor: incidentsForDate.isEmpty ? Theme.textMuted : Theme.danger,
                             title: "Incidents", count: "\(incidentsForDate.count) reports",
                             bg: incidentsForDate.isEmpty ? Theme.surface : Theme.dangerLight.opacity(0.5),
                             enabled: !incidentsForDate.isEmpty) { showIncidentExport = true }
                }
                dateTile(icon: "envelope.badge.fill", iconColor: rfisForDate.isEmpty ? Theme.textMuted : Theme.purple,
                         title: "RFIs", count: "\(rfisForDate.count) requests",
                         bg: rfisForDate.isEmpty ? Theme.surface : Theme.purple.opacity(0.08),
                         enabled: !rfisForDate.isEmpty) { showRFIExport = true }

                ForEach(recordsForDate) { rec in
                    HStack(spacing: 8) {
                        EmployeeAvatar(name: rec.employeeName, status: rec.isCheckedOut ? .checkedOut : .present, size: 28)
                        Text(rec.employeeName).font(.system(size: 11, weight: .medium)).foregroundColor(Theme.textPrimary)
                        Spacer()
                        Text(rec.inTimeFormatted).font(.system(size: 10)).foregroundColor(Theme.textSecondary)
                        Text("\u{2192}").font(.system(size: 9)).foregroundColor(Theme.textMuted)
                        Text(rec.outTimeFormatted ?? "\u{2014}").font(.system(size: 10)).foregroundColor(Theme.textSecondary)
                        Text(rec.hoursWorkedFormatted + "h").font(.system(size: 10, weight: .semibold)).foregroundColor(Theme.textPrimary)
                    }.padding(.horizontal, 10).padding(.vertical, 6)
                }.background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: Theme.radiusMD))
            }.padding(16).padding(.bottom, 30)
        }
    }

    private func dateTile(icon: String, iconColor: Color, title: String, count: String, bg: Color, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 20)).foregroundColor(iconColor)
                Text(title).font(.system(size: 11, weight: .semibold)).foregroundColor(Theme.textPrimary)
                Text(count).font(.system(size: 10)).foregroundColor(Theme.textSecondary)
            }
            .frame(maxWidth: .infinity).padding(14).background(bg)
            .clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL))
        }.disabled(!enabled)
    }

    // MARK: - List View
    private var listView: some View {
        ScrollView {
            VStack(spacing: 10) {
                let grouped = Dictionary(grouping: allRecords) { $0.date.formatted(date: .abbreviated, time: .omitted) }
                let sorted = grouped.sorted { $0.key > $1.key }
                if sorted.isEmpty { EmptyStateView(icon: "\u{1F4CA}", title: "No history", subtitle: "Records appear after check-ins") }
                ForEach(sorted, id: \.0) { date, records in
                    Button {
                        if let r = records.first { selectedDate = r.date }; showDailyReport = true
                    } label: {
                        HStack(spacing: 12) {
                            VStack(spacing: 2) {
                                let parts = date.split(separator: " ")
                                Text(parts.count > 1 ? String(parts[1]).replacingOccurrences(of: ",", with: "") : "--")
                                    .font(.system(size: 22, weight: .bold)).foregroundColor(Theme.textPrimary)
                                Text(parts.count > 0 ? String(parts[0]) : "--")
                                    .font(.system(size: 10)).foregroundColor(Theme.textSecondary)
                            }.frame(width: 50, height: 50).background(Theme.primaryLight).clipShape(RoundedRectangle(cornerRadius: 10))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(date).font(.system(size: 13, weight: .semibold)).foregroundColor(Theme.textPrimary)
                                let h = records.compactMap { $0.hoursWorked }.reduce(0, +)
                                HStack(spacing: 8) {
                                    Text("\(records.count) emp").font(.system(size: 11)).foregroundColor(Theme.textSecondary)
                                    Text(String(format: "%.1fh", h)).font(.system(size: 11)).foregroundColor(Theme.primary)
                                }
                            }
                            Spacer()
                            Image(systemName: "doc.text.magnifyingglass").font(.system(size: 14)).foregroundColor(Theme.primary)
                        }.padding(12).background(Theme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL))
                        .overlay(RoundedRectangle(cornerRadius: Theme.radiusXL).stroke(Theme.border, lineWidth: 1))
                    }
                }
            }.padding(16).padding(.bottom, 30)
        }
    }

    // MARK: - Project Summary
    private var projectSummaryView: some View {
        ScrollView {
            VStack(spacing: 12) {
                if let project = activeProject {
                    VStack(spacing: 6) {
                        Text(project.name).font(.system(size: 18, weight: .bold)).foregroundColor(Theme.textPrimary)
                        Text(project.address).font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                        if !project.managerName.isEmpty {
                            HStack(spacing: 4) {
                                Image(systemName: "person.badge.shield.checkmark.fill").font(.system(size: 11))
                                Text("PM: \(project.managerName)").font(.system(size: 12, weight: .semibold))
                            }.foregroundColor(Theme.success)
                        }
                        Text("Since \(project.startDate.formatted(date: .abbreviated, time: .omitted))")
                            .font(.system(size: 10)).foregroundColor(Theme.textMuted)
                    }.padding(.vertical, 8)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        summaryCard(label: "\u{1F477} Workers", value: "\(project.assignedEmployees.count)", color: Theme.primary)
                        summaryCard(label: "\u{1F4C5} Work Days", value: "\(project.totalWorkDays)", color: Theme.primary)
                        summaryCard(label: "\u{23F1}\u{FE0F} Total Hours", value: String(format: "%.0f", project.totalHoursWorked), color: Theme.success)
                        summaryCard(label: "\u{26A0}\u{FE0F} Incidents", value: "\(project.incidentReports.count)", color: Theme.danger)
                        summaryCard(label: "\u{1F4E8} RFIs", value: "\(project.rfiRequests.count)", color: Theme.purple)
                        let avgHrs = project.totalWorkDays > 0 ? project.totalHoursWorked / Double(project.totalWorkDays) : 0
                        summaryCard(label: "\u{1F4CA} Avg Hrs/Day", value: String(format: "%.1f", avgHrs), color: Theme.textPrimary)
                    }

                    Text("Employee Breakdown").font(.system(size: 13, weight: .bold)).foregroundColor(Theme.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading).padding(.top, 8)
                    ForEach(project.assignedEmployees) { emp in
                        employeeBreakdownRow(project: project, emp: emp)
                    }

                    if !project.rfiRequests.isEmpty {
                        HStack {
                            Text("RFIs (\(project.rfiRequests.count))").font(.system(size: 13, weight: .bold)).foregroundColor(Theme.textPrimary)
                            Spacer()
                            Button { showAllRFIs = true } label: {
                                Text("View All & Export").font(.system(size: 11, weight: .semibold)).foregroundColor(Theme.purple)
                            }
                        }.padding(.top, 8)
                        ForEach(project.rfiRequests) { rfi in rfiRow(rfi: rfi) }
                    }
                } else {
                    EmptyStateView(icon: "\u{1F4CA}", title: "No project", subtitle: "Select a project first")
                }
            }.padding(16).padding(.bottom, 30)
        }
    }

    private func employeeBreakdownRow(project: Project, emp: Employee) -> some View {
        let empRecords = project.attendanceRecords.filter { $0.employee?.persistentModelID == emp.persistentModelID }
        let days = Set(empRecords.map { Calendar.current.startOfDay(for: $0.date) }).count
        let hours = empRecords.compactMap { $0.hoursWorked }.reduce(0, +)
        return HStack(spacing: 10) {
            if let pd = emp.profilePhoto, let img = UIImage(data: pd) {
                Image(uiImage: img).resizable().scaledToFill().frame(width: 36, height: 36).clipShape(Circle())
            } else { EmployeeAvatar(name: emp.name, status: .present, size: 36) }
            VStack(alignment: .leading, spacing: 1) {
                Text(emp.name).font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textPrimary)
                Text(emp.trade).font(.system(size: 10)).foregroundColor(Theme.textSecondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 1) {
                Text("\(days) days").font(.system(size: 11, weight: .semibold)).foregroundColor(Theme.primary)
                Text(String(format: "%.1fh", hours)).font(.system(size: 10)).foregroundColor(Theme.textSecondary)
            }
        }.padding(10).background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: Theme.radiusMD))
    }

    private func rfiRow(rfi: RFIRequest) -> some View {
        HStack(spacing: 8) {
            Circle().fill(rfi.status == "Open" ? Theme.purple : Theme.success).frame(width: 8, height: 8)
            VStack(alignment: .leading, spacing: 1) {
                Text(rfi.subject).font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textPrimary)
                HStack(spacing: 4) {
                    Text(rfi.category).font(.system(size: 10)).foregroundColor(Theme.textSecondary)
                    Text("\u{00B7}").foregroundColor(Theme.textMuted)
                    Text(rfi.priority).font(.system(size: 10, weight: .semibold))
                        .foregroundColor(rfi.priority == "Urgent" ? Theme.danger : Theme.textSecondary)
                }
            }
            Spacer()
            Text(rfi.status).font(.system(size: 10, weight: .bold))
                .foregroundColor(rfi.status == "Open" ? Theme.purple : Theme.success)
                .padding(.horizontal, 6).padding(.vertical, 2)
                .background(rfi.status == "Open" ? Theme.purple.opacity(0.1) : Theme.successLight)
                .clipShape(RoundedRectangle(cornerRadius: 4))
        }.padding(10).background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: Theme.radiusMD))
    }

    // MARK: - Export Center (NEW - 4th tab)
    private var exportCenterView: some View {
        ExportCenterView(company: company, project: activeProject)
    }

    private func summaryCard(label: String, value: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.system(size: 24, weight: .bold)).foregroundColor(color)
            Text(label).font(.system(size: 11)).foregroundColor(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity).padding(14)
        .background(color.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL))
        .overlay(RoundedRectangle(cornerRadius: Theme.radiusXL).stroke(Theme.border, lineWidth: 1))
    }
}

// MARK: - Export Center
struct ExportCenterView: View {
    let company: Company
    let project: Project?
    @State private var dateRange = 0  // 0=daily, 1=monthly, 2=yearly, 3=custom
    @State private var selectedDate = Date()
    @State private var startDate = Date()
    @State private var endDate = Date()
    @State private var includeAttendance = true
    @State private var includeIncidents = true
    @State private var includeRFIs = true
    @State private var includeWorkLogs = true
    @State private var exportFormat: ExportFormat = .pdf

    private var dateLabel: String {
        switch dateRange {
        case 0: return selectedDate.formatted(date: .abbreviated, time: .omitted)
        case 1: return selectedDate.formatted(.dateTime.month(.wide).year())
        case 2: return selectedDate.formatted(.dateTime.year())
        default: return "\(startDate.formatted(date: .abbreviated, time: .omitted)) - \(endDate.formatted(date: .abbreviated, time: .omitted))"
        }
    }

    private func inRange(_ date: Date) -> Bool {
        let cal = Calendar.current
        switch dateRange {
        case 0: return cal.isDate(date, inSameDayAs: selectedDate)
        case 1: return cal.component(.month, from: date) == cal.component(.month, from: selectedDate) &&
                       cal.component(.year, from: date) == cal.component(.year, from: selectedDate)
        case 2: return cal.component(.year, from: date) == cal.component(.year, from: selectedDate)
        default:
            let s = cal.startOfDay(for: startDate)
            let e = cal.startOfDay(for: endDate).addingTimeInterval(86400)
            return date >= s && date < e
        }
    }

    private var filteredRecords: [AttendanceRecord] { project?.attendanceRecords.filter { inRange($0.date) } ?? [] }
    private var filteredIncidents: [IncidentReport] { project?.incidentReports.filter { inRange($0.createdAt) } ?? [] }
    private var filteredRFIs: [RFIRequest] { project?.rfiRequests.filter { inRange($0.createdAt) } ?? [] }
    private var filteredWorkLogs: [DailyWorkLog] { project?.dailyWorkLogs.filter { inRange($0.date) } ?? [] }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                // Header
                VStack(spacing: 4) {
                    Image(systemName: "square.and.arrow.up.circle.fill").font(.system(size: 36)).foregroundColor(Theme.primary)
                    Text("Export Center").font(.system(size: 18, weight: .bold)).foregroundColor(Theme.textPrimary)
                    Text("Generate and share reports").font(.system(size: 12)).foregroundColor(Theme.textSecondary)
                }.padding(.top, 6)

                // Date range selector
                dateRangeSelector

                // Date pickers
                datePickerSection

                // Document type selector
                documentSelector

                // Format selector
                formatSelector

                // Preview counts
                previewCounts

                // Export buttons
                exportButtons

            }.padding(16).padding(.bottom, 30)
        }
    }

    private var dateRangeSelector: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("REPORT PERIOD").font(.system(size: 10, weight: .bold)).tracking(1).foregroundColor(Theme.textMuted)
            HStack(spacing: 6) {
                ForEach(Array(["Daily", "Monthly", "Yearly", "Custom"].enumerated()), id: \.offset) { idx, label in
                    Button { dateRange = idx } label: {
                        Text(label).font(.system(size: 12, weight: .semibold))
                            .foregroundColor(dateRange == idx ? .white : Theme.textPrimary)
                            .padding(.horizontal, 12).padding(.vertical, 8)
                            .frame(maxWidth: .infinity)
                            .background(dateRange == idx ? Theme.primary : Theme.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
        }
    }

    private var datePickerSection: some View {
        VStack(spacing: 8) {
            if dateRange == 3 {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("From").font(.system(size: 10, weight: .bold)).foregroundColor(Theme.textMuted)
                        DatePicker("", selection: $startDate, displayedComponents: .date).labelsHidden().tint(Theme.primary)
                    }
                    Spacer()
                    VStack(alignment: .leading, spacing: 4) {
                        Text("To").font(.system(size: 10, weight: .bold)).foregroundColor(Theme.textMuted)
                        DatePicker("", selection: $endDate, displayedComponents: .date).labelsHidden().tint(Theme.primary)
                    }
                }.padding(12).background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                HStack {
                    Text(dateRange == 0 ? "Select Date" : dateRange == 1 ? "Select Month" : "Select Year")
                        .font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textPrimary)
                    Spacer()
                    DatePicker("", selection: $selectedDate, displayedComponents: .date).labelsHidden().tint(Theme.primary)
                }.padding(12).background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: 12))
            }
            Text(dateLabel).font(.system(size: 11, weight: .semibold)).foregroundColor(Theme.primary)
        }
    }

    private var documentSelector: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("INCLUDE IN REPORT").font(.system(size: 10, weight: .bold)).tracking(1).foregroundColor(Theme.textMuted)
            docToggle("Attendance Records", icon: "person.3.fill", color: Theme.success, isOn: $includeAttendance)
            docToggle("Incident Reports", icon: "exclamationmark.triangle.fill", color: Theme.danger, isOn: $includeIncidents)
            docToggle("RFI Requests", icon: "envelope.badge.fill", color: Theme.purple, isOn: $includeRFIs)
            docToggle("Daily Work Logs", icon: "doc.text.fill", color: Theme.primary, isOn: $includeWorkLogs)
        }
    }

    private func docToggle(_ label: String, icon: String, color: Color, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).font(.system(size: 14)).foregroundColor(color).frame(width: 24)
            Text(label).font(.system(size: 13, weight: .medium)).foregroundColor(Theme.textPrimary)
            Spacer()
            Toggle("", isOn: isOn).tint(Theme.primary).labelsHidden()
        }.padding(.horizontal, 12).padding(.vertical, 8).background(Theme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var previewCounts: some View {
        HStack(spacing: 10) {
            if includeAttendance { countBadge("\(filteredRecords.count)", "Attendance", Theme.success) }
            if includeIncidents { countBadge("\(filteredIncidents.count)", "Incidents", Theme.danger) }
            if includeRFIs { countBadge("\(filteredRFIs.count)", "RFIs", Theme.purple) }
            if includeWorkLogs { countBadge("\(filteredWorkLogs.count)", "Logs", Theme.primary) }
        }
    }

    private func countBadge(_ count: String, _ label: String, _ color: Color) -> some View {
        VStack(spacing: 2) {
            Text(count).font(.system(size: 16, weight: .bold)).foregroundColor(color)
            Text(label).font(.system(size: 9)).foregroundColor(Theme.textMuted)
        }.frame(maxWidth: .infinity).padding(8)
        .background(color.opacity(0.06)).clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var formatSelector: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("EXPORT FORMAT").font(.system(size: 10, weight: .bold)).tracking(1).foregroundColor(Theme.textMuted)
            HStack(spacing: 8) {
                ForEach(ExportFormat.allCases) { fmt in
                    Button { exportFormat = fmt } label: {
                        HStack(spacing: 6) {
                            Image(systemName: fmt.icon).font(.system(size: 13))
                            Text(fmt.rawValue).font(.system(size: 12, weight: .semibold))
                        }
                        .foregroundColor(exportFormat == fmt ? .white : Theme.textPrimary)
                        .padding(.horizontal, 14).padding(.vertical, 10)
                        .frame(maxWidth: .infinity)
                        .background(exportFormat == fmt ? Theme.primary : Theme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(exportFormat == fmt ? Theme.primary : Theme.border, lineWidth: 1))
                    }
                }
            }
            if exportFormat == .csv {
                Text("CSV files can be opened in Excel, Google Sheets, or Numbers").font(.system(size: 10)).foregroundColor(Theme.textMuted)
            } else if exportFormat == .docx {
                Text("Generates an HTML file that opens in Word, Pages, or any browser").font(.system(size: 10)).foregroundColor(Theme.textMuted)
            }
        }
    }

    private func fileName(_ prefix: String, _ p: Project) -> String {
        let period = ["Daily", "Monthly", "Yearly", "Custom"][dateRange]
        return "Nexbild_\(prefix)_\(period)_\(p.name.replacingOccurrences(of: " ", with: "_")).\(exportFormat.ext)"
    }

    private func exportCombined(p: Project) {
        let recs = includeAttendance ? filteredRecords : []
        let incs = includeIncidents ? filteredIncidents : []
        let rfis = includeRFIs ? filteredRFIs : []
        let logs = includeWorkLogs ? filteredWorkLogs : []
        let data: Data
        switch exportFormat {
        case .pdf:
            data = PDFGenerator.generateDailyWorkReport(company: company, project: p, date: selectedDate, records: recs, incidents: incs, rfis: rfis, workLogs: logs)
        case .csv:
            data = CSVGenerator.combined(company: company, project: p, records: recs, incidents: incs, rfis: rfis, workLogs: logs)
        case .docx:
            data = HTMLExportGenerator.combined(company: company, project: p, date: selectedDate, records: recs, incidents: incs, rfis: rfis, workLogs: logs)
        }
        shareFile(data: data, fileName: fileName("Report", p))
    }

    private func exportAttendance(p: Project) {
        let data: Data
        switch exportFormat {
        case .pdf: data = PDFGenerator.generate(company: company, project: p, records: filteredRecords)
        case .csv: data = CSVGenerator.attendance(company: company, project: p, records: filteredRecords)
        case .docx: data = HTMLExportGenerator.attendance(company: company, project: p, records: filteredRecords)
        }
        shareFile(data: data, fileName: fileName("Attendance", p))
    }

    private func exportIncidents(p: Project) {
        let data: Data
        switch exportFormat {
        case .pdf: data = PDFGenerator.generateIncidentReport(company: company, project: p, incidents: filteredIncidents)
        case .csv: data = CSVGenerator.incidents(company: company, project: p, incidents: filteredIncidents)
        case .docx: data = HTMLExportGenerator.incidents(company: company, project: p, incidents: filteredIncidents)
        }
        shareFile(data: data, fileName: fileName("Incidents", p))
    }

    private func exportRFIs(p: Project) {
        let data: Data
        switch exportFormat {
        case .pdf: data = PDFGenerator.generateRFIReport(company: company, project: p, rfis: filteredRFIs)
        case .csv: data = CSVGenerator.rfis(company: company, project: p, rfis: filteredRFIs)
        case .docx: data = HTMLExportGenerator.rfis(company: company, project: p, rfis: filteredRFIs)
        }
        shareFile(data: data, fileName: fileName("RFIs", p))
    }

    private var exportButtons: some View {
        VStack(spacing: 8) {
            PrimaryButton("\u{1F4E4} Export Combined Report (\(exportFormat.rawValue))") {
                guard let p = project else { return }
                exportCombined(p: p)
            }

            HStack(spacing: 8) {
                if includeAttendance && !filteredRecords.isEmpty {
                    SecondaryButton("Attendance Only") {
                        guard let p = project else { return }
                        exportAttendance(p: p)
                    }
                }
                if includeIncidents && !filteredIncidents.isEmpty {
                    SecondaryButton("Incidents Only") {
                        guard let p = project else { return }
                        exportIncidents(p: p)
                    }
                }
            }
            HStack(spacing: 8) {
                if includeRFIs && !filteredRFIs.isEmpty {
                    SecondaryButton("RFIs Only") {
                        guard let p = project else { return }
                        exportRFIs(p: p)
                    }
                }
            }
        }
    }
}

// MARK: - Daily Report
struct DailyReportView: View {
    let company: Company; let project: Project; let date: String; let records: [AttendanceRecord]
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    reportHeader
                    if records.isEmpty {
                        Text("No records").font(.system(size: 11)).foregroundColor(Theme.textMuted).padding(16)
                    } else { recordsTable }
                    PrimaryButton("\u{1F4E4} Share Report") {
                        let data = PDFGenerator.generate(company: company, project: project, records: records)
                        sharePDFFile(data: data, fileName: "Nexbild_Attendance_\(project.name.replacingOccurrences(of: " ", with: "_")).pdf")
                    }.padding(.horizontal, 16)
                }.padding(.vertical, 16)
            }.background(Theme.background)
            .navigationTitle("Daily Report").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Close") { dismiss() } } }
        }
    }

    private var reportHeader: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top) {
                if let d = company.logoData, let img = UIImage(data: d) {
                    Image(uiImage: img).resizable().scaledToFit().frame(width: 44, height: 44).clipShape(RoundedRectangle(cornerRadius: 6))
                } else {
                    RoundedRectangle(cornerRadius: 6).fill(Theme.primaryLight).frame(width: 44, height: 44).overlay(Text("\u{1F3E2}").font(.system(size: 18)))
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text(records.first?.snapshotCompanyName ?? company.name).font(.system(size: 13, weight: .bold)).foregroundColor(Theme.textPrimary)
                    Text(company.address).font(.system(size: 9)).foregroundColor(Theme.textSecondary)
                }
                Spacer()
            }.padding(12)
            Rectangle().fill(Theme.border).frame(height: 1)
            VStack(alignment: .leading, spacing: 2) {
                Text("Project: \(records.first?.snapshotProjectName ?? project.name)").font(.system(size: 11, weight: .bold)).foregroundColor(Theme.textPrimary)
                Text("Date: \(date)").font(.system(size: 9)).foregroundColor(Theme.textSecondary)
                let pm = records.first?.snapshotPMName ?? project.managerName
                if !pm.isEmpty { Text("PM: \(pm)").font(.system(size: 9)).foregroundColor(Theme.success) }
            }.frame(maxWidth: .infinity, alignment: .leading).padding(12)
            Text("DAILY ATTENDANCE REPORT").font(.system(size: 10, weight: .bold)).tracking(1).foregroundColor(Theme.textPrimary).padding(.bottom, 8)
        }.background(.white).clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1)).padding(.horizontal, 16)
    }

    private var recordsTable: some View {
        VStack(spacing: 0) {
            HStack {
                Text("#").frame(width: 22, alignment: .leading); Text("Employee").frame(maxWidth: .infinity, alignment: .leading)
                Text("In").frame(width: 50); Text("Out").frame(width: 50); Text("Hrs").frame(width: 32, alignment: .trailing)
            }.font(.system(size: 9, weight: .bold)).foregroundColor(.white)
            .padding(.horizontal, 8).padding(.vertical, 5).background(Color(hex: "0F172A"))
            ForEach(Array(records.enumerated()), id: \.element.id) { idx, rec in
                HStack {
                    Text("\(idx+1)").frame(width: 22, alignment: .leading)
                    Text(rec.employeeName).frame(maxWidth: .infinity, alignment: .leading).lineLimit(1)
                    Text(rec.inTimeFormatted).frame(width: 50)
                    Text(rec.outTimeFormatted ?? "\u{2014}").frame(width: 50)
                    Text(rec.hoursWorkedFormatted).frame(width: 32, alignment: .trailing)
                }.font(.system(size: 9)).foregroundColor(Theme.textPrimary)
                .padding(.horizontal, 8).padding(.vertical, 5)
                .background(idx % 2 == 0 ? Color.white : Theme.background)
            }
        }.clipShape(RoundedRectangle(cornerRadius: 6)).padding(.horizontal, 12).padding(.bottom, 12)
    }
}

// MARK: - Incident PDF View
struct IncidentPDFView: View {
    let company: Company; let project: Project; let incidents: [IncidentReport]
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Text("INCIDENT REPORTS (\(incidents.count))").font(.system(size: 10, weight: .bold)).tracking(1).foregroundColor(Theme.danger)
                    ForEach(incidents) { inc in
                        HStack(alignment: .top, spacing: 8) {
                            Circle().fill(inc.severity == "Critical" ? Theme.danger : Theme.primary).frame(width: 8, height: 8).padding(.top, 4)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(inc.type) \u{2014} \(inc.severity)").font(.system(size: 11, weight: .bold)).foregroundColor(Theme.textPrimary)
                                Text(inc.desc).font(.system(size: 10)).foregroundColor(Theme.textSecondary)
                                Text(inc.createdAt.formatted()).font(.system(size: 9)).foregroundColor(Theme.textMuted)
                            }
                        }.padding(12).background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    PrimaryButton("\u{1F4E4} Share Incident Report") {
                        let data = PDFGenerator.generateIncidentReport(company: company, project: project, incidents: incidents)
                        sharePDFFile(data: data, fileName: "Nexbild_Incidents_\(project.name.replacingOccurrences(of: " ", with: "_")).pdf")
                    }.padding(.horizontal, 16)
                }.padding(16)
            }.background(Theme.background)
            .navigationTitle("Incident Report").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Close") { dismiss() } } }
        }
    }
}

// MARK: - RFI PDF View
struct RFIPDFView: View {
    let company: Company; let project: Project; let rfis: [RFIRequest]
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    rfiHeader
                    ForEach(rfis) { rfi in rfiCard(rfi: rfi) }
                    PrimaryButton("\u{1F4E4} Share RFI Report") {
                        let data = PDFGenerator.generateRFIReport(company: company, project: project, rfis: rfis)
                        sharePDFFile(data: data, fileName: "Nexbild_RFI_\(project.name.replacingOccurrences(of: " ", with: "_")).pdf")
                    }
                }.padding(16)
            }.background(Theme.background)
            .navigationTitle("RFI Report").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Close") { dismiss() } } }
        }
    }

    private var rfiHeader: some View {
        VStack(spacing: 6) {
            HStack(alignment: .top) {
                if let d = company.logoData, let img = UIImage(data: d) {
                    Image(uiImage: img).resizable().scaledToFit().frame(width: 40, height: 40).clipShape(RoundedRectangle(cornerRadius: 6))
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text(company.name).font(.system(size: 13, weight: .bold)).foregroundColor(Theme.textPrimary)
                    Text("Project: \(project.name)").font(.system(size: 10)).foregroundColor(Theme.textSecondary)
                }; Spacer()
            }
            Text("REQUEST FOR INFORMATION (\(rfis.count))")
                .font(.system(size: 10, weight: .bold)).tracking(1).foregroundColor(Theme.purple)
        }.padding(14).background(.white).clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))
    }

    private func rfiCard(rfi: RFIRequest) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Circle().fill(rfi.status == "Open" ? Theme.purple : Theme.success).frame(width: 8, height: 8)
                Text(rfi.subject).font(.system(size: 13, weight: .bold)).foregroundColor(Theme.textPrimary)
                Spacer()
                Text(rfi.status).font(.system(size: 10, weight: .bold))
                    .foregroundColor(rfi.status == "Open" ? Theme.purple : Theme.success)
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(rfi.status == "Open" ? Theme.purple.opacity(0.1) : Theme.successLight)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            }
            HStack(spacing: 8) {
                Text(rfi.category).font(.system(size: 10, weight: .semibold)).foregroundColor(Theme.purple)
                    .padding(.horizontal, 6).padding(.vertical, 2).background(Theme.purple.opacity(0.08)).clipShape(RoundedRectangle(cornerRadius: 4))
                Text(rfi.priority).font(.system(size: 10, weight: .semibold))
                    .foregroundColor(rfi.priority == "Urgent" ? Theme.danger : Theme.textSecondary)
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background(rfi.priority == "Urgent" ? Theme.dangerLight : Theme.primaryLight).clipShape(RoundedRectangle(cornerRadius: 4))
            }
            Text(rfi.desc).font(.system(size: 11)).foregroundColor(Theme.textSecondary)
            if !rfi.requestedFrom.isEmpty {
                HStack(spacing: 4) {
                    Image(systemName: "person.fill").font(.system(size: 9))
                    Text("From: \(rfi.requestedFrom)").font(.system(size: 10))
                }.foregroundColor(Theme.textMuted)
            }
            Text(rfi.createdAt.formatted(date: .abbreviated, time: .shortened)).font(.system(size: 9)).foregroundColor(Theme.textMuted)
        }.padding(12).background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))
    }
}

// MARK: - Share Helper
