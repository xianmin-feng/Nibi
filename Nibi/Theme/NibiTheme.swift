import SwiftUI

enum NibiTheme {

    static let primary = Color(hex: "7C6AEF")
    static let primaryLight = Color(hex: "B4A5FF")
    static let primaryDark = Color(hex: "5B48D4")
    static let secondary = Color(hex: "FF9A8B")
    static let accent = Color(hex: "6DD5B8")

    static let background = Color("NibiBackground")
    static let surface = Color("NibiSurface")
    static let textPrimary = Color("NibiTextPrimary")
    static let textSecondary = Color("NibiTextSecondary")
    static let cardShadow = Color("NibiCardShadow")

    static let hydration = Color(hex: "5BB8F5")
    static let movement = Color(hex: "FF8C61")
    static let nutrition = Color(hex: "6DD5B8")
    static let sleep = Color(hex: "B4A5FF")
    static let stress = Color(hex: "FF9A8B")
    static let moodColor = Color(hex: "FFD166")
    static let heartRate = Color(hex: "FF5757")
    static let meditation = Color(hex: "9F7AEA")
    static let stretching = Color(hex: "48BB78")
    static let reading = Color(hex: "ED8936")
    static let screenBreak = Color(hex: "4299E1")

    static let cornerSM: CGFloat = 12
    static let cornerMD: CGFloat = 20
    static let cornerLG: CGFloat = 28

    static let nibiGradient = LinearGradient(
        colors: [
            Color(hex: "8B5CF6"),
            Color(hex: "A78BFA"),
            Color(hex: "C084FC"),
            Color(hex: "E879F9")
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let warmGradient = LinearGradient(
        colors: [Color(hex: "FF9A8B"), Color(hex: "FECFEF")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

struct NibiCardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(NibiTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: NibiTheme.cornerMD, style: .continuous))
            .shadow(color: NibiTheme.cardShadow, radius: 12, x: 0, y: 4)
    }
}

extension View {
    func nibiCard() -> some View {
        modifier(NibiCardStyle())
    }
}
