//
//  CardReader.swift
//  NFCApp
//
//  Created by Beatriz on 08/05/2024.
//

import Foundation
import CardReaderAccess
import CardReaderProviderApi
import Combine
import GemCommonsKit
import HealthCardAccess
import HealthCardControl
import NFCCardReaderProvider
import CoreNFC

public class CardReaderManager {
    
    private let nfcScannerController: NFCScannerController
        
    public init() {
        self.nfcScannerController = NFCScannerController()
    }
    
    public func scanCard(canNumber: String) async throws -> (Data, String) {
        let (cardData, cardSessionId) = await nfcScannerController.readEgkData(can: canNumber)
        
        guard let cardData = cardData, let cardSessionId = cardSessionId else {
            throw NFCHealthCardSessionError.couldNotInitializeSession
        }
        
        return (cardData, cardSessionId)
    }
}
