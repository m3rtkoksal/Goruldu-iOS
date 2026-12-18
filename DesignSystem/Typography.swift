import SwiftUI

/// Bundled typefaces. The names are PostScript names of the files in `Resources/Fonts`.
enum Typeface {
    static let display = "BricolageGrotesque-ExtraBold"
    static let displayBold = "BricolageGrotesque-Bold"

    static func body(_ weight: BodyWeight) -> String {
        switch weight {
        case .regular: return "InstrumentSans-Regular"
        case .medium: return "InstrumentSans-Medium"
        case .semibold: return "InstrumentSans-SemiBold"
        case .bold: return "InstrumentSans-Bold"
        }
    }

    enum BodyWeight { case regular, medium, semibold, bold }
}

/// One type scale for the whole app. Display, body and icon sizes are written at the default
/// text size and all follow Dynamic Type together, so a heading never ends up smaller than the
/// text under it. Each screen caps how far the scale may grow with `dynamicTypeSize`.
extension Font {
    /// Display face. Grows with `.largeTitle`, a little slower than body text, so posters keep
    /// their shape.
    static func display(_ size: CGFloat) -> Font {
        .custom(Typeface.display, size: size, relativeTo: .largeTitle)
    }

    static func ui(_ size: CGFloat, _ weight: Typeface.BodyWeight = .regular) -> Font {
        .custom(Typeface.body(weight), size: size, relativeTo: .body)
    }

    /// A symbol drawn inside a badge or button of fixed size. It must not grow out of its frame.
    static func badgeIcon(_ size: CGFloat, _ weight: Font.Weight) -> Font {
        .system(size: size, weight: weight)
    }
}

/// A symbol that sits next to text and grows with it.
private struct IconFont: ViewModifier {
    @ScaledMetric private var size: CGFloat
    private let weight: Font.Weight

    init(size: CGFloat, weight: Font.Weight) {
        _size = ScaledMetric(wrappedValue: size, relativeTo: .body)
        self.weight = weight
    }

    func body(content: Content) -> some View {
        content.font(.system(size: size, weight: weight))
    }
}

extension View {
    /// Symbol font for an icon beside text, on the same scale as `Font.ui`.
    func iconFont(_ size: CGFloat, _ weight: Font.Weight) -> some View {
        modifier(IconFont(size: size, weight: weight))
    }

    /// Display text with the tight tracking used across the design.
    func displayStyle(_ size: CGFloat, tracking: CGFloat = -0.04) -> some View {
        font(.display(size).leading(.tight)).tracking(size * tracking)
    }

    /// Small uppercase label.
    func labelStyle(_ size: CGFloat = 13, tracking: CGFloat = 0.07) -> some View {
        font(.ui(size, .bold)).tracking(size * tracking).textCase(.uppercase)
    }
}
