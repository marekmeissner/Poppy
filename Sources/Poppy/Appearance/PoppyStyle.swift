import SwiftUI

public struct PoppyStyle {
    public enum Surface {
        case none
        case fill(AnyShapeStyle)
        case glass(Glass)
    }

    public static var plain: Self { Self(surface: .none, padding: 0, cornerRadius: 0) }

    public let surface: Surface
    public let padding: CGFloat
    public let cornerRadius: CGFloat

    public init(surface: Surface = .glass(.regular), padding: CGFloat = 12, cornerRadius: CGFloat = 16) {
        self.surface = surface
        self.padding = padding
        self.cornerRadius = cornerRadius
    }

    @MainActor
    @ViewBuilder
    func apply<Content: View>(to content: Content) -> some View {
        let padded = content.padding(padding)
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

        switch surface {
        case .none:
            padded
        case let .fill(fill):
            padded.background(fill, in: shape)
        case let .glass(glass):
            padded.glassEffect(glass, in: shape)
        }
    }
}
