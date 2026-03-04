import SwiftUI
import SwiftData
import AVFoundation
import CoreLocation
import Combine
import MapKit

// MARK: - Geo-Fence Service
class GeoFenceService: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var currentLocation: CLLocation?
    @Published var distanceToSite: Double?
    @Published var isWithinFence: Bool = false
    @Published var locationStatus: String = "Locating..."
    private let locationManager = CLLocationManager()
    var projectLocation: CLLocation?
    var fenceRadius: Double = 150

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
    }

    func startTracking(projectAddress: String) {
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
        geocodeAddress(projectAddress)
    }

    func stopTracking() { locationManager.stopUpdatingLocation() }

    private func geocodeAddress(_ address: String) {
        Task {
            do {
                let req = MKLocalSearch.Request()
                req.naturalLanguageQuery = address
                let resp = try await MKLocalSearch(request: req).start()
                if let item = resp.mapItems.first {
                    await MainActor.run {
                        self.projectLocation = item.placemark.location
                        self.updateDistance()
                    }
                }
            } catch {
                await MainActor.run { self.locationStatus = "Site unavailable" }
            }
        }
    }

    func locationManager(_ m: CLLocationManager, didUpdateLocations l: [CLLocation]) {
        guard let loc = l.last else { return }
        currentLocation = loc
        updateDistance()
    }

    func locationManager(_ m: CLLocationManager, didFailWithError e: Error) {
        locationStatus = "Location unavailable"
    }

    private func updateDistance() {
        guard let c = currentLocation, let p = projectLocation else { return }
        let d = c.distance(from: p)
        distanceToSite = d
        isWithinFence = d <= fenceRadius
        locationStatus = isWithinFence ? "On-site (\(Int(d))m)" : "Off-site (\(Int(d))m away)"
    }
}

// MARK: - Attendance Flow
struct AttendanceFlowView: View {
    let project: Project
    let todayRecords: [AttendanceRecord]
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var geoFence = GeoFenceService()
    @State private var step: FlowStep = .roster
    @State private var selectedEmployee: Employee?
    @State private var capturedPhoto: Data?
    @State private var showSuccess = false
    @State private var refreshID = UUID()
    @State private var checkInLocation = ""
    @State private var checkoutRemark = ""
    @State private var showCheckoutRemark = false
    @State private var recordToCheckout: AttendanceRecord?

    private var allTodayRecords: [AttendanceRecord] {
        let t = Calendar.current.startOfDay(for: .now)
        return project.attendanceRecords.filter { Calendar.current.isDate($0.date, inSameDayAs: t) }
    }
    private var checkedInIds: Set<PersistentIdentifier> {
        Set(allTodayRecords.compactMap { $0.employee?.persistentModelID })
    }
    private var pendingEmployees: [Employee] {
        project.assignedEmployees.filter { !checkedInIds.contains($0.persistentModelID) }
    }
    private var checkedInNotOut: [AttendanceRecord] {
        allTodayRecords.filter { !$0.isCheckedOut }
    }

    enum FlowStep { case roster, camera, signature }

    var body: some View {
        ZStack {
            switch step {
            case .roster:
                rosterView
            case .camera:
                if let emp = selectedEmployee {
                    PhotoCaptureView(employeeName: emp.name, onCapture: { data in
                        capturedPhoto = data
                        step = .signature
                    }, onSkip: {
                        capturedPhoto = nil
                        step = .signature
                    }, onCancel: {
                        step = .roster
                        selectedEmployee = nil
                    })
                }
            case .signature:
                if let emp = selectedEmployee {
                    SignatureView(employeeName: emp.name, onSave: { data in
                        completeCheckIn(data)
                    }, onSkip: {
                        completeCheckIn(nil)
                    }, onCancel: {
                        step = .roster
                        selectedEmployee = nil
                        capturedPhoto = nil
                    })
                }
            }

            if showSuccess, let emp = selectedEmployee {
                Color.black.opacity(0.7).ignoresSafeArea()
                VStack(spacing: 14) {
                    ZStack {
                        Circle().fill(Theme.successLight).frame(width: 64, height: 64)
                        Image(systemName: "checkmark.circle.fill").font(.system(size: 36)).foregroundColor(Theme.success)
                    }
                    Text("Checked In!").font(.system(size: 20, weight: .bold)).foregroundColor(Theme.textPrimary)
                    Text(emp.name).font(.system(size: 14)).foregroundColor(Theme.textSecondary)
                }
                .padding(32).background(.white).clipShape(RoundedRectangle(cornerRadius: 24))
                .transition(.scale.combined(with: .opacity))
            }
        }
        .id(refreshID)
        .animation(.spring(response: 0.3), value: showSuccess)
        .onAppear { geoFence.startTracking(projectAddress: project.address) }
        .onDisappear { geoFence.stopTracking() }
        .alert("Check-Out Note", isPresented: $showCheckoutRemark) {
            TextField("Remark (optional)", text: $checkoutRemark)
            Button("Check Out") {
                if let r = recordToCheckout {
                    r.outTime = .now
                    if !checkoutRemark.trimmed.isEmpty {
                        r.notes = (r.notes.isEmpty ? "" : r.notes + " | ") + "PM Note: \(checkoutRemark)"
                    }
                    try? modelContext.save()
                    checkoutRemark = ""
                    recordToCheckout = nil
                    refreshID = UUID()
                }
            }
            Button("Cancel", role: .cancel) { checkoutRemark = ""; recordToCheckout = nil }
        }
    }

    // MARK: - Roster
    private var rosterView: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Button { dismiss() } label: {
                        HStack(spacing: 4) { Image(systemName: "chevron.left"); Text("Dashboard") }
                            .font(.system(size: 14, weight: .semibold)).foregroundColor(Theme.primary)
                    }
                    Spacer()
                }.padding(.horizontal, 20).padding(.top, 8)

                VStack(alignment: .leading, spacing: 3) {
                    Text("NEXBILD ATTENDANCE").font(.system(size: 10, weight: .bold)).tracking(2).foregroundColor(Theme.primary)
                    Text("Take Attendance").font(.system(size: 22, weight: .bold)).foregroundColor(.white)
                }.frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 20).padding(.bottom, 14).background(Color(hex: "0F172A"))

                ScrollView {
                    VStack(spacing: 10) {
                        // Geo status
                        HStack(spacing: 8) {
                            Image(systemName: geoFence.isWithinFence ? "location.circle.fill" : "location.slash.circle")
                                .font(.system(size: 16))
                                .foregroundColor(geoFence.isWithinFence ? Theme.success : Theme.primary)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(geoFence.isWithinFence ? "On-Site" : "Off-Site")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(geoFence.isWithinFence ? Theme.success : Theme.primary)
                                Text(geoFence.locationStatus).font(.system(size: 10)).foregroundColor(Theme.textSecondary)
                            }
                            Spacer()
                            if let d = geoFence.distanceToSite {
                                Text(d < 1000 ? "\(Int(d))m" : String(format: "%.1fkm", d / 1000))
                                    .font(.system(size: 14, weight: .bold)).foregroundColor(Theme.textPrimary)
                            }
                        }.padding(12)
                        .background(geoFence.isWithinFence ? Theme.successLight : Theme.warningLight)
                        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL))

                        // Pending employees
                        ForEach(pendingEmployees) { emp in
                            HStack(spacing: 12) {
                                EmployeeAvatar(name: emp.name, status: .pending, size: 44)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(emp.name).font(.system(size: 14, weight: .semibold)).foregroundColor(Theme.textPrimary)
                                    Text(emp.trade).font(.system(size: 11)).foregroundColor(Theme.textSecondary)
                                }
                                Spacer()
                                Button {
                                    selectedEmployee = emp
                                    checkInLocation = geoFence.locationStatus
                                    step = .camera
                                } label: {
                                    Text("Check In \u{2192}")
                                        .font(.system(size: 12, weight: .bold)).foregroundColor(.white)
                                        .padding(.horizontal, 14).padding(.vertical, 8)
                                        .background(Theme.primary).clipShape(RoundedRectangle(cornerRadius: 10))
                                }
                            }.padding(12).background(Theme.surface)
                            .clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL))
                            .overlay(RoundedRectangle(cornerRadius: Theme.radiusXL).stroke(Theme.border, lineWidth: 1))
                        }

                        // Check-out section
                        if !checkedInNotOut.isEmpty {
                            Text("Ready for Check-Out")
                                .font(.system(size: 13, weight: .bold)).foregroundColor(Theme.textPrimary)
                                .frame(maxWidth: .infinity, alignment: .leading).padding(.top, 12)
                            ForEach(checkedInNotOut) { record in
                                if let emp = record.employee {
                                    HStack(spacing: 12) {
                                        EmployeeAvatar(name: emp.name, status: .present)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(emp.name).font(.system(size: 14, weight: .semibold)).foregroundColor(Theme.textPrimary)
                                            Text("In: \(record.inTimeFormatted)").font(.system(size: 11)).foregroundColor(Theme.textSecondary)
                                        }
                                        Spacer()
                                        Button { recordToCheckout = record; showCheckoutRemark = true } label: {
                                            Text("Check Out")
                                                .font(.system(size: 12, weight: .bold)).foregroundColor(Theme.primary)
                                                .padding(.horizontal, 12).padding(.vertical, 8)
                                                .background(Theme.primaryLight).clipShape(RoundedRectangle(cornerRadius: 10))
                                        }
                                    }.padding(12).background(Theme.surface)
                                    .clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL))
                                    .overlay(RoundedRectangle(cornerRadius: Theme.radiusXL).stroke(Theme.border, lineWidth: 1))
                                }
                            }
                        }

                        if pendingEmployees.isEmpty && checkedInNotOut.isEmpty {
                            EmptyStateView(icon: "\u{2705}", title: "All Done!", subtitle: "Everyone accounted for")
                        }
                    }.padding(16).padding(.bottom, 40)
                }
            }
        }
    }

    private func completeCheckIn(_ sigData: Data?) {
        guard let emp = selectedEmployee else { return }
        let rec = AttendanceRecord(employee: emp, project: project, photoData: capturedPhoto, signatureData: sigData)
        rec.notes = checkInLocation
        modelContext.insert(rec)
        project.attendanceRecords.append(rec)
        try? modelContext.save()
        showSuccess = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            showSuccess = false
            step = .roster
            selectedEmployee = nil
            capturedPhoto = nil
            refreshID = UUID()
        }
    }
}

// MARK: - Photo Capture (CRASH-PROOF v3)
// Key insight: fullScreenCover works better than sheet for camera
// Also uses a wrapper VC that creates the picker AFTER it's fully presented
struct PhotoCaptureView: View {
    let employeeName: String
    let onCapture: (Data?) -> Void
    let onSkip: () -> Void
    let onCancel: () -> Void

    @State private var capturedImage: UIImage?
    @State private var showPhotoPicker = false
    @State private var showCameraFullScreen = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Button("Cancel") { onCancel() }
                        .font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
                    Spacer()
                    Text("STEP 1 OF 2").font(.system(size: 12, weight: .bold)).tracking(1).foregroundColor(Theme.primary)
                }.padding(.horizontal, 20).padding(.top, 60)

                Spacer()

                if let image = capturedImage {
                    Image(uiImage: image).resizable().scaledToFit()
                        .frame(width: 260, height: 340)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Theme.success, lineWidth: 3))
                    Text(employeeName).font(.system(size: 17, weight: .semibold)).foregroundColor(.white).padding(.top, 14)
                    HStack(spacing: 16) {
                        Button { capturedImage = nil } label: {
                            Text("Retake").font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
                                .padding(.horizontal, 24).padding(.vertical, 12)
                                .background(Color.white.opacity(0.2)).clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        Button { onCapture(image.jpegData(compressionQuality: 0.7)) } label: {
                            Text("Use Photo \u{2192}").font(.system(size: 14, weight: .bold)).foregroundColor(.white)
                                .padding(.horizontal, 24).padding(.vertical, 12)
                                .background(Theme.primary).clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }.padding(.top, 20)
                } else {
                    RoundedRectangle(cornerRadius: 20).fill(Color(hex: "1A1A1A")).frame(width: 260, height: 340)
                        .overlay(
                            VStack(spacing: 12) {
                                Image(systemName: "camera.fill").font(.system(size: 48)).foregroundColor(Theme.primary)
                                Text(employeeName).font(.system(size: 17, weight: .semibold)).foregroundColor(.white)
                            }
                        )
                        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Theme.primary, lineWidth: 3))
                }

                Spacer()

                if capturedImage == nil {
                    VStack(spacing: 12) {
                        Button { openCamera() } label: {
                            ZStack {
                                Circle().fill(.white).frame(width: 72, height: 72)
                                Circle().fill(Theme.primary).frame(width: 60, height: 60)
                                Image(systemName: "camera.fill").font(.system(size: 24)).foregroundColor(.white)
                            }
                        }

                        Button { showPhotoPicker = true } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "photo.fill").font(.system(size: 13))
                                Text("Choose from Library")
                            }.font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color.white.opacity(0.7))
                            .padding(.horizontal, 20).padding(.vertical, 10)
                            .background(Color.white.opacity(0.1)).clipShape(RoundedRectangle(cornerRadius: 10))
                        }

                        Button { onSkip() } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "arrow.right.circle").font(.system(size: 13))
                                Text("Skip Photo")
                            }.font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color.white.opacity(0.4))
                            .padding(.horizontal, 20).padding(.vertical, 10)
                        }
                    }.padding(.bottom, 30)
                }
            }
        }
        .sheet(isPresented: $showPhotoPicker) {
            PhotoLibraryPicker(image: $capturedImage)
        }
        .fullScreenCover(isPresented: $showCameraFullScreen) {
            CameraWrapperView(capturedImage: $capturedImage)
                .ignoresSafeArea()
        }
    }

    private func openCamera() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            showPhotoPicker = true
            return
        }
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            showCameraFullScreen = true
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    if granted { showCameraFullScreen = true }
                    else { showPhotoPicker = true }
                }
            }
        default:
            showPhotoPicker = true
        }
    }
}

// MARK: - Camera Wrapper (UIKit VC that owns the picker lifecycle)
struct CameraWrapperView: UIViewControllerRepresentable {
    @Binding var capturedImage: UIImage?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> CameraHostController {
        let vc = CameraHostController()
        vc.onImageCaptured = { img in
            capturedImage = img
            dismiss()
        }
        vc.onCancelled = {
            dismiss()
        }
        return vc
    }

    func updateUIViewController(_ vc: CameraHostController, context: Context) {}
}

class CameraHostController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    var onImageCaptured: ((UIImage) -> Void)?
    var onCancelled: (() -> Void)?
    private var didPresent = false
    private var isPickerActive = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !didPresent, !isPickerActive else { return }
        didPresent = true
        isPickerActive = true

        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            onCancelled?()
            return
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            guard let self = self, self.presentedViewController == nil else { return }
            let picker = UIImagePickerController()
            picker.sourceType = .camera
            picker.cameraDevice = .front
            picker.delegate = self
            picker.modalPresentationStyle = .fullScreen
            self.present(picker, animated: true)
        }
    }

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        isPickerActive = false
        picker.dismiss(animated: true) { [weak self] in
            if let img = info[.originalImage] as? UIImage {
                self?.onImageCaptured?(img)
            } else {
                self?.onCancelled?()
            }
        }
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        isPickerActive = false
        picker.dismiss(animated: true) { [weak self] in
            self?.onCancelled?()
        }
    }
}

// MARK: - Photo Library Picker (SwiftUI native - always safe)
struct PhotoLibraryPicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let p = UIImagePickerController()
        p.sourceType = .photoLibrary
        p.delegate = context.coordinator
        return p
    }

    func updateUIViewController(_ vc: UIImagePickerController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: PhotoLibraryPicker
        init(_ p: PhotoLibraryPicker) { parent = p }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let img = info[.originalImage] as? UIImage { parent.image = img }
            parent.dismiss()
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { parent.dismiss() }
    }
}

// MARK: - Signature View
struct SignatureView: View {
    let employeeName: String
    let onSave: (Data?) -> Void
    let onSkip: () -> Void
    let onCancel: () -> Void

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Button("Cancel") { onCancel() }
                        .font(.system(size: 15, weight: .semibold)).foregroundColor(.white)
                    Spacer()
                    Text("STEP 2 OF 2").font(.system(size: 12, weight: .bold)).tracking(1).foregroundColor(Theme.primary)
                }.padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 12).background(Color(hex: "0F172A"))
                VStack(spacing: 14) {
                    Text(employeeName).font(.system(size: 20, weight: .bold)).foregroundColor(Theme.textPrimary).padding(.top, 12)
                    SignatureCanvas(onComplete: { onSave($0) }, onSkip: onSkip)
                }.padding(.horizontal, 20)
            }
        }
    }
}

struct SignatureCanvas: View {
    let onComplete: (Data?) -> Void
    let onSkip: () -> Void
    @State private var lines: [[CGPoint]] = []
    @State private var currentLine: [CGPoint] = []

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 16).fill(.white)
                    .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [10]))
                        .foregroundColor(Theme.border))
                VStack {
                    Spacer()
                    Rectangle().fill(Theme.border).frame(height: 1).padding(.horizontal, 30)
                    Text("Sign above").font(.system(size: 10)).foregroundColor(Theme.textMuted).padding(.bottom, 16)
                }
                Canvas { ctx, _ in
                    for line in lines + [currentLine] {
                        guard line.count > 1 else { continue }
                        var path = Path()
                        path.addLines(line)
                        ctx.stroke(path, with: .color(Theme.textPrimary), lineWidth: 2.5)
                    }
                }
                .gesture(DragGesture(minimumDistance: 0)
                    .onChanged { currentLine.append($0.location) }
                    .onEnded { _ in lines.append(currentLine); currentLine = [] })
            }.frame(maxWidth: .infinity).frame(height: 280)

            HStack(spacing: 10) {
                Button { lines = []; currentLine = [] } label: {
                    Text("Clear").font(.system(size: 14, weight: .semibold)).foregroundColor(Theme.textPrimary)
                        .frame(maxWidth: .infinity).padding(.vertical, 14)
                        .background(Theme.surface).clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))
                }
                Button { onComplete(renderSig()) } label: {
                    Text("Confirm \u{2713}").font(.system(size: 14, weight: .bold)).foregroundColor(.white)
                        .frame(maxWidth: .infinity).padding(.vertical, 14)
                        .background(lines.isEmpty ? Theme.textMuted : Theme.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }.disabled(lines.isEmpty)
            }

            Button { onSkip() } label: {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.right.circle")
                    Text("Skip Signature")
                }.font(.system(size: 13, weight: .semibold)).foregroundColor(Theme.textSecondary).padding(.vertical, 8)
            }
        }
    }

    private func renderSig() -> Data? {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 400, height: 200))
        return renderer.image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(origin: .zero, size: CGSize(width: 400, height: 200)))
            let bezier = UIBezierPath()
            bezier.lineWidth = 2.5
            bezier.lineCapStyle = .round
            UIColor(Theme.textPrimary).setStroke()
            for line in lines {
                guard let first = line.first else { continue }
                bezier.move(to: CGPoint(x: first.x * 1.2, y: first.y * 0.71))
                for pt in line.dropFirst() {
                    bezier.addLine(to: CGPoint(x: pt.x * 1.2, y: pt.y * 0.71))
                }
                bezier.stroke()
            }
        }.pngData()
    }
}
