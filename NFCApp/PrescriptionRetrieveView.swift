//
//  PrescriptionRetrieveView.swift
//  NFCApp
//
//  Created by Beatriz on 31/05/2024.
//

import Foundation
import SwiftUI

struct PrescriptionRetrieveView: View {
    @State private var navigateToPrescriptionRedeemView = false
    @State private var prescriptions: [Prescription] = []
    
    var body: some View {
        VStack {
            Spacer().frame(height: 50)
            
            Image("erezept_website_anzeigen")
                .resizable()
                .scaledToFit()
                .frame(width: 180, height: 180)
            
            Spacer().frame(height: 20)
            
            Text("SCHRITT 5")
                .font(.headline)
                .foregroundColor(.accentColor)
            
            Text("E-Rezept anzeigen")
                .font(.title)
                .fontWeight(.bold)
                .padding(.bottom, 5)
                .padding(.top, 10)
            
            Text("Möchten Sie jetzt Ihre Rezepte anzeigen?")
                .font(.subheadline)
                .foregroundColor(.gray)
            
            Button(action: {
                navigateToPrescriptionRedeemView = true
            }) {
                Label("E-Rezepte anzeigen", systemImage: "eye")
                    .padding()
                    .frame(maxWidth: .infinity)
                    .foregroundColor(.white)
                    .background(Color.accentColor)
                    .cornerRadius(10)
            }
            .padding()
            /*.navigationDestination(isPresented: $navigateToPrescriptionRedeemView) {
                PrescriptionRedeemView(prescriptions: prescriptions)
            }*/
            
            Spacer()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                LogoNavigationBarItem()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .receivedERezeptBundlesFromAVS)) { notification in
            if let userInfo = notification.object as? [String: Any],
               let base64Payload = userInfo["payload"] as? String {
                if let decodedPayload = decodeBase64String(base64Payload) {
                    print(decodedPayload)
                    //prescriptions = parseXmlPrescriptions(xmlString: decodedPayload)
                }
            }
        }
    }
}

func decodeBase64String(_ base64String: String) -> String? {
    if let data = Data(base64Encoded: base64String) {
        return String(data: data, encoding: .utf8)
    }
    return nil
}

struct Prescription: Hashable {
    let prescriptionId: String
    let accessCode: String
}

extension Notification.Name {
    static let receivedERezeptBundlesFromAVS = Notification.Name("receivedERezeptBundlesFromAVS")
}

struct PrescriptionRetrieveView_Previews: PreviewProvider {
    static var previews: some View {
        PrescriptionRetrieveView()
    }
}
