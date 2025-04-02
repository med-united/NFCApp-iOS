//
//  CardScanView.swift
//  NFCApp
//
//  Created by Beatriz on 08/05/2024.
//

import Foundation
import SwiftUI
import CoreNFC
import Egk
import WebSocket
import DataParsing

struct CardScanView: View {
    @EnvironmentObject var webSocketClientManager: WebSocketClientManager
    var canNumber: String
    let cardReaderManager = CardReaderManager()
    @State var correlationId: String
    @State var navigateToPrescriptionRedeemView = false
    
    @State private var prescriptions: [PrescriptionToken] = []
    @State private var bundles: [PrescriptionBundle] = []
    
    var body: some View {
        VStack {
            Image("kartenverbindung_framed")
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 400)
                .padding(.bottom, 20)
            
            Text("SCHRITT 4")
                .font(.headline)
                .foregroundColor(.accentColor)
            
            Text("Karte scannen")
                .font(.title)
                .fontWeight(.bold)
                .padding(.bottom, 5)
                .padding(.top, 10)
            
            Text("Bitte Gesundheitskarte hinten auf das Handy legen")
                .font(.subheadline)
                .foregroundColor(.gray)
                .padding(.bottom, 5)
                .multilineTextAlignment(.center)
            
            Button(action: {
                startCardScan()
            }) {
                Label("Karte verbinden", systemImage: "person.text.rectangle")
                    .padding()
                    .foregroundColor(.white)
                    .background(Color.accentColor)
                    .cornerRadius(10)
            }
            .padding(.top, 10)
            .navigationDestination(isPresented: $navigateToPrescriptionRedeemView) {
                PrescriptionRedeemView(prescriptions: prescriptions, bundles: bundles)
            }
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                LogoNavigationBarItem()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onReceive(NotificationCenter.default.publisher(for: .egkDataReceived)) { notification in
            if let cardData = notification.object as? Data {
                let base64Encoded = cardData.base64EncodedString()
                
                let newUUID = UUID().uuidString
                let registerEgkMessage = """
                [
                    {
                        "type": "registerEGK",
                        "payload": "\(base64Encoded)"
                    },
                    "\(webSocketClientManager.cardSessionId!)",
                    "\(newUUID)"
                ]
                """
                
                print(registerEgkMessage)
                webSocketClientManager.send(registerEgkMessage) {
                    print("SUCCESSFULLY SENT REGISTEREGK MESSAGE")
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .receivedSendAPDU)) { notification in
            if let info = notification.object as? [String: String],
               let payload = info["payload"],
               let receivedCorrelationId = info["correlationId"] {
                
                correlationId = receivedCorrelationId
                print("Payload from sendAPDU message: \(payload)")
                print("CorrelationID from sendAPDU message: \(correlationId)")
                
                if let data = Data(base64Encoded: payload),
                   let payloadString = String(data: data, encoding: .utf8),
                   let payloadJson = try? JSONSerialization.jsonObject(with: Data(payloadString.utf8), options: []) as? [String: Any],
                   let cardSessionId = payloadJson["cardSessionId"] as? String,
                   let apdu = payloadJson["apdu"] as? String {
                    
                    let apduCommand: [String: Any] = ["payload": apdu]
                    
                    NotificationCenter.default.post(name: .sendAPDUCommandReceived, object: apduCommand)
                } else {
                    print("Failed to parse the payload JSON.")
                }
            } else {
                print("Failed to extract payload and correlationId from notification.")
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .receivedSendAPDUResponse)) { notification in
            if let apduResponseData = notification.object as? Data {
                let base64Encoded = apduResponseData.base64EncodedString()
                let sendApduResponseMessage = """
                [
                    {
                        "type": "sendAPDUResponse",
                        "payload": "\(base64Encoded)"
                    },
                    "\(webSocketClientManager.cardSessionId!)",
                    "\(correlationId)"
                ]
                """
                
                print(sendApduResponseMessage)
                webSocketClientManager.send(sendApduResponseMessage) {
                    print("SUCCESSFULLY SENT SENDAPDURESPONSE MESSAGE")
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .receivedERezeptTokensFromAVS)) { notification in
            if let objectReceived = notification.object as? [String: Any],
               let base64Payload = objectReceived["payload"] as? String {
                
                if let data = Data(base64Encoded: base64Payload),
                   let jsonString = String(data: data, encoding: .utf8),
                   let jsonData = jsonString.data(using: .utf8) {
                    do {
                        if let jsonObject = try JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any],
                           let tokens = jsonObject["tokens"] as? String {
                            print("Tokens content: \(tokens)")
                            prescriptions = TokensParser.parseXmlPrescriptions(xmlString: tokens)
                            
                        } else {
                            print("Failed to extract tokens")
                        }
                    } catch {
                        print("Error parsing JSON: \(error)")
                    }
                } else {
                    print("Failed to convert jsonString to Data")
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .receivedERezeptBundlesFromAVS)) { notification in
            if let objectReceived = notification.object as? [String: Any],
               let base64Payload = objectReceived["payload"] as? String {
                
                if let data = Data(base64Encoded: base64Payload),
                   let jsonString = String(data: data, encoding: .utf8),
                   let jsonData = jsonString.data(using: .utf8) {
                    do {
                        if let jsonObject = try JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any],
                           let bundlesArray = jsonObject["bundles"] as? [String] {
                            
                            for bundleString in bundlesArray {
                                
                                if let bundle = parseXmlBundle(xmlString: bundleString) {
                                    bundles.append(bundle)
                                    
                                    print("Medication Name: \(bundle.medicationName ?? "")")
                                    print("PZN: \(bundle.medicationCode ?? "")")
                                    print("Prescription ID: \(bundle.prescriptionId ?? "")")
                                    print("---")
                                    
                                    NotificationCenter.default.post(name: .stopAPDUStream, object: nil)
                                    
                                    navigateToPrescriptionRedeemView = true
                                } else {
                                    print("Error parsing XML bundle: \(bundleString)")
                                }
                            }
                            
                        } else {
                            print("Failed to extract bundles")
                        }
                    } catch {
                        print("Error parsing JSON: \(error)")
                    }
                } else {
                    print("Failed to convert jsonString to Data")
                }
            }
        }
    }
    
    func startCardScan() {
        Task {
            do {
                _ = try await cardReaderManager.scanCard(canNumber: canNumber, cardSessionId: webSocketClientManager.cardSessionId!)
            } catch {
                print("[ERROR] Failed to scan card: \(error)")
            }
        }
    }
}

extension Notification.Name {
    static let egkDataReceived = Notification.Name("egkDataReceived")
    static let receivedSendAPDU = Notification.Name("receivedSendAPDU")
    static let sendAPDUCommandReceived = Notification.Name("sendAPDUCommandReceived")
    static let receivedSendAPDUResponse = Notification.Name("receivedSendAPDUResponse")
    static let receivedERezeptTokensFromAVS = Notification.Name("receivedERezeptTokensFromAVS")
    static let receivedERezeptBundlesFromAVS = Notification.Name("receivedERezeptBundlesFromAVS")
}

struct CardScanView_Previews: PreviewProvider {
    static var previews: some View {
        CardScanView(canNumber: "123456", correlationId: "a1b2c3d4e5").environmentObject(MockWebSocketClientManager())
    }
}
