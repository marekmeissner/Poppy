/// Presents requests within the scene that supplied this presenter
@MainActor
public struct PoppyPresenter<Content> {
    private let center: PoppyCenter<Content>

    init(center: PoppyCenter<Content>) {
        self.center = center
    }

    /// Presents a request with an optional timeout measured from activation.
    @discardableResult
    public func present(_ request: PoppyRequest<Content>) -> PoppyHandle<Content> {
        let id = center.present(request.content, timeout: request.timeout)
        return PoppyHandle(id: id, center: center)
    }
}
