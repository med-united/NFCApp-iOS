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
    
    public init() async {
        let nfcSession = NFCHealthCardSession(
            messages: NFCHealthCardSession.Messages(
                discoveryMessage: "Hold your iPhone near the health card",
                connectMessage: "Initializing...",
                secureChannelMessage: "Establishing secure connection...",
                noCardMessage: "No card detected. Please try again.",
                multipleCardsMessage: "Multiple cards detected. Please present only one card.",
                unsupportedCardMessage: "Unsupported card. Please use a valid health card.",
                connectionErrorMessage: "An error occurred during connection. Please try again."
            ),
            can: "634344",
            operation: { session in session.updateAlert(message: NSLocalizedString("nfc_txt_msg_read_aut_certificate", comment: "-.-.-.-.-.-"))
                let outcome = try await session.card.readAutCertificateAsync()
                return outcome
            })
        
        do {
            let outcome = try await nfcSession?.executeOperation()
        } catch let error {
            print("error")
        }
    }
    
}
