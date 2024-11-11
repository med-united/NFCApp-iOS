//
//  PrescriptionRetrieveView.swift
//  NFCApp
//
//  Created by Beatriz on 31/05/2024.
//

import Foundation
import SwiftUI
import DataParsing

struct PrescriptionRetrieveView: View {
    @State private var navigateToPrescriptionRedeemView = false
    @State private var prescriptions: [PrescriptionToken] = []
    @State private var bundles: [PrescriptionBundle] = []
    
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
                .foregroundColor(Color(UIColor(red: 228/255, green: 50/255, blue: 44/255, alpha: 1.0)))
            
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
                    .background(Color(UIColor(red: 228/255, green: 50/255, blue: 44/255, alpha: 1.0)))
                    .cornerRadius(10)
            }
            .padding()
            .navigationDestination(isPresented: $navigateToPrescriptionRedeemView) {
                PrescriptionRedeemView(prescriptions: prescriptions, bundles: bundles)
            }
            
            Spacer()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                LogoNavigationBarItem()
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
}

extension Notification.Name {
    static let receivedERezeptTokensFromAVS = Notification.Name("receivedERezeptTokensFromAVS")
    static let receivedERezeptBundlesFromAVS = Notification.Name("receivedERezeptBundlesFromAVS")
}

struct PrescriptionRetrieveView_Previews: PreviewProvider {
    static var previews: some View {
        PrescriptionRetrieveView()
    }
}
