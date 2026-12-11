import SwiftUI

/// Reads the closest host's presenter for the specified content type
@MainActor
@propertyWrapper
public struct PoppyEnvironmentPresenter<Content>: DynamicProperty {
    @Environment(\.[PoppyPresenterKey<Content>()]) private var presenter

    public init() {}

    public var wrappedValue: PoppyPresenter<Content>? { presenter }
}

struct PoppyPresenterKey<Content>: EnvironmentKey, Hashable {
    static var defaultValue: PoppyPresenter<Content>? { nil }
}

extension EnvironmentValues {
    subscript<Content>(_: PoppyPresenterKey<Content>) -> PoppyPresenter<Content>? {
        get { self[PoppyPresenterKey<Content>.self] }
        set { self[PoppyPresenterKey<Content>.self] = newValue }
    }
}
