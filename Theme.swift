import SwiftUI

enum Theme {
    // ─── Core Brand Colors ──────────────────────────────────
    static let primary = Color(hex: "0EA5E9")       // Sky Blue - main buttons, active nav
    static let primaryLight = Color(hex: "E0F2FE")   // sky-100
    static let primaryDark = Color(hex: "0284C7")    // sky-600
    static let secondary = Color(hex: "6366F1")      // Indigo - secondary branding
    static let secondaryLight = Color(hex: "EEF2FF") // indigo-50
    static let success = Color(hex: "10B981")        // Emerald - completed, start shift
    static let successLight = Color(hex: "D1FAE5")   // emerald-100
    static let danger = Color(hex: "EF4444")         // Rose/Red - finish shift, alerts
    static let dangerLight = Color(hex: "FEE2E2")    // red-100
    static let warning = Color(hex: "F59E0B")        // Amber - overtime, warnings
    static let warningLight = Color(hex: "FEF3C7")   // amber-100
    static let purple = Color(hex: "8B5CF6")         // Purple - AI features

    // ─── UI Surfaces & Backgrounds ──────────────────────────
    static let background = Color(hex: "F8FAFC")     // slate-50
    static let surface = Color.white                  // cards
    static let surfaceBorder = Color(hex: "F1F5F9")  // slate-100
    static let glassBg = Color.white.opacity(0.8)    // glassmorphism
    static let glassStroke = Color.white.opacity(0.5)

    // ─── Typography Colors ──────────────────────────────────
    static let textPrimary = Color(hex: "0F172A")    // slate-900
    static let textSecondary = Color(hex: "64748B")  // slate-500
    static let textMuted = Color(hex: "94A3B8")      // slate-400
    static let textLight = Color(hex: "CBD5E1")      // slate-300

    // ─── Borders & Misc ─────────────────────────────────────
    static let border = Color(hex: "E2E8F0")         // slate-200
    static let borderLight = Color(hex: "F1F5F9")    // slate-100
    static let divider = Color(hex: "E2E8F0")        // slate-200

    // ─── Corner Radii (very large for modern feel) ──────────
    static let radiusXL: CGFloat = 28                 // ~2rem - cards
    static let radiusLG: CGFloat = 22                 // buttons, large elements
    static let radiusMD: CGFloat = 16                 // inputs, small cards
    static let radiusSM: CGFloat = 12                 // chips, tags
    static let radiusXS: CGFloat = 8                  // small elements

    // ─── Shadows ────────────────────────────────────────────
    static let shadowColor = Color(hex: "0F172A").opacity(0.06)
    static let shadowColorMedium = Color(hex: "0F172A").opacity(0.1)
}

// ─── Color Extension ────────────────────────────────────────────
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0; Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}

// ─── Glass Modifier ─────────────────────────────────────────────
struct GlassBackground: ViewModifier {
    var cornerRadius: CGFloat = Theme.radiusXL
    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial)
            .background(Theme.glassBg)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Theme.glassStroke, lineWidth: 1)
            )
            .shadow(color: Theme.shadowColor, radius: 12, x: 0, y: 4)
    }
}

extension View {
    func glassCard(_ radius: CGFloat = Theme.radiusXL) -> some View {
        self.modifier(GlassBackground(cornerRadius: radius))
    }

    func cardStyle(_ radius: CGFloat = Theme.radiusXL) -> some View {
        self.background(Theme.surface)
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .shadow(color: Theme.shadowColor, radius: 8, x: 0, y: 2)
    }
}
