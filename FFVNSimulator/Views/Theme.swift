import SwiftUI

enum GamingTheme {
    static let bgPrimary = Color(red: 0.04, green: 0.04, blue: 0.06)
    static let bgCard = Color(red: 0.09, green: 0.09, blue: 0.12)
    static let accentRed = Color(red: 0.94, green: 0.14, blue: 0.22)
    static let borderRed = Color(red: 0.94, green: 0.14, blue: 0.22).opacity(0.45)
    static let textSecondary = Color(white: 0.65)
}

struct GamingCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(14)
            .background(GamingTheme.bgCard)
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(GamingTheme.borderRed, lineWidth: 1)
            )
    }
}

extension View {
    func gamingCard() -> some View {
        modifier(GamingCardModifier())
    }
}
