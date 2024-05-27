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
            
            Text("SCHRITT 3")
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
    }
    
    func startCardScan() {
        Task {
            let cardReaderManager = CardReaderManager()
            do {
                let (cardData, cardSessionId) = try await cardReaderManager.scanCard(canNumber: canNumber)

                let base64Encoded = cardData.base64EncodedString()
                let newUUID = UUID().uuidString

                let registerEgk = """
                [
                    {
                        "type": "registerEGK",
                        "payload": "\(base64Encoded)"
                    },
                    "\(cardSessionId)",
                    "\(newUUID)"
                ]
                """

                print(registerEgk)
                webSocketClientManager.send(registerEgk) {
                    print("SUCCESSFULLY SENT REGISTER EGK MESSAGE")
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

