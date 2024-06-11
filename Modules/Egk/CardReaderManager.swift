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
    
    public func scanCard(canNumber: String, cardSessionId: String) async throws -> Data {
        let cardData = await nfcScannerController.readEgkData(can: canNumber, cardSessionId: cardSessionId)
        
        guard let cardData = cardData else {
            throw NFCHealthCardSessionError.couldNotInitializeSession
        }
        
        return cardData
    }
    
    public func sendCommand(apdu: String) async {
        print("apdu received by sendCommand:")
        print(apdu)

        guard let data = Data(base64Encoded: apdu) else {
            fatalError("Invalid base64 string")
        }

        let apduMessage = [UInt8](data)
        do {
            let commandApdu = try unwrapCommandApdu(apduMessage: apduMessage)
            
            print("Unwrapped APDU Command: \(commandApdu)")
            print("Unwrapped APDU DATA Base64: \(commandApdu.data?.base64EncodedString())")
            print("Unwrapped APDU BYTES Base64: \(commandApdu.bytes.base64EncodedString())")
              
            let cardData = await nfcScannerController.sendCommand(command: commandApdu)
            
            guard let cardData = cardData else {
                throw NFCHealthCardSessionError.couldNotInitializeSession
            }
            
        } catch {
            print("NOT WORKING :( \(error)")
        }
    }
    
    func byteArray(from string: String, using encoding: String.Encoding = .utf8) -> Data {
        let data = string.data(using: encoding)!
        return data
    }
    
    public func unwrapCommandApdu(apduMessage: [UInt8]) throws -> APDU.Command {
        let apduData = Message.getAPDUData(body: apduMessage)
        let commandApdu: APDU.Command
        if !apduData.isEmpty {
            let ne: Int? = (apduMessage[0] == 0x00 && apduMessage[1] == 0x88 && (apduMessage.count - 6) == Message.getAPDULength(apduData: apduMessage)) ? Int(apduMessage[apduMessage.count - 1]) : nil
            commandApdu = try APDU.Command(cla: apduMessage[0], ins: apduMessage[1], p1: apduMessage[2], p2: apduMessage[3], data: Data(apduData), ne: ne)
        } else if apduMessage.count == 4 {
            commandApdu = try APDU.Command(cla: apduMessage[0], ins: apduMessage[1], p1: apduMessage[2], p2: apduMessage[3])
        } else {
            let ne: Int = apduMessage.count == 5 ? Message.expectedLength(apdu: apduMessage) : APDU.expectedLengthWildcardExtended
            commandApdu = try APDU.Command(cla: apduMessage[0], ins: apduMessage[1], p1: apduMessage[2], p2: apduMessage[3], ne: ne)
        }
        return commandApdu
    }
}
