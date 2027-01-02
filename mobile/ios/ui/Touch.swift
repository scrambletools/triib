import XCTest

final class Touch: XCTestCase {
    let given = ProcessInfo.processInfo.environment
    let triib = XCUIApplication(bundleIdentifier: "run.triib")
    let system = XCUIApplication(bundleIdentifier: "com.apple.springboard")

    // The pictures are for people, so a busy simulator that can't take one fails nothing.
    override func record(_ issue: XCTIssue) {
        if issue.compactDescription.contains("Failed to get screenshot") {
            print("SHOWN no picture: \(issue.compactDescription)")
        } else {
            super.record(issue)
        }
    }

    func shot(_ name: String) {
        Thread.sleep(forTimeInterval: 0.7)
        let file = URL(fileURLWithPath: "\(given["SHOTS"]!)/\(given["KIND"]!)-\(name).png")
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: file)
    }

    func button(_ name: String) -> XCUIElement {
        let kinds = [XCUIElement.ElementType.button, .switch, .toggle, .checkBox].map(\.rawValue)
        let named = NSPredicate(format: "elementType IN %@ AND label BEGINSWITH %@", kinds, name)
        return triib.descendants(matching: .any).matching(named).firstMatch
    }

    func tell(_ when: String) {
        let labels = triib.descendants(matching: .any).allElementsBoundByIndex.map(\.label)
        print("SHOWN \(when): \(labels.filter { !$0.isEmpty })")
    }

    func sees(_ name: String, _ wait: Double = 20, line: UInt = #line) {
        if !button(name).waitForExistence(timeout: wait) {
            shot("line-\(line)")
            tell("line \(line)")
            XCTFail("no \(name)", line: line)
        }
    }

    func press(_ name: String, line: UInt = #line) {
        sees(name, line: line)
        let found = button(name)
        if found.exists {
            found.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
    }

    func isOn(_ name: String) -> Bool {
        let found = button(name)
        return found.isSelected || found.value as? String == "1"
    }

    func start() {
        triib.launch()
        let allow = system.buttons["Allow"]
        if allow.waitForExistence(timeout: 3) {
            allow.tap()
        }
    }

    func testStorePictures() throws {
        try XCTSkipIf(given["STORE"] == nil)
        continueAfterFailure = false
        start()
        press("Stage Mac")
        sees("The digits match")
        shot("6-pairing")
        press("The digits match")
        sees("FOH console")
        shot("2-devices")
        press("FOH console")
        sees("Connect")
        shot("3-device")
        press("Connect")
        sees("Inputs 1–8")
        shot("4-outputs")
        press("Back")
        press("Back")
        press("Connections")
        sees("Disconnect FOH console")
        shot("1-connections")
        press("Problems")
        press("Settings")
        press("Dark")
        press("Back")
        sees("Problems")
        shot("5-problems")
    }

    func testTheWholeWay() throws {
        try XCTSkipIf(given["STORE"] != nil)
        continueAfterFailure = false
        start()
        sees("Stage rack")
        sees("Studio Mac")
        shot("1-controllers")
        press("Settings")
        // A new simulator can lose its first touch.
        if !button("Dark").waitForExistence(timeout: 5) {
            print("SHOWN the first touch did nothing")
            press("Settings")
        }
        press("Dark")
        shot("1-settings")
        XCTAssertTrue(isOn("Dark"))
        press("Back")
        press("Studio Mac")
        sees("The digits match")
        shot("2-pairing")
        press("The digits match")
        sees("Right speaker")
        shot("3-devices")
        press("Right speaker")
        sees("Identify")
        shot("4-device")
        press("Connect")
        sees("Main mix")
        shot("5-outputs")
        press("Main mix")
        press("Connect anyway")
        sees("Disconnect")
        press("Back")
        press("Connections")
        sees("Disconnect Right speaker")
        shot("6-connections")
        press("Disconnect Left speaker")
        XCTAssertTrue(button("Disconnect Left speaker").waitForNonExistence(timeout: 10))
        press("Problems")
        shot("7-problems")

        press("Studio Mac")
        press("Stage rack")
        press("The digits match")
        sees("Devices")
        sees("Stage rack")
        shot("8-switched")

        triib.terminate()
        start()
        sees("Stage rack")
        sees("Devices")
        press("Stage rack")
        press("Studio Mac")
        sees("Devices")
        XCTAssertFalse(button("The digits match").exists)

        XCUIDevice.shared.press(.home)
        Thread.sleep(forTimeInterval: 8)
        triib.activate()
        press("Connections")
        press("Settings")
        sees("Dark")
        XCTAssertTrue(isOn("Dark"))
        press("System")
        press("Back")
        press("Disconnect Right speaker")
        XCTAssertTrue(button("Disconnect Right speaker").waitForNonExistence(timeout: 15))
        shot("9-back-from-background")
    }
}
