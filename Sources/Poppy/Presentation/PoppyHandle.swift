import Foundation

/// For controling single presentation
@MainActor
public struct PoppyHandle<Request> {
    private let id: UUID
    private weak var center: PoppyCenter<Request>?

    init(id: UUID, center: PoppyCenter<Request>) {
        self.id = id
        self.center = center
    }

    public func update(with request: Request) {
        center?.update(id, with: request)
    }

    public func dismiss() {
        center?.dismiss(id)
    }
}
