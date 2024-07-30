//
//  StartViewTests.swift
//  NFCAppUnitTests
//
//  Created by Beatriz on 24/07/2024.
//

import XCTest
import WebSocket
@testable import NFCApp

class StartViewModelTests: XCTestCase {
    
    func testInitialState() {
        let viewModel = StartViewModel()
        
        XCTAssertTrue(viewModel.isShowingPopup)
        XCTAssertEqual(viewModel.selectedStringIndex, 0)
        XCTAssertEqual(viewModel.webSocketUrl, "")
        XCTAssertFalse(viewModel.webSocketClientManager.isConnected)
        XCTAssertNil(viewModel.showSuccessMessage)
        XCTAssertFalse(viewModel.navigateToPhoneVerificationView)
    }
    
    func testButtonAction() {
        let viewModel = StartViewModel()
        
        viewModel.showSuccessMessage = true
        viewModel.buttonAction()
        
        XCTAssertTrue(viewModel.navigateToPhoneVerificationView)
        
        viewModel.showSuccessMessage = false
        viewModel.buttonAction()
        
        XCTAssertTrue(viewModel.isShowingPopup)
    }
}
