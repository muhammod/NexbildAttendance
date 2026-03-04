import SwiftUI
import PhotosUI

// MARK: - Themed Text Field
struct ThemedTextField: View {
    let label: String; @Binding var text: String; var placeholder: String = ""; var keyboardType: UIKeyboardType = .default
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label).font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textSecondary)
            TextField(placeholder.isEmpty ? label : placeholder, text: $text)
                .font(.system(size: 14)).foregroundColor(Theme.textPrimary)
                .padding(14).background(Theme.background)
                .clipShape(RoundedRectangle(cornerRadius: Theme.radiusMD, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: Theme.radiusMD, style: .continuous).stroke(Theme.border, lineWidth: 1))
                .keyboardType(keyboardType)
        }
    }
}

// MARK: - Secure Themed Text Field
struct SecureThemedTextField: View {
    let label: String; @Binding var text: String; var placeholder: String = ""
    @State private var showPassword = false
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label).font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textSecondary)
            HStack {
                if showPassword { TextField(placeholder.isEmpty ? label : placeholder, text: $text).font(.system(size: 14)).foregroundColor(Theme.textPrimary) }
                else { SecureField(placeholder.isEmpty ? label : placeholder, text: $text).font(.system(size: 14)).foregroundColor(Theme.textPrimary) }
                Button { showPassword.toggle() } label: {
                    Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill").font(.system(size: 14)).foregroundColor(Theme.textMuted)
                }
            }
            .padding(14).background(Theme.background)
            .clipShape(RoundedRectangle(cornerRadius: Theme.radiusMD, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Theme.radiusMD, style: .continuous).stroke(Theme.border, lineWidth: 1))
        }
    }
}

// MARK: - Card
struct CardView<Content: View>: View {
    @ViewBuilder let content: () -> Content
    var body: some View {
        VStack(alignment: .leading) { content() }
            .padding(14).frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface)
            .clipShape(RoundedRectangle(cornerRadius: Theme.radiusXL, style: .continuous))
            .shadow(color: Theme.shadowColor, radius: 8, x: 0, y: 2)
    }
}

// MARK: - Employee Avatar (with status)
enum AttendanceStatus { case present, pending, absent, checkedOut }

struct EmployeeAvatar: View {
    let name: String; var status: AttendanceStatus = .pending; var size: CGFloat = 40
    private var initials: String {
        let p = name.split(separator: " ")
        return ((p.first.map { String($0.prefix(1)) } ?? "") + (p.count > 1 ? String(p.last!.prefix(1)) : "")).uppercased()
    }
    private var bgColor: Color { switch status { case .present: return Theme.successLight; case .pending: return Theme.primaryLight; case .absent: return Theme.dangerLight; case .checkedOut: return Theme.borderLight } }
    private var fgColor: Color { switch status { case .present: return Theme.success; case .pending: return Theme.primary; case .absent: return Theme.danger; case .checkedOut: return Theme.textMuted } }
    var body: some View {
        ZStack {
            Circle().fill(bgColor).frame(width: size, height: size)
            Text(initials).font(.system(size: size * 0.32, weight: .bold)).foregroundColor(fgColor)
        }
    }
}

// MARK: - Primary Button
struct PrimaryButton: View {
    let title: String; var isDisabled: Bool = false; let action: () -> Void
    init(_ title: String, isDisabled: Bool = false, action: @escaping () -> Void) { self.title = title; self.isDisabled = isDisabled; self.action = action }
    var body: some View {
        Button(action: action) {
            Text(title).font(.system(size: 15, weight: .bold)).foregroundColor(.white)
                .frame(maxWidth: .infinity).padding(.vertical, 16)
                .background(isDisabled ? Theme.textMuted : Theme.primary)
                .clipShape(RoundedRectangle(cornerRadius: Theme.radiusLG, style: .continuous))
                .shadow(color: isDisabled ? .clear : Theme.primary.opacity(0.3), radius: 8, y: 4)
        }.disabled(isDisabled)
    }
}

struct SecondaryButton: View {
    let title: String; let action: () -> Void
    init(_ title: String, action: @escaping () -> Void) { self.title = title; self.action = action }
    var body: some View {
        Button(action: action) {
            Text(title).font(.system(size: 13, weight: .semibold)).foregroundColor(Theme.textPrimary)
                .frame(maxWidth: .infinity).padding(.vertical, 14)
                .background(Theme.surface)
                .clipShape(RoundedRectangle(cornerRadius: Theme.radiusMD, style: .continuous))
                .shadow(color: Theme.shadowColor, radius: 4, x: 0, y: 2)
        }
    }
}

// MARK: - Stat Card
struct EqualStatCard: View {
    let value: String; let label: String; let color: Color
    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.system(size: 22, weight: .bold, design: .rounded)).foregroundColor(color).monospacedDigit()
            Text(label).font(.system(size: 10, weight: .medium)).foregroundColor(Theme.textMuted).textCase(.uppercase).tracking(0.5)
        }
        .frame(maxWidth: .infinity, minHeight: 80)
        .background(color.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusMD, style: .continuous))
    }
}

// MARK: - Action Block
struct ActionBlock: View {
    let icon: String; let title: String; let color: Color; let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) { Text(icon).font(.system(size: 16)); Text(title).font(.system(size: 13, weight: .bold)).foregroundColor(.white) }
            .frame(maxWidth: .infinity).padding(.vertical, 14).background(color)
            .clipShape(RoundedRectangle(cornerRadius: Theme.radiusMD, style: .continuous))
            .shadow(color: color.opacity(0.3), radius: 6, y: 3)
        }
    }
}

// MARK: - Empty State
struct EmptyStateView: View {
    let icon: String; let title: String; let subtitle: String
    var body: some View {
        VStack(spacing: 10) {
            Text(icon).font(.system(size: 40))
            Text(title).font(.system(size: 16, weight: .bold)).foregroundColor(Theme.textPrimary)
            Text(subtitle).font(.system(size: 12)).foregroundColor(Theme.textMuted)
        }.frame(maxWidth: .infinity).padding(.vertical, 40)
    }
}

// MARK: - Shared Photo Section (for incidents/RFIs)
func photoSection(images: Binding<[UIImage]>, selection: Binding<[PhotosPickerItem]>) -> some View {
    VStack(alignment: .leading, spacing: 6) {
        HStack { Text("Photos").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.textSecondary); Spacer(); Text("\(images.wrappedValue.count)/5").font(.system(size: 11)).foregroundColor(Theme.textMuted) }
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(images.wrappedValue.enumerated()), id: \.offset) { idx, img in
                    ZStack(alignment: .topTrailing) { Image(uiImage: img).resizable().scaledToFill().frame(width: 80, height: 80).clipShape(RoundedRectangle(cornerRadius: Theme.radiusXS))
                        Button { images.wrappedValue.remove(at: idx) } label: { Image(systemName: "xmark.circle.fill").font(.system(size: 18)).foregroundColor(.white).shadow(color: .black.opacity(0.5), radius: 2) }.offset(x: 4, y: -4) } }
                if images.wrappedValue.count < 5 { PhotosPicker(selection: selection, maxSelectionCount: 5 - images.wrappedValue.count, matching: .images) { VStack(spacing: 4) { Image(systemName: "camera.fill").font(.system(size: 20)).foregroundColor(Theme.primary); Text("Add").font(.system(size: 9)).foregroundColor(Theme.textSecondary) }.frame(width: 80, height: 80).background(Theme.background).clipShape(RoundedRectangle(cornerRadius: Theme.radiusXS)).overlay(RoundedRectangle(cornerRadius: Theme.radiusXS).strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [6])).foregroundColor(Theme.border)) } }
            }
        }
    }
}

// MARK: - Share Helper
func sharePDFFile(data: Data, fileName: String) {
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

extension String { var trimmed: String { trimmingCharacters(in: .whitespaces) } }
