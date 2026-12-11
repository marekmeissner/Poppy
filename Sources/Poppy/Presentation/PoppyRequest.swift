/// The content to present and its optional lifetime once active.
public struct PoppyRequest<Content> {
    public let content: Content
    public let timeout: Duration?

    /// A request with no timeout stays active until dismissed.
    public init(content: Content, timeout: Duration? = nil) {
        self.content = content
        self.timeout = timeout
    }
}
