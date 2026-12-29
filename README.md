# Poppy

Poppy displays queued, dismissible content in SwiftUI on iOS 26+.

## Quick Start

1. Add Poppy to your app target
2. Wrap your scene's root view in `PoppyHost`:

```swift
import Poppy
import SwiftUI

struct ContentView: View {
    var body: some View {
        PoppyHost {
            SaveButton()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } presentation: { (message: String, handle: PoppyHandle<String>) in
            HStack {
                Text(verbatim: message)
                Button("Dismiss") {
                    handle.dismiss()
                }
            }
        }
    }
}

struct SaveButton: View {
    @PoppyEnvironmentPresenter<String> private var presenter

    var body: some View {
        Button("Show message") {
            presenter?.present(PoppyRequest(content: "Changes saved", timeout: .seconds(5)))
        }
        .disabled(presenter == nil)
    }
}
```

## Built-in Notices

For standard toasts, use `PoppyNotice`:

```swift
import Poppy
import SwiftUI

struct NoticeExample: View {
    var body: some View {
        PoppyHost {
            ShowNoticeButton()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

struct ShowNoticeButton: View {
    @PoppyEnvironmentPresenter<PoppyNotice> private var presenter

    var body: some View {
        Button("Show notice") {
            presenter?.present(.init(
                content: .init(title: "Changes saved", message: "Your file is up to date.", kind: .success),
                timeout: .seconds(5)
            ))
        }
        .disabled(presenter == nil)
    }
}
```

## Key Features

- Displays content in a queue
- Supports automatic dismissal after timeout
- Allows manual dismissal
- Works with custom layouts