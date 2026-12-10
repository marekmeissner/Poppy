/// Presents requests within the scene that supplied this presenter
@MainActor
public struct PoppyPresenter<Request> {
    private let center: PoppyCenter<Request>

    init(center: PoppyCenter<Request>) {
        self.center = center
    }

    @discardableResult
    public func present(_ request: Request) -> PoppyHandle<Request> {
        present(request, timeout: nil)
    }

    /// Presents a request with an optional timeout measured from activation.
    @discardableResult
    public func present(_ request: Request, timeout: Duration?) -> PoppyHandle<Request> {
        PoppyHandle(id: center.present(request, timeout: timeout), center: center)
    }
}
