//
//  NFCApp_iOSUITests.swift
//  NFCApp-iOSUITests
//
//  Created by Beatriz Correia on 18/04/2024.
//

import XCTest

final class NFCAppUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    func testInitialUIState() {
        
        let popupText = app.staticTexts["Wählen Sie die zu verwendende Cardlink WebSocket-Verbindung:"]
        let exists = NSPredicate(format: "exists == 1")

        expectation(for: exists, evaluatedWith: popupText, handler: nil)
        waitForExpectations(timeout: 20, handler: nil)

        XCTAssertTrue(popupText.exists, "Message on Popup not present")

        if popupText.exists {
            print("Message on Popup found: \(popupText.label)")
        } else {
            print("Message on Popup not found")
        }
    }

    func testSelectWebSocketOption() {

        let staticText = app.staticTexts["Wählen Sie die zu verwendende Cardlink WebSocket-Verbindung:"]
        XCTAssertTrue(staticText.exists, "The popup text is not displayed")

        let firstButton = app.buttons["CardlinkOptionListElement_0"]
        
        let maxAttempts = 5
        var attempts = 0
        var buttonTapped = false

        while attempts < maxAttempts {
            if firstButton.exists && firstButton.isHittable {
                print("Attempt \(attempts + 1): Tapping button with text: \(firstButton.label)")
                firstButton.tap()
                buttonTapped = true
                break
            } else {
                app.swipeUp()
                attempts += 1
                sleep(1)
            }
        }
        
        XCTAssertTrue(buttonTapped, "Failed to tap the first button after \(maxAttempts) attempts")
    }
}

extension XCUIElement {
    func scrollToElement() {
        while !self.isHittable {
            XCUIApplication().swipeUp()
        }
    }
}
