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
        .onReceive(NotificationCenter.default.publisher(for: .didReceiveSendAPDU)) { notification in
            if let info = notification.object as? [String: String],
               let payload = info["payload"],
               let correlationId = info["correlationId"] {
                print("Payload from sendAPDU message: \(payload)")
                print("Correlation ID from sendAPDU message: \(correlationId)")
            } else {
                print("Failed to extract payload and correlationId from notification.")
            }
        }
    }
    
    func startCardScan() {
        Task {
            let cardReaderManager = CardReaderManager()
            do {
                let cardData = try await cardReaderManager.scanCard(canNumber: canNumber, cardSessionId: webSocketClientManager.cardSessionId!)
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
                
            } catch {
                print("[ERROR] Failed to scan card: \(error)")
            }
        }
    }
}

struct CardScanView_Previews: PreviewProvider {
    static var previews: some View {
        CardScanView(canNumber: "123456").environmentObject(MockWebSocketClientManager())
    }
}

