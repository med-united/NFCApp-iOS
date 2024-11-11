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

struct CardScanView: View {
    @EnvironmentObject var webSocketClientManager: WebSocketClientManager
    var canNumber: String
    let cardReaderManager = CardReaderManager()
    @State var correlationId: String
    @State var navigateToPrescriptionRetrieveView = false
    
    var body: some View {
        VStack {
            Image("kartenverbindung_framed")
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 400)
                .padding(.bottom, 20)
            
            Text("SCHRITT 4")
                .font(.headline)
                .foregroundColor(Color(UIColor(red: 228/255, green: 50/255, blue: 44/255, alpha: 1.0)))
            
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
                    .background(Color(UIColor(red: 228/255, green: 50/255, blue: 44/255, alpha: 1.0)))
                    .cornerRadius(10)
            }
            .padding(.top, 10)
            .navigationDestination(isPresented: $navigateToPrescriptionRetrieveView) {
                PrescriptionRetrieveView()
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
        .onReceive(NotificationCenter.default.publisher(for: .receivedFirstSendAPDU)) { notification in
            if let info = notification.object as? [String: String],
               let payload = info["payload"],
               let receivedCorrelationId = info["correlationId"] {
                correlationId = receivedCorrelationId
                print("Payload from sendAPDU message: \(payload)")
                print("CorrelationID from sendAPDU message: \(correlationId)")
                
                if let data = Data(base64Encoded: payload),
                   let payloadString = String(data: data, encoding: .utf8) {
                    if let payloadJson = try? JSONSerialization.jsonObject(with: Data(payloadString.utf8), options: []) as? [String: Any],
                       let cardSessionId = payloadJson["cardSessionId"] as? String,
                       let apdu = payloadJson["apdu"] as? String {
                        
                        let apduCommand: [String: Any] = ["payload": apdu]
                        NotificationCenter.default.post(name: .sendFirstSendAPDUCommandReceived, object: apduCommand)
                    } else {
                        print("Failed to parse the payload JSON.")
                    }
                } else {
                    print("Failed to decode the base64 payload.")
                }
            } else {
                print("Failed to extract payload and correlationId from notification.")
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .receivedSecondSendAPDU)) { notification in
            if let info = notification.object as? [String: String],
               let payload = info["payload"],
               let receivedCorrelationId = info["correlationId"] {
                correlationId = receivedCorrelationId
                
                if let data = Data(base64Encoded: payload),
                   let payloadString = String(data: data, encoding: .utf8) {
                    if let payloadJson = try? JSONSerialization.jsonObject(with: Data(payloadString.utf8), options: []) as? [String: Any],
                       let cardSessionId = payloadJson["cardSessionId"] as? String,
                       let apdu = payloadJson["apdu"] as? String {
                        
                        let apduCommand: [String: Any] = ["payload": apdu]
                        NotificationCenter.default.post(name: .sendSecondSendAPDUCommandReceived, object: apduCommand)
                    } else {
                        print("Failed to parse the payload JSON.")
                    }
                } else {
                    print("Failed to decode the base64 payload.")
                }
            } else {
                print("Failed to extract payload and correlationId from notification.")
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .receivedFirstSendAPDUResponse))
        { notification in
            if let firstSendAPDUResponseData = notification.object as? Data {
                let base64Encoded = firstSendAPDUResponseData.base64EncodedString()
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
        .onReceive(NotificationCenter.default.publisher(for: .receivedSecondSendAPDUResponse))
        { notification in
            if let secondSendAPDUResponseData = notification.object as? Data {
                let base64Encoded = secondSendAPDUResponseData.base64EncodedString()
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
                    navigateToPrescriptionRetrieveView = true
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
    static let sendFirstSendAPDUCommandReceived = Notification.Name("sendFirstSendAPDUCommandReceived")
    static let sendSecondSendAPDUCommandReceived = Notification.Name("sendSecondSendAPDUCommandReceived")
    static let egkDataReceived = Notification.Name("egkDataReceived")
    static let receivedFirstSendAPDU = Notification.Name("receivedFirstSendAPDU")
    static let receivedSecondSendAPDU = Notification.Name("receivedSecondSendAPDU")
    static let receivedFirstSendAPDUResponse = Notification.Name("receivedFirstSendAPDUResponse")
    static let receivedSecondSendAPDUResponse = Notification.Name("receivedSecondSendAPDUResponse")
}

struct CardScanView_Previews: PreviewProvider {
    static var previews: some View {
        CardScanView(canNumber: "123456", correlationId: "a1b2c3d4e5").environmentObject(MockWebSocketClientManager())
    }
}
