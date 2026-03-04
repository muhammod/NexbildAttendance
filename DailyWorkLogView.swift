import SwiftUI
import SwiftData
import AVFoundation
import PhotosUI

// MARK: - Daily Work Log Form
struct DailyWorkLogFormView: View {
    let company: Company
    let project: Project
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var workDescription = ""
    @State private var weatherCondition = "Clear"
    @State private var delayNotes = ""
    @State private var safetyNotes = ""
    @State private var materialsUsed = ""
    @State private var equipmentUsed = ""
    @State private var visitorsOnSite = ""
    @State private var capturedPhotos: [UIImage] = []
    @State private var showCamera = false
    @State private var showLibrary = false
    @State private var newPhoto: UIImage?
    @State private var selectedPhotoItem: PhotosPickerItem?

    let weatherOptions = ["Clear", "Cloudy", "Rain", "Snow", "Windy", "Hot", "Cold", "Fog"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    headerCard
                    photoSection
                    workSection
                    weatherSection
                    delaysSection
                    safetySection
                    materialsSection
                    equipmentSection
                    visitorsSection
                    saveButton
                }.padding(20)
            }
            .background(Theme.background)
            .navigationTitle("Daily Work Log")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() } }
            }
            .fullScreenCover(isPresented: $showCamera) {
                WorkLogCameraWrapper(capturedImage: $newPhoto).ignoresSafeArea()
            }
            .sheet(isPresented: $showLibrary) {
                WorkLogLibraryPicker(image: $newPhoto)
            }
            .onChange(of: newPhoto) { _, img in
                if let img { capturedPhotos.append(img); newPhoto = nil }
            }
            .onChange(of: selectedPhotoItem) { _, item in
                Task {
                    if let d = try? await item?.loadTransferable(type: Data.self),
                       let img = UIImage(data: d) {
                        capturedPhotos.append(img)
                    }
                    selectedPhotoItem = nil
                }
            }
        }
    }

    private var headerCard: some View {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: "doc.text.fill").font(.system(size: 20)).foregroundColor(Theme.primary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(project.name).font(.system(size: 14, weight: .bold)).foregroundColor(Theme.textPrimary)
                    Text(Date.now.formatted(date: .complete, time: .omitted))
                        .font(.system(size: 11)).foregroundColor(Theme.textSecondary)
                }
                Spacer()
                if !project.managerName.isEmpty {
                    VStack(alignment: .trailing, spacing: 1) {
                        Text("PM").font(.system(size: 9, weight: .bold)).foregroundColor(Theme.textMuted)
                        Text(project.managerName).font(.system(size: 11, weight: .semibold)).foregroundColor(Theme.textPrimary)
                    }
                }
            }
        }
        .padding(14).background(Theme.primary.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL))
        .overlay(RoundedRectangle(cornerRadius: Theme.radiusXL).stroke(Theme.primary.opacity(0.2), lineWidth: 1))
    }

    // MARK: - Photo Section (unlimited)
    private var photoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 5) {
                Image(systemName: "camera.fill").font(.system(size: 11)).foregroundColor(Theme.primary)
                Text("Site Photos (\(capturedPhotos.count))").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textSecondary)
                Spacer()
            }
            if !capturedPhotos.isEmpty { photoGrid }
            captureButtons
        }
    }

    private var photoGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
            ForEach(Array(capturedPhotos.enumerated()), id: \.offset) { idx, img in
                ZStack(alignment: .topTrailing) {
                    Image(uiImage: img).resizable().scaledToFill()
                        .frame(height: 80).clipShape(RoundedRectangle(cornerRadius: 8))
                    Button { capturedPhotos.remove(at: idx) } label: {
                        Image(systemName: "xmark.circle.fill").font(.system(size: 18))
                            .foregroundColor(.white).shadow(radius: 2)
                    }.offset(x: 4, y: -4)
                }
            }
        }
    }

    private var captureButtons: some View {
        HStack(spacing: 8) {
            Button { openCamera() } label: {
                HStack(spacing: 6) {
                    Image(systemName: "camera.fill").font(.system(size: 13))
                    Text("Take Photo").font(.system(size: 12, weight: .semibold))
                }
                .foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 10)
                .background(Theme.primary).clipShape(RoundedRectangle(cornerRadius: 10))
            }
            PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                HStack(spacing: 6) {
                    Image(systemName: "photo.fill").font(.system(size: 13))
                    Text("Library").font(.system(size: 12, weight: .semibold))
                }
                .foregroundColor(Theme.textPrimary).frame(maxWidth: .infinity).padding(.vertical, 10)
                .background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border, lineWidth: 1))
            }
        }
    }

    private var workSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel("Work Performed Today *", icon: "hammer.fill")
            TextEditor(text: $workDescription)
                .font(.system(size: 13)).foregroundColor(Theme.textPrimary)
                .frame(minHeight: 100).padding(10).background(Theme.background)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))
        }
    }

    private var weatherSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel("Weather Conditions", icon: "cloud.sun.fill")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 75), spacing: 6)], spacing: 6) {
                ForEach(weatherOptions, id: \.self) { w in
                    Button { weatherCondition = w } label: {
                        Text(w).font(.system(size: 11, weight: .medium))
                            .foregroundColor(weatherCondition == w ? Theme.primary : Theme.textSecondary)
                            .padding(.horizontal, 10).padding(.vertical, 6).frame(maxWidth: .infinity)
                            .background(weatherCondition == w ? Theme.primary.opacity(0.12) : .white)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(weatherCondition == w ? Theme.primary : Theme.border, lineWidth: 1))
                    }
                }
            }
        }
    }

    private var delaysSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel("Delays / Issues", icon: "clock.badge.exclamationmark.fill")
            TextEditor(text: $delayNotes)
                .font(.system(size: 13)).foregroundColor(Theme.textPrimary)
                .frame(minHeight: 60).padding(10).background(Theme.background)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))
        }
    }

    private var safetySection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel("Safety Notes", icon: "shield.checkered")
            TextEditor(text: $safetyNotes)
                .font(.system(size: 13)).foregroundColor(Theme.textPrimary)
                .frame(minHeight: 60).padding(10).background(Theme.background)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))
        }
    }

    private var materialsSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel("Materials Used", icon: "shippingbox.fill")
            TextEditor(text: $materialsUsed)
                .font(.system(size: 13)).foregroundColor(Theme.textPrimary)
                .frame(minHeight: 50).padding(10).background(Theme.background)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))
        }
    }

    private var equipmentSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel("Equipment Used", icon: "wrench.and.screwdriver.fill")
            TextEditor(text: $equipmentUsed)
                .font(.system(size: 13)).foregroundColor(Theme.textPrimary)
                .frame(minHeight: 50).padding(10).background(Theme.background)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))
        }
    }

    private var visitorsSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel("Visitors on Site", icon: "person.2.fill")
            TextEditor(text: $visitorsOnSite)
                .font(.system(size: 13)).foregroundColor(Theme.textPrimary)
                .frame(minHeight: 50).padding(10).background(Theme.background)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))
        }
    }

    private var saveButton: some View {
        PrimaryButton("Save Work Log", isDisabled: workDescription.trimmed.isEmpty) {
            let log = DailyWorkLog(project: project)
            log.workDescription = workDescription.trimmed
            log.weatherCondition = weatherCondition
            log.delayNotes = delayNotes.trimmed
            log.safetyNotes = safetyNotes.trimmed
            log.materialsUsed = materialsUsed.trimmed
            log.equipmentUsed = equipmentUsed.trimmed
            log.visitorsOnSite = visitorsOnSite.trimmed
            for img in capturedPhotos {
                if let data = img.jpegData(compressionQuality: 0.7) {
                    let photo = WorkLogPhoto(imageData: data)
                    log.photoEntries.append(photo)
                    modelContext.insert(photo)
                }
            }
            project.dailyWorkLogs.append(log)
            modelContext.insert(log)
            try? modelContext.save()
            dismiss()
        }
    }

    private func sectionLabel(_ text: String, icon: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon).font(.system(size: 11)).foregroundColor(Theme.primary)
            Text(text).font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textSecondary)
        }
    }

    private func openCamera() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else { showLibrary = true; return }
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized: showCamera = true
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async { if granted { showCamera = true } else { showLibrary = true } }
            }
        default: showLibrary = true
        }
    }
}

// MARK: - Camera Wrapper for Work Log
struct WorkLogCameraWrapper: UIViewControllerRepresentable {
    @Binding var capturedImage: UIImage?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> WorkLogCameraHostVC {
        let vc = WorkLogCameraHostVC()
        vc.onImage = { img in capturedImage = img; dismiss() }
        vc.onCancel = { dismiss() }
        return vc
    }
    func updateUIViewController(_ vc: WorkLogCameraHostVC, context: Context) {}
}

class WorkLogCameraHostVC: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    var onImage: ((UIImage) -> Void)?
    var onCancel: (() -> Void)?
    private var didPresent = false
    private var isPickerActive = false

    override func viewDidLoad() { super.viewDidLoad(); view.backgroundColor = .black }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !didPresent, !isPickerActive else { return }
        didPresent = true
        isPickerActive = true

        guard UIImagePickerController.isSourceTypeAvailable(.camera) else { onCancel?(); return }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            guard let self = self, self.presentedViewController == nil else { return }
            let picker = UIImagePickerController()
            picker.sourceType = .camera
            picker.delegate = self
            picker.modalPresentationStyle = .fullScreen
            self.present(picker, animated: true)
        }
    }

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        isPickerActive = false
        picker.dismiss(animated: true) { [weak self] in
            if let img = info[.originalImage] as? UIImage { self?.onImage?(img) }
            else { self?.onCancel?() }
        }
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        isPickerActive = false
        picker.dismiss(animated: true) { [weak self] in self?.onCancel?() }
    }
}

// MARK: - Library Picker for Work Log
struct WorkLogLibraryPicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let p = UIImagePickerController()
        p.sourceType = .photoLibrary; p.delegate = context.coordinator; return p
    }
    func updateUIViewController(_ vc: UIImagePickerController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: WorkLogLibraryPicker
        init(_ p: WorkLogLibraryPicker) { parent = p }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let img = info[.originalImage] as? UIImage { parent.image = img }
            parent.dismiss()
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { parent.dismiss() }
    }
}

// MARK: - Combined Daily Report Export
struct DailyReportExportView: View {
    let company: Company
    let project: Project
    @Environment(\.dismiss) private var dismiss
    @State private var selectedDate = Date()

    private var attendance: [AttendanceRecord] {
        project.attendanceRecords.filter { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }
    }
    private var incidents: [IncidentReport] {
        project.incidentReports.filter { Calendar.current.isDate($0.createdAt, inSameDayAs: selectedDate) }
    }
    private var rfis: [RFIRequest] {
        project.rfiRequests.filter { Calendar.current.isDate($0.createdAt, inSameDayAs: selectedDate) }
    }
    private var workLogs: [DailyWorkLog] {
        project.dailyWorkLogs.filter { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    datePickerCard
                    summaryCards
                    attendanceSection
                    workLogSection
                    incidentSection
                    rfiSection
                    exportButton
                }.padding(16)
            }
            .background(Theme.background)
            .navigationTitle("Daily Report").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Close") { dismiss() } } }
        }
    }

    private var datePickerCard: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "calendar.circle.fill").font(.system(size: 22)).foregroundColor(Theme.success)
                Text("Select Report Date").font(.system(size: 14, weight: .bold)).foregroundColor(Theme.textPrimary)
                Spacer()
            }
            DatePicker("", selection: $selectedDate, displayedComponents: .date)
                .datePickerStyle(.compact).tint(Theme.success)
        }
        .padding(14).background(Theme.success.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL))
    }

    private var summaryCards: some View {
        VStack(spacing: 6) {
            Text(selectedDate.formatted(date: .complete, time: .omitted))
                .font(.system(size: 13, weight: .bold)).foregroundColor(Theme.textPrimary)
            Text(project.name).font(.system(size: 11)).foregroundColor(Theme.textSecondary)
            HStack(spacing: 12) {
                miniStat("Workers", "\(attendance.count)", Theme.primary)
                miniStat("Incidents", "\(incidents.count)", Theme.danger)
                miniStat("RFIs", "\(rfis.count)", Theme.purple)
                miniStat("Work Logs", "\(workLogs.count)", Theme.primary)
            }.padding(.top, 4)
        }
        .padding(14).background(Theme.surface)
        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL))
        .overlay(RoundedRectangle(cornerRadius: Theme.radiusXL).stroke(Theme.border, lineWidth: 1))
    }

    private func miniStat(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.system(size: 18, weight: .bold)).foregroundColor(color)
            Text(label).font(.system(size: 9)).foregroundColor(Theme.textMuted)
        }.frame(maxWidth: .infinity)
    }

    private var attendanceSection: some View {
        Group {
            if !attendance.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("ATTENDANCE (\(attendance.count))").font(.system(size: 10, weight: .bold)).tracking(1).foregroundColor(Theme.success)
                    ForEach(attendance) { rec in
                        HStack(spacing: 8) {
                            EmployeeAvatar(name: rec.employeeName, status: rec.isCheckedOut ? .checkedOut : .present, size: 28)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(rec.employeeName).font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textPrimary)
                                Text(rec.employeeTrade).font(.system(size: 10)).foregroundColor(Theme.textSecondary)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 1) {
                                Text("\(rec.inTimeFormatted) \u{2192} \(rec.outTimeFormatted ?? "\u{2014}")")
                                    .font(.system(size: 10)).foregroundColor(Theme.textSecondary)
                                Text("\(rec.hoursWorkedFormatted)h").font(.system(size: 11, weight: .bold)).foregroundColor(Theme.textPrimary)
                            }
                        }.padding(8).background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
        }
    }

    private var workLogSection: some View {
        Group {
            if !workLogs.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("WORK LOG").font(.system(size: 10, weight: .bold)).tracking(1).foregroundColor(Theme.primary)
                    ForEach(workLogs) { log in
                        VStack(alignment: .leading, spacing: 6) {
                            logRow("Work Performed", log.workDescription)
                            logRow("Weather", log.weatherCondition)
                            if !log.delayNotes.isEmpty { logRow("Delays", log.delayNotes) }
                            if !log.safetyNotes.isEmpty { logRow("Safety", log.safetyNotes) }
                            if !log.materialsUsed.isEmpty { logRow("Materials", log.materialsUsed) }
                            if !log.equipmentUsed.isEmpty { logRow("Equipment", log.equipmentUsed) }
                            if !log.visitorsOnSite.isEmpty { logRow("Visitors", log.visitorsOnSite) }
                            if log.photoCount > 0 {
                                Text("Photos (\(log.photoCount))").font(.system(size: 9, weight: .bold)).foregroundColor(Theme.primary)
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 6) {
                                        ForEach(Array(log.photos.enumerated()), id: \.offset) { _, data in
                                            if let img = UIImage(data: data) {
                                                Image(uiImage: img).resizable().scaledToFill()
                                                    .frame(width: 70, height: 70).clipShape(RoundedRectangle(cornerRadius: 6))
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        .padding(10).background(Theme.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border, lineWidth: 1))
                    }
                }
            }
        }
    }

    private func logRow(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.system(size: 9, weight: .bold)).foregroundColor(Theme.primary)
            Text(value).font(.system(size: 11)).foregroundColor(Theme.textPrimary)
        }
    }

    private var incidentSection: some View {
        Group {
            if !incidents.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("INCIDENTS (\(incidents.count))").font(.system(size: 10, weight: .bold)).tracking(1).foregroundColor(Theme.danger)
                    ForEach(incidents) { inc in
                        HStack(alignment: .top, spacing: 8) {
                            Circle().fill(inc.severity == "Critical" ? Theme.danger : Theme.primary).frame(width: 8, height: 8).padding(.top, 4)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(inc.type) \u{2014} \(inc.severity)").font(.system(size: 11, weight: .bold)).foregroundColor(Theme.textPrimary)
                                Text(inc.desc).font(.system(size: 10)).foregroundColor(Theme.textSecondary)
                            }
                        }.padding(8).background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
        }
    }

    private var rfiSection: some View {
        Group {
            if !rfis.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("RFIs (\(rfis.count))").font(.system(size: 10, weight: .bold)).tracking(1).foregroundColor(Theme.purple)
                    ForEach(rfis) { rfi in
                        HStack(spacing: 8) {
                            Circle().fill(rfi.status == "Open" ? Theme.purple : Theme.success).frame(width: 8, height: 8)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(rfi.subject).font(.system(size: 11, weight: .bold)).foregroundColor(Theme.textPrimary)
                                Text("\(rfi.category) \u{00B7} \(rfi.priority)").font(.system(size: 10)).foregroundColor(Theme.textSecondary)
                            }
                            Spacer()
                            Text(rfi.status).font(.system(size: 10, weight: .bold))
                                .foregroundColor(rfi.status == "Open" ? Theme.purple : Theme.success)
                        }.padding(8).background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
        }
    }

    private var exportButton: some View {
        PrimaryButton("\u{1F4E4} Export Full Daily Report") {
            let data = PDFGenerator.generateDailyWorkReport(
                company: company, project: project, date: selectedDate,
                records: attendance, incidents: incidents, rfis: rfis, workLogs: workLogs
            )
            sharePDFFile(data: data, fileName: "Nexbild_DailyReport_\(selectedDate.formatted(date: .numeric, time: .omitted).replacingOccurrences(of: "/", with: "-")).pdf")
        }
    }
}
