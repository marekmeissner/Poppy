import XCTest

final class PoppyDemoUITests: XCTestCase {
    private let emptyNoteMessage =
        "Your note is empty. Add a title or a few words, then tap Save note to keep it on this device."

    @MainActor
    func testBuiltInButtonsShowAndQueueNotices() {
        let app = XCUIApplication()
        app.launch()

        app.tabBars.buttons["Built-in"].tap()
        verifyNotices(in: app, errorMessage: "Check your connection.")
    }

    @MainActor
    func testCustomButtonsShowAndQueueNotices() {
        let app = XCUIApplication()
        app.launch()

        app.tabBars.buttons["Custom"].tap()
        verifyNotices(in: app, errorMessage: "Try saving again.")
    }

    @MainActor
    func testSaveFromSheetExposesBothOutcomes() {
        let app = XCUIApplication()
        app.launch()
        app.tabBars.buttons["Built-in"].tap()
        app.buttons["New note"].tap()
        let save = app.buttons["Save note"]
        save.tap()
        XCTAssertTrue(app.staticTexts["Save failed"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts[emptyNoteMessage].exists)
        let dismiss = app.buttons["Dismiss"]
        XCTAssertTrue(dismiss.isHittable)
        dismiss.tap()

        let field = app.textFields["Note text"]
        field.tap()
        field.typeText("Shopping list")
        save.tap()
        let success = app.staticTexts["Note saved"]
        XCTAssertTrue(success.waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["Saved on this device."].exists)
        XCTAssertTrue(dismiss.isHittable)
        XCTAssertTrue(success.waitForNonExistence(timeout: 8))
        XCTAssertTrue(app.staticTexts["Shopping list"].exists)
        app.buttons["Close"].tap()
        XCTAssertTrue(app.buttons["New note"].waitForExistence(timeout: 3))
    }

    @MainActor
    func testLongSheetErrorAdaptsToDynamicType() {
        let categories: [UIContentSizeCategory] = [.large, .accessibilityLarge]
        var standardHeight: CGFloat = 0
        for category in categories {
            let app = XCUIApplication()
            app.launchArguments = ["-UIPreferredContentSizeCategoryName", category.rawValue]
            app.launch()
            app.buttons["New note"].tap()
            app.buttons["Save note"].tap()

            let message = app.staticTexts[emptyNoteMessage]
            XCTAssertTrue(message.waitForExistence(timeout: 3))
            XCTAssertGreaterThanOrEqual(message.frame.minX, app.frame.minX + 16)
            XCTAssertLessThanOrEqual(message.frame.maxX, app.frame.maxX - 16)
            XCTAssertTrue(app.frame.contains(message.frame))
            let screenshot = XCTAttachment(screenshot: app.screenshot())
            screenshot.name = "Sheet error - " + category.rawValue
            screenshot.lifetime = .keepAlways
            add(screenshot)
            if category == .large {
                standardHeight = message.frame.height
            } else {
                XCTAssertGreaterThan(message.frame.height, standardHeight)
            }
            app.buttons["Dismiss"].tap()
            XCTAssertTrue(message.waitForNonExistence(timeout: 3))
            app.terminate()
        }
    }

    @MainActor
    private func verifyNotices(in app: XCUIApplication, errorMessage: String) {
        let success = app.staticTexts["Changes saved"]
        let error = app.staticTexts["Save failed"]
        let dismiss = app.buttons["Dismiss"]

        app.buttons["Show success"].tap()
        XCTAssertTrue(success.waitForExistence(timeout: 3))
        XCTAssertLessThan(success.frame.midY, app.frame.midY)
        XCTAssertTrue(success.waitForNonExistence(timeout: 8))

        app.buttons["Show error"].tap()
        XCTAssertTrue(error.waitForExistence(timeout: 3))
        XCTAssertLessThan(error.frame.midY, app.frame.midY)
        XCTAssertTrue(app.staticTexts[errorMessage].exists)
        dismiss.tap()
        XCTAssertTrue(error.waitForNonExistence(timeout: 3))

        app.buttons["Queue both"].tap()
        XCTAssertTrue(success.waitForExistence(timeout: 3))
        XCTAssertFalse(error.exists)
        XCTAssertTrue(error.waitForExistence(timeout: 8))
        XCTAssertFalse(success.exists)
        let start = app.staticTexts[errorMessage].coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        start.press(forDuration: 0.1, thenDragTo: start.withOffset(CGVector(dx: 0, dy: 100)))
        XCTAssertTrue(error.exists)

        let top = app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: start.screenPoint.x, dy: 3))
        start.press(forDuration: 0.1, thenDragTo: top)
        XCTAssertTrue(error.waitForNonExistence(timeout: 3))
    }
}
