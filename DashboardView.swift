import SwiftUI
import SwiftData
import CoreLocation
import Combine

class WeatherService: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var temperature: String = "--"; @Published var condition: String = "☁️"; @Published var conditionText: String = "Loading..."; @Published var currentTime: String = ""
    private let locationManager = CLLocationManager(); private var timer: Timer?
    override init() { super.init(); locationManager.delegate = self; locationManager.desiredAccuracy = kCLLocationAccuracyKilometer }
    func start() { locationManager.requestWhenInUseAuthorization(); locationManager.startUpdatingLocation(); updateTime(); timer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in self?.updateTime() } }
    func stop() { locationManager.stopUpdatingLocation(); timer?.invalidate() }
    func locationManager(_ m: CLLocationManager, didUpdateLocations l: [CLLocation]) { guard let loc = l.last else { return }; locationManager.stopUpdatingLocation(); fetchWeather(lat: loc.coordinate.latitude, lon: loc.coordinate.longitude) }
    func locationManager(_ m: CLLocationManager, didFailWithError e: Error) { conditionText = "Unavailable" }
    private func fetchWeather(lat: Double, lon: Double) {
        guard let url = URL(string: "https://api.open-meteo.com/v1/forecast?latitude=\(lat)&longitude=\(lon)&current_weather=true&temperature_unit=fahrenheit") else { return }
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let data = data, let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any], let cw = json["current_weather"] as? [String: Any], let temp = cw["temperature"] as? Double, let code = cw["weathercode"] as? Int else { return }
            DispatchQueue.main.async { self?.temperature = "\(Int(temp))°F"; let (e, t) = Self.wInfo(code); self?.condition = e; self?.conditionText = t }
        }.resume()
    }
    private func updateTime() { currentTime = Date.now.formatted(date: .omitted, time: .shortened) }
    static func wInfo(_ c: Int) -> (String, String) { switch c { case 0: return ("☀️","Clear"); case 1...3: return ("⛅","Partly Cloudy"); case 45,48: return ("🌫️","Foggy"); case 51...55: return ("🌦️","Drizzle"); case 61...65: return ("🌧️","Rainy"); case 71...75: return ("🌨️","Snowy"); case 80...82: return ("🌧️","Showers"); case 95,96,99: return ("⛈️","Thunderstorm"); default: return ("☁️","Cloudy") } }
}

struct DashboardView: View {
    let company: Company; @Binding var activeProject: Project?
    @Environment(\.modelContext) private var modelContext
    @StateObject private var weather = WeatherService()
    @State private var showAttendance = false; @State private var showIncident = false; @State private var showRFI = false; @State private var showWorkLog = false
    @State private var showProjectPicker = false; @State private var showProjectTeam = false
    private var todayRecords: [AttendanceRecord] { guard let p = activeProject else { return [] }; let t = Calendar.current.startOfDay(for: .now); return p.attendanceRecords.filter { Calendar.current.isDate($0.date, inSameDayAs: t) } }
    private var presentCount: Int { todayRecords.count }; private var pendingCount: Int { (activeProject?.assignedEmployees.count ?? 0) - presentCount }
    private var totalHours: Double { todayRecords.compactMap { $0.hoursWorked }.reduce(0, +) }
    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            VStack(spacing: 0) {
                VStack(spacing: 8) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("NEXBILD ATTENDANCE").font(.system(size: 10, weight: .bold)).tracking(2).foregroundColor(Theme.primary)
                            Text(L.dashboard).font(.system(size: 22, weight: .bold)).foregroundColor(.white)
                        }; Spacer()
                        VStack(alignment: .trailing, spacing: 1) { Text(weather.condition).font(.system(size: 20)); Text(weather.temperature).font(.system(size: 12, weight: .bold)).foregroundColor(.white); Text(weather.conditionText).font(.system(size: 9)).foregroundColor(Theme.textMuted); Text(weather.currentTime).font(.system(size: 9)).foregroundColor(Theme.textMuted) }
                    }
                    // Project Switcher
                    Button { showProjectPicker = true } label: {
                        HStack(spacing: 6) { Image(systemName: "building.2.fill").font(.system(size: 11)); Text(activeProject?.name ?? L.selectProject).font(.system(size: 12, weight: .semibold)); Image(systemName: "chevron.down").font(.system(size: 9))
                            if let pm = activeProject, !pm.managerName.isEmpty { Spacer(); Image(systemName: "person.badge.shield.checkmark.fill").font(.system(size: 10)); Text(pm.managerName).font(.system(size: 10)) }
                        }.foregroundColor(.white).padding(.horizontal, 12).padding(.vertical, 8).background(Color.white.opacity(0.12)).clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }.padding(.horizontal, 20).padding(.vertical, 14).background(Color(hex: "0F172A"))
                ScrollView {
                    VStack(spacing: 12) {
                        HStack(spacing: 8) { EqualStatCard(value: "\(presentCount)", label: L.present, color: Theme.success); EqualStatCard(value: "\(pendingCount)", label: L.pending, color: Theme.primary); EqualStatCard(value: String(format: "%.1f", totalHours), label: L.hours, color: Theme.primary) }
                        if activeProject != nil {
                            // Project team info
                            HStack(spacing: 8) {
                                Image(systemName: "person.3.fill").font(.system(size: 13)).foregroundColor(Theme.primary)
                                Text("\(activeProject?.assignedEmployees.count ?? 0) \(L.workersOnProject)").font(.system(size: 12, weight: .medium)).foregroundColor(Theme.textSecondary)
                                Spacer()
                                Button { showProjectTeam = true } label: {
                                    Text(L.manageTeam).font(.system(size: 11, weight: .semibold)).foregroundColor(Theme.primary)
                                        .padding(.horizontal, 10).padding(.vertical, 5).background(Theme.primary.opacity(0.08)).clipShape(Capsule())
                                }
                            }.padding(12).background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: Theme.radiusMD, style: .continuous))
                            .shadow(color: Theme.shadowColor, radius: 4, y: 2)

                            VStack(spacing: 8) {
                                ActionBlock(icon: "📋", title: L.takeAttendance, color: Theme.primary) { showAttendance = true }
                                HStack(spacing: 8) {
                                    ActionBlock(icon: "⚠️", title: L.incidentReport, color: Theme.danger) { showIncident = true }
                                    ActionBlock(icon: "📨", title: L.newRFI, color: Theme.purple) { showRFI = true }
                                }
                                ActionBlock(icon: "📝", title: L.dailyWorkLog, color: Theme.primary) { showWorkLog = true }
                            }
                        }
                        if !todayRecords.isEmpty {
                            Text(L.todaysActivity).font(.system(size: 13, weight: .bold)).foregroundColor(Theme.textPrimary).frame(maxWidth: .infinity, alignment: .leading).padding(.top, 4)
                            ForEach(todayRecords) { rec in
                                HStack(spacing: 10) { EmployeeAvatar(name: rec.employeeName, status: rec.isCheckedOut ? .checkedOut : .present, size: 36)
                                    VStack(alignment: .leading, spacing: 1) { Text(rec.employeeName).font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textPrimary); Text("In: \(rec.inTimeFormatted)\(rec.outTimeFormatted.map { " · Out: \($0)" } ?? "")").font(.system(size: 10)).foregroundColor(Theme.textSecondary) }; Spacer()
                                    Text(rec.hoursWorkedFormatted + "h").font(.system(size: 11, weight: .bold)).foregroundColor(Theme.textPrimary)
                                }.padding(10).background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: Theme.radiusMD))
                            }
                        }
                    }.padding(16).padding(.bottom, 30)
                }
            }
        }
        .onAppear { weather.start() }.onDisappear { weather.stop() }
        .fullScreenCover(isPresented: $showAttendance) { if let p = activeProject { AttendanceFlowView(project: p, todayRecords: todayRecords) } }
        .sheet(isPresented: $showIncident) { if let p = activeProject { IncidentReportView(project: p) } }
        .sheet(isPresented: $showRFI) { if let p = activeProject { RFIFormView(project: p) } }
        .sheet(isPresented: $showWorkLog) { if let p = activeProject { DailyWorkLogFormView(company: company, project: p) } }
        .sheet(isPresented: $showProjectPicker) { ProjectPickerView(company: company, activeProject: $activeProject) }
        .sheet(isPresented: $showProjectTeam) { if let p = activeProject { ProjectEmployeeListView(project: p, company: company) } }
    }
}

// MARK: - Project Picker
struct ProjectPickerView: View {
    let company: Company; @Binding var activeProject: Project?
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 10) {
                    ForEach(company.projects) { project in
                        Button {
                            activeProject = project; dismiss()
                        } label: {
                            HStack(spacing: 12) {
                                ZStack { Circle().fill(activeProject?.persistentModelID == project.persistentModelID ? Theme.primary : Theme.primaryLight).frame(width: 40, height: 40); Image(systemName: "building.2.fill").font(.system(size: 16)).foregroundColor(activeProject?.persistentModelID == project.persistentModelID ? .white : Theme.textPrimary) }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(project.name).font(.system(size: 14, weight: .bold)).foregroundColor(Theme.textPrimary)
                                    Text(project.address).font(.system(size: 11)).foregroundColor(Theme.textSecondary)
                                    HStack(spacing: 8) { Text("\(project.assignedEmployees.count) workers").font(.system(size: 10)).foregroundColor(Theme.primary)
                                        if !project.managerName.isEmpty { Text("PM: \(project.managerName)").font(.system(size: 10)).foregroundColor(Theme.success) }
                                    }
                                }; Spacer()
                                if activeProject?.persistentModelID == project.persistentModelID { Image(systemName: "checkmark.circle.fill").font(.system(size: 20)).foregroundColor(Theme.primary) }
                            }.padding(14).background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL)).overlay(RoundedRectangle(cornerRadius: Theme.radiusXL).stroke(activeProject?.persistentModelID == project.persistentModelID ? Theme.primary : Theme.border, lineWidth: activeProject?.persistentModelID == project.persistentModelID ? 2 : 1))
                        }
                    }
                }.padding(16)
            }.background(Theme.background).navigationTitle(L.switchProject).navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Close") { dismiss() } } }
        }
    }
}
