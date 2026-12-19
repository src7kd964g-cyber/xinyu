import SwiftUI

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        let red = Double((hex >> 16) & 0xFF) / 255.0
        let green = Double((hex >> 8) & 0xFF) / 255.0
        let blue = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
}

enum Palette {
    static let ink = Color(hex: 0x070616)
    static let midnight = Color(hex: 0x100D2E)
    static let deepViolet = Color(hex: 0x1B1245)

    static let pink = Color(hex: 0xFF5C93)
    static let rose = Color(hex: 0xFF8FB8)
    static let adult = Color(hex: 0xFF6F91)
    static let violet = Color(hex: 0x8B6CFF)
    static let blue = Color(hex: 0x5CA8FF)
    static let cyan = Color(hex: 0x62D8FF)
    static let mint = Color(hex: 0x62E3C4)
    static let orange = Color(hex: 0xFF9A62)
    static let gold = Color(hex: 0xFFD37A)

    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.64)
    static let textTertiary = Color.white.opacity(0.42)
}

enum Theme {
    static func rounded(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}