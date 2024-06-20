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
import Broker

struct CardScanView: View {
    @EnvironmentObject var webSocketClientManager: WebSocketClientManager
    var canNumber: String
    let cardReaderManager = CardReaderManager()
    @State var correlationId: String
    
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
        .onReceive(NotificationCenter.default.publisher(for: .didReceiveSendAPDU)) { notification in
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
                        print("Card Session ID: \(cardSessionId)")
                        print("APDU: \(apdu)")
                        
                        let apduCommand: [String: Any] = ["payload": apdu]
                        NotificationCenter.default.post(name: .sendCommandReceived, object: apduCommand)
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
        .onReceive(NotificationCenter.default.publisher(for: .receivedFirstSendAPDUResponse)) { notification in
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
    static let sendCommandReceived = Notification.Name("sendCommandReceived")
    static let egkDataReceived = Notification.Name("egkDataReceived")
    static let didReceiveSendAPDU = Notification.Name("didReceiveSendAPDU")
    static let receivedFirstSendAPDUResponse = Notification.Name("receivedFirstSendAPDUResponse")
}

struct CardScanView_Previews: PreviewProvider {
    static var previews: some View {
        CardScanView(canNumber: "123456", correlationId: "a1b2c3d4e5").environmentObject(MockWebSocketClientManager())
    }
}

