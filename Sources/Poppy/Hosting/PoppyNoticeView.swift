import SwiftUI

/// The standard content view supplied by the built-in notice host.
public struct PoppyNoticeView: View {
    let notice: PoppyNotice
    let handle: PoppyHandle<PoppyNotice>

    public var body: some View {
        HStack(spacing: 12) {
            Image(systemName: notice.kind.symbol)
                .font(.title3)
                .foregroundStyle(notice.kind.tint)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: notice.title)
                    .font(.headline)
                if let message = notice.message {
                    Text(verbatim: message)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .fixedSize(horizontal: false, vertical: true)

            Button("Dismiss", systemImage: "xmark", action: handle.dismiss)
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
    }
}

public extension PoppyHost where Request == PoppyNotice, Presentation == PoppyNoticeView {
    /// Hosts standard notices without a custom presentation builder.
    init(
        motion: PoppyMotion = PoppyMotion(),
        style: PoppyStyle = PoppyStyle(),
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.init(motion: motion, style: style, content: content) { notice, handle in
            PoppyNoticeView(notice: notice, handle: handle)
        }
    }
}

private extension PoppyNotice.Kind {
    var symbol: String {
        switch self {
        case .info: "info.circle.fill"
        case .success: "checkmark.circle.fill"
        case .warning: "exclamationmark.triangle.fill"
        case .error: "xmark.circle.fill"
        }
    }

    var tint: Color {
        switch self {
        case .info: .blue
        case .success: .green
        case .warning: .orange
        case .error: .red
        }
    }
}
