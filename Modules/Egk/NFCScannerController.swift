//
//  NFCScannerController.swift
//  Egk
//
//  Created by Beatriz on 15/05/2024.
//

import CardReaderProviderApi
import Combine
import CoreNFC
import Foundation
import GemCommonsKit
import HealthCardAccess
import HealthCardControl
import Helper
import NFCCardReaderProvider

public class NFCScannerController: ScannerController {
    public enum Error: Swift.Error, LocalizedError {
        case cardError(NFCHealthCardSessionError)
        case invalidCanOrPinFormat
        case unsupportedTag
        case wrongCAN
        
        public var errorDescription: String? {
            switch self {
            case let .cardError(error):
                return error.localizedDescription
            case .invalidCanOrPinFormat:
                return "Invalid CAN or PIN format"
            case .unsupportedTag:
                return "UnsupportedTag"
            case .wrongCAN:
                return "WRONG CAN"
            }
        }
    }
    
    @MainActor
    @Published
    private var pState: ViewState<Bool, Swift.Error> = .idle
    var state: Published<ViewState<Bool, Swift.Error>>.Publisher {
        $pState
    }
    
    var cancellable: AnyCancellable?
    
    @MainActor
    func dismissError() async {
        if pState.error != nil {
            pState = .idle
        }
    }
    
    let messages = NFCHealthCardSession<Data>.Messages(
        discoveryMessage: NSLocalizedString("Warten auf die Platzierung der Karte", comment: ""),
        connectMessage: NSLocalizedString("connectMessage", comment: ""),
        secureChannelMessage: NSLocalizedString("Sichere Sitzung eingerichtet", comment: ""),
        noCardMessage: NSLocalizedString("noCardMessage", comment: ""),
        multipleCardsMessage: NSLocalizedString("multipleCardsMessage", comment: ""),
        unsupportedCardMessage: NSLocalizedString("unsupportedCardMessage", comment: ""),
        connectionErrorMessage: NSLocalizedString("connectionErrorMessage", comment: "")
    )
    
    func readEgkData(can: String) async -> (Data?, String?) {
        if case .loading = await pState { return (nil, nil) }
        Task { @MainActor in
            self.pState = .loading(nil)
        }
        
        var cardSessionId: String? = nil
        
        guard let nfcHealthCardSession = NFCHealthCardSession(messages: messages, can: can, operation: { session in
            let cEgkAutCVCE256Length = 0x00DE
            
            var resultDict = [String: String]()
            
            func transmitAndStoreResult(command: HealthCardCommand, tagName: String) async throws {
                let response = try await command.transmitAsync(to: session.card)
                if let base64String = response.data?.base64EncodedString() {
                    resultDict[tagName] = base64String
                }
            }
            
            cardSessionId = UUID().uuidString
            resultDict["cardSessionId"] = cardSessionId
            
            resultDict["client"] = "COM"
            
            try await transmitAndStoreResult(
                command: try HealthCardCommand.Read.readFileCommand(
                    with: EgkFileSystem.EF.gdo.sfid!,
                    ne: cEgkAutCVCE256Length,
                    offset: 0
                ),
                tagName: "gdo"
            )
            try await transmitAndStoreResult(
                command: try HealthCardCommand.Read.readFileCommand(
                    with: EgkFileSystem.EF.atr.sfid!,
                    ne: cEgkAutCVCE256Length,
                    offset: 0
                ),
                tagName: "atr"
            )
            try await transmitAndStoreResult(
                command: try HealthCardCommand.Read.readFileCommand(
                    with: EgkFileSystem.EF.version2.sfid!,
                    ne: cEgkAutCVCE256Length,
                    offset: 0
                ),
                tagName: "cardVersion"
            )
            try await transmitAndStoreResult(
                command: try HealthCardCommand.Read.readFileCommand(
                    with: EgkFileSystem.EF.cEgkAutCVCE256.sfid!,
                    ne: cEgkAutCVCE256Length,
                    offset: 0
                ),
                tagName: "cvcAuth"
            )
            try await transmitAndStoreResult(
                command: try HealthCardCommand.Read.readFileCommand(
                    with: EgkFileSystem.EF.cCaEgkCsE256.sfid!,
                    ne: cEgkAutCVCE256Length,
                    offset: 0
                ),
                tagName: "cvcCA"
            )
            
            let eSign = EgkFileSystem.DF.ESIGN
            let selectEsignCommand = HealthCardCommand.Select.selectFile(with: eSign.aid)
            _ = try await selectEsignCommand.transmitAsync(to: session.card)
            
            try await transmitAndStoreResult(
                command: try HealthCardCommand.Read.readFileCommand(
                    with: EgkFileSystem.EF.esignCChAutR2048.sfid!,
                    ne: 0x076C - 1,
                    offset: 0
                ),
                tagName: "x509AuthRSA"
            )
            try await transmitAndStoreResult(
                command: try HealthCardCommand.Read.readFileCommand(
                    with: EgkFileSystem.EF.esignCChAutE256.sfid!,
                    ne: 0x076C - 1,
                    offset: 0
                ),
                tagName: "x509AuthECC"
            )
            
            //session.updateAlert(message: NSLocalizedString("nfc_txt_msg_signing", comment: ""))
            
            session.updateAlert(message: NSLocalizedString("Success", comment: ""))
            
            let jsonData = try JSONSerialization.data(withJSONObject: resultDict, options: [])
            if let jsonString = String(data: jsonData, encoding: .utf8) {
                print(jsonString)
            }
            return jsonData
        })
        else {
            Task { @MainActor in self.pState = .error(NFCHealthCardSessionError.couldNotInitializeSession) }
            return (nil, nil)
        }
        
        let readEgkData: Data
        do {
            readEgkData = try await nfcHealthCardSession.executeOperation()
        } catch let error as NFCHealthCardSessionError {
            Task { @MainActor in
                switch error {
                case .wrongCAN:
                    self.pState = .error(NFCScannerController.Error.wrongCAN)
                case .unsupportedTag:
                    self.pState = .error(NFCScannerController.Error.unsupportedTag)
                default:
                    self.pState = .error(NFCScannerController.Error.cardError(error))
                }
            }
            nfcHealthCardSession.invalidateSession(with: error.localizedDescription)
            return (nil, cardSessionId)
        } catch {
            Task { @MainActor in self.pState = .error(error) }
            nfcHealthCardSession.invalidateSession(with: error.localizedDescription)
            return (nil, cardSessionId)
        }
        
        return (readEgkData, cardSessionId)
    }
}
