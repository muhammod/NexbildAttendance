import UIKit
import SwiftUI

// MARK: - Export Format
enum ExportFormat: String, CaseIterable, Identifiable {
    case pdf = "PDF"
    case csv = "CSV"
    case docx = "Word (.html)"

    var id: String { rawValue }
    var icon: String {
        switch self { case .pdf: return "doc.richtext.fill"; case .csv: return "tablecells.fill"; case .docx: return "doc.fill" }
    }
    var ext: String {
        switch self { case .pdf: return "pdf"; case .csv: return "csv"; case .docx: return "html" }
    }
    var mime: String {
        switch self { case .pdf: return "application/pdf"; case .csv: return "text/csv"; case .docx: return "text/html" }
    }
}

// MARK: - CSV Generator
class CSVGenerator {

    // MARK: Attendance CSV
    static func attendance(company: Company, project: Project, records: [AttendanceRecord]) -> Data {
        let limit = company.regularHoursLimit
        var csv = "Nexbild Attendance Report\n"
        csv += "Company,\(esc(company.name))\n"
        csv += "Project,\(esc(project.name))\n"
        csv += "Address,\(esc(project.address))\n"
        csv += "PM,\(esc(project.managerName))\n"
        csv += "Generated,\(Date.now.formatted())\n\n"
        csv += "#,Employee,Trade,Badge ID,Date,Check In,Check Out,Regular Hrs,OT Hrs,Total Hrs,Notes\n"
        for (idx, rec) in records.enumerated() {
            let reg = rec.regularHours(limit: limit)
            let ot = rec.overtimeHours(limit: limit)
            let total = rec.hoursWorked ?? 0
            csv += "\(idx+1),\(esc(rec.employeeName)),\(esc(rec.employeeTrade)),"
            csv += "\(esc(rec.employee?.badgeID ?? "")),"
            csv += "\(rec.date.formatted(date: .abbreviated, time: .omitted)),"
            csv += "\(rec.inTimeFormatted),"
            csv += "\(rec.outTimeFormatted ?? "-"),"
            csv += "\(String(format: "%.1f", reg)),"
            csv += "\(ot > 0 ? String(format: "%.1f", ot) : "0.0"),"
            csv += "\(String(format: "%.1f", total)),"
            csv += "\(esc(rec.notes))\n"
        }
        let totalH = records.compactMap { $0.hoursWorked }.reduce(0, +)
        let totalReg = records.map { $0.regularHours(limit: limit) }.reduce(0, +)
        let totalOT = records.map { $0.overtimeHours(limit: limit) }.reduce(0, +)
        csv += "\nSummary\n"
        csv += "Total Workers,\(records.count)\n"
        csv += "Regular Hours,\(String(format: "%.1f", totalReg))\n"
        csv += "Overtime Hours,\(String(format: "%.1f", totalOT))\n"
        csv += "Total Hours,\(String(format: "%.1f", totalH))\n"
        return csv.data(using: .utf8) ?? Data()
    }

    // MARK: Incidents CSV
    static func incidents(company: Company, project: Project, incidents: [IncidentReport]) -> Data {
        var csv = "Nexbild Incident Report\n"
        csv += "Company,\(esc(company.name))\nProject,\(esc(project.name))\nGenerated,\(Date.now.formatted())\n\n"
        csv += "#,Type,Severity,Description,Witnesses,Date,Photos\n"
        for (idx, inc) in incidents.enumerated() {
            csv += "\(idx+1),\(esc(inc.type)),\(esc(inc.severity)),\(esc(inc.desc)),\(esc(inc.witnesses)),\(inc.createdAt.formatted(date: .abbreviated, time: .shortened)),\(inc.photoCount)\n"
        }
        csv += "\nTotal Incidents,\(incidents.count)\n"
        return csv.data(using: .utf8) ?? Data()
    }

    // MARK: RFIs CSV
    static func rfis(company: Company, project: Project, rfis: [RFIRequest]) -> Data {
        var csv = "Nexbild RFI Report\n"
        csv += "Company,\(esc(company.name))\nProject,\(esc(project.name))\nGenerated,\(Date.now.formatted())\n\n"
        csv += "#,Subject,Category,Priority,From,Status,Description,Date,Photos\n"
        for (idx, rfi) in rfis.enumerated() {
            csv += "\(idx+1),\(esc(rfi.subject)),\(esc(rfi.category)),\(esc(rfi.priority)),\(esc(rfi.requestedFrom)),\(esc(rfi.status)),\(esc(rfi.desc)),\(rfi.createdAt.formatted(date: .abbreviated, time: .omitted)),\(rfi.photoCount)\n"
        }
        csv += "\nTotal,\(rfis.count)\nOpen,\(rfis.filter { $0.status == "Open" }.count)\nClosed,\(rfis.filter { $0.status != "Open" }.count)\n"
        return csv.data(using: .utf8) ?? Data()
    }

    // MARK: Work Logs CSV
    static func workLogs(company: Company, project: Project, logs: [DailyWorkLog]) -> Data {
        var csv = "Nexbild Daily Work Log\n"
        csv += "Company,\(esc(company.name))\nProject,\(esc(project.name))\nGenerated,\(Date.now.formatted())\n\n"
        csv += "#,Date,Work Description,Weather,Delays/Issues,Safety Notes,Materials Used,Equipment Used,Visitors,Photos\n"
        for (idx, log) in logs.enumerated() {
            csv += "\(idx+1),\(log.date.formatted(date: .abbreviated, time: .omitted)),\(esc(log.workDescription)),\(esc(log.weatherCondition)),\(esc(log.delayNotes)),\(esc(log.safetyNotes)),\(esc(log.materialsUsed)),\(esc(log.equipmentUsed)),\(esc(log.visitorsOnSite)),\(log.photoCount)\n"
        }
        return csv.data(using: .utf8) ?? Data()
    }

    // MARK: Combined CSV
    static func combined(company: Company, project: Project, records: [AttendanceRecord],
                         incidents: [IncidentReport], rfis: [RFIRequest], workLogs: [DailyWorkLog]) -> Data {
        let limit = company.regularHoursLimit
        var csv = "Nexbild Combined Report\n"
        csv += "Company,\(esc(company.name))\nProject,\(esc(project.name))\nGenerated,\(Date.now.formatted())\n\n"

        if !records.isEmpty {
            csv += "=== ATTENDANCE ===\n"
            csv += "#,Employee,Trade,Check In,Check Out,Regular Hrs,OT Hrs,Total Hrs\n"
            for (idx, rec) in records.enumerated() {
                csv += "\(idx+1),\(esc(rec.employeeName)),\(esc(rec.employeeTrade)),\(rec.inTimeFormatted),\(rec.outTimeFormatted ?? "-"),\(String(format: "%.1f", rec.regularHours(limit: limit))),\(String(format: "%.1f", rec.overtimeHours(limit: limit))),\(rec.hoursWorkedFormatted)\n"
            }
            csv += "\n"
        }
        if !incidents.isEmpty {
            csv += "=== INCIDENTS ===\n#,Type,Severity,Description,Witnesses,Date\n"
            for (idx, inc) in incidents.enumerated() {
                csv += "\(idx+1),\(esc(inc.type)),\(esc(inc.severity)),\(esc(inc.desc)),\(esc(inc.witnesses)),\(inc.createdAt.formatted(date: .abbreviated, time: .shortened))\n"
            }
            csv += "\n"
        }
        if !rfis.isEmpty {
            csv += "=== RFIs ===\n#,Subject,Category,Priority,From,Status,Date\n"
            for (idx, rfi) in rfis.enumerated() {
                csv += "\(idx+1),\(esc(rfi.subject)),\(esc(rfi.category)),\(esc(rfi.priority)),\(esc(rfi.requestedFrom)),\(esc(rfi.status)),\(rfi.createdAt.formatted(date: .abbreviated, time: .omitted))\n"
            }
            csv += "\n"
        }
        if !workLogs.isEmpty {
            csv += "=== WORK LOGS ===\n#,Date,Work Description,Weather,Delays,Safety,Materials,Equipment,Visitors\n"
            for (idx, log) in workLogs.enumerated() {
                csv += "\(idx+1),\(log.date.formatted(date: .abbreviated, time: .omitted)),\(esc(log.workDescription)),\(esc(log.weatherCondition)),\(esc(log.delayNotes)),\(esc(log.safetyNotes)),\(esc(log.materialsUsed)),\(esc(log.equipmentUsed)),\(esc(log.visitorsOnSite))\n"
            }
        }
        return csv.data(using: .utf8) ?? Data()
    }

    private static func esc(_ s: String) -> String {
        let t = s.replacingOccurrences(of: "\n", with: " ")
        return t.contains(",") || t.contains("\"") ? "\"\(t.replacingOccurrences(of: "\"", with: "\"\""))\"" : t
    }
}

// MARK: - HTML (Word-compatible) Generator
class HTMLExportGenerator {
    private static let style = """
    <style>
    body{font-family:-apple-system,Helvetica,Arial,sans-serif;font-size:11px;color:#1e293b;margin:40px}
    h1{font-size:18px;color:#0F172A;margin-bottom:2px} h2{font-size:14px;color:#0ea5e9;margin-top:24px;border-bottom:2px solid #0ea5e9;padding-bottom:4px}
    .meta{color:#64748b;font-size:10px} .badge{display:inline-block;padding:2px 8px;border-radius:4px;font-size:9px;font-weight:bold}
    .open{background:#f3e8ff;color:#8b5cf6} .closed{background:#d1fae5;color:#059669} .urgent{background:#fee2e2;color:#ef4444}
    table{width:100%;border-collapse:collapse;margin:8px 0} th{background:#0F172A;color:white;padding:6px 8px;font-size:9px;text-align:left}
    td{padding:5px 8px;font-size:10px;border-bottom:1px solid #e2e8f0} tr:nth-child(even){background:#f8fafc}
    .section{page-break-inside:avoid} .footer{margin-top:30px;padding-top:8px;border-top:1px solid #cbd5e1;font-size:9px;color:#94a3b8}
    .ot{color:#ef4444;font-weight:bold} .stat{display:inline-block;margin-right:16px;text-align:center}
    .stat-val{font-size:20px;font-weight:bold;color:#0ea5e9} .stat-label{font-size:9px;color:#64748b}
    </style>
    """

    // MARK: Attendance HTML
    static func attendance(company: Company, project: Project, records: [AttendanceRecord]) -> Data {
        let limit = company.regularHoursLimit
        let totalH = records.compactMap { $0.hoursWorked }.reduce(0, +)
        let totalReg = records.map { $0.regularHours(limit: limit) }.reduce(0, +)
        let totalOT = records.map { $0.overtimeHours(limit: limit) }.reduce(0, +)
        var html = "<html><head>\(style)</head><body>"
        html += header(company: company, project: project)
        html += "<h2>DAILY ATTENDANCE REPORT</h2>"
        html += "<div class='meta'>\(Date.now.formatted(date: .complete, time: .omitted))</div>"
        html += "<div style='margin:12px 0'><span class='stat'><div class='stat-val'>\(records.count)</div><div class='stat-label'>Workers</div></span>"
        html += "<span class='stat'><div class='stat-val'>\(String(format: "%.1f", totalReg))</div><div class='stat-label'>Reg Hours</div></span>"
        html += "<span class='stat'><div class='stat-val' style='color:#ef4444'>\(String(format: "%.1f", totalOT))</div><div class='stat-label'>OT Hours</div></span>"
        html += "<span class='stat'><div class='stat-val'>\(String(format: "%.1f", totalH))</div><div class='stat-label'>Total</div></span></div>"
        html += "<table><tr><th>#</th><th>Employee</th><th>Trade</th><th>Check In</th><th>Check Out</th><th>Reg</th><th>OT</th><th>Total</th><th>Notes</th></tr>"
        for (idx, rec) in records.enumerated() {
            let ot = rec.overtimeHours(limit: limit)
            html += "<tr><td>\(idx+1)</td><td><b>\(h(rec.employeeName))</b></td><td>\(h(rec.employeeTrade))</td>"
            html += "<td>\(rec.inTimeFormatted)</td><td>\(rec.outTimeFormatted ?? "—")</td>"
            html += "<td>\(String(format: "%.1f", rec.regularHours(limit: limit)))</td>"
            html += "<td\(ot > 0 ? " class='ot'" : "")>\(ot > 0 ? String(format: "%.1f", ot) : "—")</td>"
            html += "<td><b>\(rec.hoursWorkedFormatted)</b></td><td>\(h(rec.notes))</td></tr>"
        }
        html += "</table>"
        html += footer()
        html += "</body></html>"
        return html.data(using: .utf8) ?? Data()
    }

    // MARK: Incidents HTML
    static func incidents(company: Company, project: Project, incidents: [IncidentReport]) -> Data {
        var html = "<html><head>\(style)</head><body>"
        html += header(company: company, project: project)
        html += "<h2 style='color:#ef4444;border-color:#ef4444'>INCIDENT REPORTS (\(incidents.count))</h2>"
        for (idx, inc) in incidents.enumerated() {
            let sevColor = inc.severity == "Critical" ? "#ef4444" : inc.severity == "Serious" ? "#f59e0b" : "#64748b"
            html += "<div class='section' style='margin:12px 0;padding:10px;border-left:4px solid \(sevColor);background:#f8fafc;border-radius:4px'>"
            html += "<b>Incident #\(idx+1): \(h(inc.type))</b> — <span style='color:\(sevColor);font-weight:bold'>\(h(inc.severity))</span><br>"
            html += "<div class='meta'>\(inc.createdAt.formatted(date: .abbreviated, time: .shortened))</div>"
            html += "<p>\(h(inc.desc))</p>"
            if !inc.witnesses.isEmpty { html += "<div class='meta'>Witnesses: \(h(inc.witnesses))</div>" }
            html += "</div>"
        }
        html += footer(); html += "</body></html>"
        return html.data(using: .utf8) ?? Data()
    }

    // MARK: RFIs HTML
    static func rfis(company: Company, project: Project, rfis: [RFIRequest]) -> Data {
        var html = "<html><head>\(style)</head><body>"
        html += header(company: company, project: project)
        html += "<h2 style='color:#8b5cf6;border-color:#8b5cf6'>REQUEST FOR INFORMATION (\(rfis.count))</h2>"
        html += "<table><tr><th>#</th><th>Subject</th><th>Category</th><th>Priority</th><th>From</th><th>Status</th><th>Date</th></tr>"
        for (idx, rfi) in rfis.enumerated() {
            let statusClass = rfi.status == "Open" ? "open" : "closed"
            let priClass = rfi.priority == "Urgent" ? " class='urgent'" : ""
            html += "<tr><td>\(idx+1)</td><td><b>\(h(rfi.subject))</b></td><td>\(h(rfi.category))</td>"
            html += "<td\(priClass)>\(h(rfi.priority))</td><td>\(h(rfi.requestedFrom))</td>"
            html += "<td><span class='badge \(statusClass)'>\(rfi.status)</span></td>"
            html += "<td>\(rfi.createdAt.formatted(date: .abbreviated, time: .omitted))</td></tr>"
            if !rfi.desc.isEmpty { html += "<tr><td></td><td colspan='6' class='meta'>\(h(rfi.desc))</td></tr>" }
        }
        html += "</table>"
        html += "<div style='margin-top:12px'><b>Total:</b> \(rfis.count) | <b>Open:</b> \(rfis.filter { $0.status == "Open" }.count) | <b>Closed:</b> \(rfis.filter { $0.status != "Open" }.count)</div>"
        html += footer(); html += "</body></html>"
        return html.data(using: .utf8) ?? Data()
    }

    // MARK: Combined HTML
    static func combined(company: Company, project: Project, date: Date,
                         records: [AttendanceRecord], incidents: [IncidentReport],
                         rfis: [RFIRequest], workLogs: [DailyWorkLog]) -> Data {
        let limit = company.regularHoursLimit
        var html = "<html><head>\(style)</head><body>"
        html += header(company: company, project: project)
        html += "<h1 style='text-align:center;color:#0ea5e9'>DAILY WORK REPORT</h1>"
        html += "<div class='meta' style='text-align:center'>\(date.formatted(date: .complete, time: .omitted))</div>"

        if !records.isEmpty {
            html += "<h2>ATTENDANCE (\(records.count) workers)</h2>"
            html += "<table><tr><th>#</th><th>Employee</th><th>Trade</th><th>In</th><th>Out</th><th>Reg</th><th>OT</th><th>Total</th></tr>"
            for (idx, rec) in records.enumerated() {
                let ot = rec.overtimeHours(limit: limit)
                html += "<tr><td>\(idx+1)</td><td><b>\(h(rec.employeeName))</b></td><td>\(h(rec.employeeTrade))</td>"
                html += "<td>\(rec.inTimeFormatted)</td><td>\(rec.outTimeFormatted ?? "-")</td>"
                html += "<td>\(String(format: "%.1f", rec.regularHours(limit: limit)))</td>"
                html += "<td\(ot > 0 ? " class='ot'" : "")>\(ot > 0 ? String(format: "%.1f", ot) : "-")</td>"
                html += "<td><b>\(rec.hoursWorkedFormatted)</b></td></tr>"
            }
            html += "</table>"
        }
        if !workLogs.isEmpty {
            html += "<h2>DAILY WORK LOG</h2>"
            for log in workLogs {
                let fields: [(String, String)] = [("Work Performed", log.workDescription), ("Weather", log.weatherCondition), ("Delays/Issues", log.delayNotes), ("Safety Notes", log.safetyNotes), ("Materials", log.materialsUsed), ("Equipment", log.equipmentUsed), ("Visitors", log.visitorsOnSite)]
                for (label, value) in fields where !value.isEmpty { html += "<p><b>\(label):</b> \(h(value))</p>" }
            }
        }
        if !incidents.isEmpty {
            html += "<h2 style='color:#ef4444;border-color:#ef4444'>INCIDENTS (\(incidents.count))</h2>"
            for (idx, inc) in incidents.enumerated() { html += "<p><b>\(idx+1). \(h(inc.type)) — \(h(inc.severity)):</b> \(h(inc.desc))</p>" }
        }
        if !rfis.isEmpty {
            html += "<h2 style='color:#8b5cf6;border-color:#8b5cf6'>RFIs (\(rfis.count))</h2>"
            html += "<table><tr><th>#</th><th>Subject</th><th>Category</th><th>Priority</th><th>Status</th></tr>"
            for (idx, rfi) in rfis.enumerated() {
                html += "<tr><td>\(idx+1)</td><td>\(h(rfi.subject))</td><td>\(h(rfi.category))</td><td>\(h(rfi.priority))</td><td>\(rfi.status)</td></tr>"
            }
            html += "</table>"
        }
        html += footer(); html += "</body></html>"
        return html.data(using: .utf8) ?? Data()
    }

    // MARK: Helpers
    private static func header(company: Company, project: Project) -> String {
        var s = "<h1>\(h(company.name))</h1>"
        s += "<div class='meta'>\(h(company.address)) · \(h(company.phone)) · \(h(company.email))</div>"
        s += "<div style='margin-top:8px'><b>Project:</b> \(h(project.name)) · \(h(project.address))</div>"
        if !project.managerName.isEmpty { s += "<div class='meta'>PM: \(h(project.managerName))</div>" }
        return s
    }
    private static func footer() -> String {
        "<div class='footer'>Generated by Nexbild Attendance · \(Date.now.formatted())</div>"
    }
    private static func h(_ s: String) -> String {
        s.replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "<", with: "&lt;").replacingOccurrences(of: ">", with: "&gt;")
    }
}

// MARK: - Share helper for any file type
func shareFile(data: Data, fileName: String) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
    try? data.write(to: url)
    let vc = UIActivityViewController(activityItems: [url], applicationActivities: nil)
    if let ws = UIApplication.shared.connectedScenes.first as? UIWindowScene,
       let root = ws.windows.first?.rootViewController {
        var top = root; while let p = top.presentedViewController { top = p }
        vc.popoverPresentationController?.sourceView = top.view
        vc.popoverPresentationController?.sourceRect = CGRect(x: top.view.bounds.midX, y: top.view.bounds.midY, width: 0, height: 0)
        top.present(vc, animated: true)
    }
}
