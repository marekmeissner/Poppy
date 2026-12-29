/// The title, optional message, and intent of a standard toast.
public struct PoppyNotice: Sendable {
    public enum Kind: Sendable {
        case info
        case success
        case warning
        case error
    }

    public let title: String
    public let message: String?
    public let kind: Kind

    public init(title: String, message: String? = nil, kind: Kind = .info) {
        self.title = title
        self.message = message
        self.kind = kind
    }
}
