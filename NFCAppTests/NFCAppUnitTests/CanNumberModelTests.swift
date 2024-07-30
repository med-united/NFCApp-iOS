//
//  InsertCanNumberViewTests.swift
//  NFCAppUnitTests
//
//  Created by Beatriz on 25/07/2024.
//

import XCTest
@testable import NFCApp

class CanNumberModelTests: XCTestCase {
    
    var canNumberModel: CanNumberModel!
    
    override func setUpWithError() throws {
        canNumberModel = CanNumberModel()
    }
    
    func testInitialState() throws {
        XCTAssertEqual(canNumberModel.digits, ["", "", "", "", "", ""])
        XCTAssertEqual(canNumberModel.canNumber, "")
        XCTAssertFalse(canNumberModel.isCANComplete)
    }
    
    func testCanNumberUpdate() throws {
        canNumberModel.digits = ["1", "2", "3", "4", "5", "6"]
        XCTAssertEqual(canNumberModel.canNumber, "123456")
        XCTAssertTrue(canNumberModel.isCANComplete)
    }
    
    func testPartialCanNumber() throws {
        canNumberModel.digits = ["1", "2", "3"]
        XCTAssertEqual(canNumberModel.canNumber, "123")
        XCTAssertFalse(canNumberModel.isCANComplete)
    }
    
    func testMoveToNextTextField() throws {
        XCTAssertEqual(canNumberModel.moveToNextTextField(currentIndex: 0, digitsCount: 6), 1)
        XCTAssertEqual(canNumberModel.moveToNextTextField(currentIndex: 5, digitsCount: 6), nil)
        XCTAssertNil(canNumberModel.moveToNextTextField(currentIndex: -1, digitsCount: 6))
        XCTAssertNil(canNumberModel.moveToNextTextField(currentIndex: 6, digitsCount: 6))
    }
    
    func testMoveToNextTextFieldWithPartialInput() throws {
        canNumberModel.digits = ["1", "", "3", "", "5", ""]
        XCTAssertEqual(canNumberModel.moveToNextTextField(currentIndex: 1, digitsCount: 6), 2)
        XCTAssertEqual(canNumberModel.moveToNextTextField(currentIndex: 3, digitsCount: 6), 4)
    }
    
    func testDigitsUpdateUpdatesCanNumber() throws {
        canNumberModel.digits = ["1", "2", "3", "", "", ""]
        XCTAssertEqual(canNumberModel.canNumber, "123")
        
        canNumberModel.digits[3] = "4"
        XCTAssertEqual(canNumberModel.canNumber, "1234")
    }
    
    func testIsCANCompleteFlag() throws {
        canNumberModel.digits = ["1", "2", "3"]
        XCTAssertFalse(canNumberModel.isCANComplete)
        
        canNumberModel.digits = ["1", "2", "3", "4", "5", "6"]
        XCTAssertTrue(canNumberModel.isCANComplete)
    }
}
