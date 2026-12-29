import Testing
@testable import Poppy

struct PoppyNoticeTests {
    @Test func initStoresTitleMessageAndKind() {
        let notice = PoppyNotice(title: "Saved", message: "All changes synced.", kind: .success)

        #expect(notice.title == "Saved")
        #expect(notice.message == "All changes synced.")
        #expect(notice.kind == .success)
    }

    @Test func initUsesDefaultMessageAndKind() {
        let notice = PoppyNotice(title: "Heads up")

        #expect(notice.title == "Heads up")
        #expect(notice.message == nil)
        #expect(notice.kind == .info)
    }

    @Test func supportsAllKinds() {
        let kinds: [PoppyNotice.Kind] = [.info, .success, .warning, .error]
        let notices = kinds.map { PoppyNotice(title: "\($0)", kind: $0) }

        #expect(notices.map(\.kind) == kinds)
    }
}
