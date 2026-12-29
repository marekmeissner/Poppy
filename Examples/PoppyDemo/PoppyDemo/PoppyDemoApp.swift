import Poppy
import SwiftUI

@main
struct PoppyDemoApp: App {
    @State private var showsSaveSheet = false

    var body: some Scene {
        WindowGroup {
            TabView {
                Tab("Built-in", systemImage: "bell") {
                    builtInNotices
                }
                Tab("Custom", systemImage: "slider.horizontal.3") {
                    customNotices
                }
            }
        }
    }

    private var builtInNotices: some View {
        PoppyHost {
            NavigationStack {
                DemoControls(
                    success: PoppyNotice(
                        title: "Changes saved",
                        message: "Your file is up to date.",
                        kind: .success
                    ),
                    failure: PoppyNotice(title: "Save failed", message: "Check your connection.", kind: .error)
                )
                .navigationTitle("Built-in toasts")
            }
        }
    }

    private var customNotices: some View {
        PoppyHost {
            NavigationStack {
                DemoControls(success: DemoNotice.success, failure: .failure)
                    .navigationTitle("Custom layouts")
            }
        } presentation: { (notice: DemoNotice, handle: PoppyHandle<DemoNotice>) in
            switch notice {
            case .success:
                Label("Changes saved", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            case .failure:
                VStack(alignment: .leading, spacing: 8) {
                    Label("Save failed", systemImage: "exclamationmark.triangle")
                        .font(.headline)
                    Text("Try saving again.")
                        .foregroundStyle(.secondary)
                    Button("Dismiss", action: handle.dismiss)
                        .buttonStyle(.bordered)
                }
            }
        }
    }
}

private enum DemoNotice {
    case success
    case failure
}

private struct DemoControls<Notice>: View {
    @PoppyEnvironmentPresenter<Notice> private var presenter

    let success: Notice
    let failure: Notice

    var body: some View {
        Form {
            Button("Show success", action: showSuccess)
            Button("Show error", action: showError)
            Button("Queue both") {
                showSuccess()
                showError()
            }
        }
        .disabled(presenter == nil)
    }

    private func showSuccess() {
        presenter?.present(.init(content: success, timeout: .seconds(5)))
    }

    private func showError() {
        presenter?.present(.init(content: failure))
    }
}

