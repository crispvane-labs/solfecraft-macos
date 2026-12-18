import SwiftUI

/// Global high-contrast button style enforcing four rounded corners and
/// pure monochrome polarity across Light (#000000 bg / #FFFFFF text)
/// and Dark (#FFFFFF bg / #000000 text) modes.
struct SolfecraftButtonStyle: ButtonStyle {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.isEnabled) private var isEnabled

    var compact: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        let backgroundColor: Color = colorScheme == .dark ? .white : .black
        let foregroundColor: Color = colorScheme == .dark ? .black : .white

        configuration.label
            .font(compact ? .caption.weight(.semibold) : .subheadline.weight(.semibold))
            .foregroundStyle(foregroundColor)
            .padding(.horizontal, compact ? 12 : 16)
            .padding(.vertical, compact ? 6 : 9)
            .frame(minHeight: compact ? 30 : 36)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(backgroundColor.opacity(isEnabled ? (configuration.isPressed ? 0.82 : 1.0) : 0.35))
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

extension View {
    func solfecraftCard(colorScheme: ColorScheme) -> some View {
        self
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(colorScheme == .dark ? Color(white: 0.13) : Color(white: 0.96))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(colorScheme == .dark ? Color.white.opacity(0.12) : Color.black.opacity(0.10), lineWidth: 1)
            )
    }
}
