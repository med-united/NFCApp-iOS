//
//  PhoneVerificationView.swift
//  NFCApp
//
//  Created by Beatriz on 28/05/2024.
//

import Foundation
import SwiftUI
import Broker

struct PhoneVerificationView: View {
    @EnvironmentObject var webSocketClientManager: WebSocketClientManager
    
    @State private var phoneNumber: String = ""
    @State private var verificationCode: String = ""
    @State private var isShowingVerificationCodeInput = false
    @State private var isVerified = false
    
    var body: some View {
        VStack {
            Spacer().frame(height: 20)
            
            Image("insert_phone")
                .resizable()
                .scaledToFit()
                .frame(width: 180, height: 180)
            
            Spacer().frame(height: 20)
            
            Text("SCHRITT 2")
                .font(.headline)
                .foregroundColor(.accentColor)
            
            Text("Telefonnummer eingeben")
                .font(.title)
                .fontWeight(.bold)
                .padding(.bottom, 5)
                .padding(.top, 10)
            
            Text("Aus Sicherheitsgründen benötigen wir Ihre Telefonnummer um Ihnen ein Einmalpasswort für die Nutzung von Card Link zu zuschicken. Dieses ermöglicht die Nutzung von CardLink für 15 Minuten mit maximal 10 Gesundheitskarten.")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
            
            Spacer().frame(height: 20)
            
            TextField("Telefonnummer", text: $phoneNumber)
                .keyboardType(.phonePad)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding(.horizontal)
            
            Spacer().frame(height: 20)
            
            Button(action: {
                sendRequestSMSCodeMessage()
                isShowingVerificationCodeInput.toggle()
            }) {
                Text("Weiter")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.accentColor)
                    .cornerRadius(10)
                    .padding(.horizontal)
            }
            Spacer()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                LogoNavigationBarItem()
            }
        }
        .sheet(isPresented: $isShowingVerificationCodeInput) {
            VerificationCodeInputView(verificationCode: $verificationCode, isShowingVerificationCodeInput: $isShowingVerificationCodeInput) {
                verifySMSCode($0)
            }
        }
        .navigationDestination(isPresented: $isVerified) {
            InsertCanNumberView()
                .environmentObject(webSocketClientManager)
        }
    }
    
    private func sendRequestSMSCodeMessage() {
        webSocketClientManager.cardSessionId = UUID().uuidString
        
        let payloadDict: [String: String] = [
            "senderId": "cardlink",
            "textTemplate": "Bitte geben Sie in der CardLink App folgenden Code ein: {0}",
            "phoneNumber": phoneNumber,
            "textReassignmentTemplate": "Ihre Gesundheitskarte {0} wurde der Telefonnummer {1} neu zugeordnet. Wenn Sie diese Telefonnummer kennen, ist alles in Ordnung. Wenn Ihre Karte gestohlen wurde, lassen Sie diese bitte von Ihrer Versicherung sperren."
        ]
        
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: payloadDict, options: [])
            if let jsonString = String(data: jsonData, encoding: .utf8) {
                print(jsonString)
            }
            let base64Encoded = jsonData.base64EncodedString()
            
            let requestSMSCodeMessage = """
                        [
                            {
                                "type": "requestSMSCode",
                                "payload": "\(base64Encoded)"
                            },
                            "\(webSocketClientManager.cardSessionId!)"
                        ]
                        """
            
            print(requestSMSCodeMessage)
            webSocketClientManager.send(requestSMSCodeMessage) {
                print("SUCCESSFULLY SENT REQUESTSMSCODE MESSAGE")
            }
        } catch {
            print("Failed to serialize JSON: \(error)")
        }
    }
    
    private func verifySMSCode(_ code: String) {
        
        let payloadDict = ["smsCode": code]
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: payloadDict, options: [])
            if let jsonString = String(data: jsonData, encoding: .utf8) {
                print(jsonString)
            }
            let base64Encoded = jsonData.base64EncodedString()
            
            let confirmSMSCodeMessage = """
                        [
                            {
                                "type": "confirmSMSCode",
                                "payload": "\(base64Encoded)"
                            },
                            "\(webSocketClientManager.cardSessionId!)"
                        ]
                        """
            
            print(confirmSMSCodeMessage)
            webSocketClientManager.send(confirmSMSCodeMessage) {
                print("SUCCESSFULLY SENT CONFIRMSMSCODE MESSAGE")
            }
            if verificationCode == "12345" {
                print("SMS code verified.")
                isVerified = true
                isShowingVerificationCodeInput = false
            } else {
                print("Invalid SMS code. Please enter the correct code.")
            }
        } catch {
            print("Failed to serialize JSON: \(error)")
        }
    }
}

struct VerificationCodeInputView: View {
    @Binding var verificationCode: String
    @Binding var isShowingVerificationCodeInput: Bool
    var onSubmit: (String) -> Void
    
    var body: some View {
        VStack {
            Text("Enter Verification Code")
                .font(.headline)
                .padding(.bottom, 10)
            
            TextField("Verification Code", text: $verificationCode)
                .multilineTextAlignment(.center)
                .keyboardType(.numberPad)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding(.horizontal)
            
            Button("Bestätigen") {
                print("Verification code submitted: \(verificationCode)")
                onSubmit(verificationCode)
            }
            .padding()
            .foregroundColor(.white)
            .background(Color.accentColor)
            .cornerRadius(10)
            .padding(.horizontal)
            
            Spacer()
        }
        .padding()
    }
}

struct PhoneVerificationView_Previews: PreviewProvider {
    static var previews: some View {
        PhoneVerificationView().environmentObject(MockWebSocketClientManager())
    }
}
