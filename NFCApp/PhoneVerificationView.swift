//
//  PhoneVerificationView.swift
//  NFCApp
//
//  Created by Beatriz on 28/05/2024.
//

import Foundation
import SwiftUI
import WebSocket

struct PhoneVerificationView: View {
    @EnvironmentObject var webSocketClientManager: WebSocketClientManager
    
    @State private var phoneNumber: String = ""
    @State private var verificationCode: String = ""
    @State private var isShowingVerificationCodeInput = false
    @State private var isVerified = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    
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
                if phoneNumber.isEmpty {
                    alertMessage = "Bitte geben Sie Ihre Telefonnummer in das Feld ein, um mit dem Verifizierungsprozess fortzufahren."
                    showAlert = true
                } else {
                    sendRequestSMSCodeMessage()
                    isShowingVerificationCodeInput.toggle()
                }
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
            VerificationCodeInputView(verificationCode: $verificationCode, isShowingVerificationCodeInput: $isShowingVerificationCodeInput, isVerified: $isVerified) { verifySMSCode($0) }
        }
        .navigationDestination(isPresented: $isVerified) {
            InsertCanNumberView()
                .environmentObject(webSocketClientManager)
        }
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text("Fehler"),
                message: Text(alertMessage),
                dismissButton: .default(Text("OK"))
            )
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
            
        } catch {
            print("Failed to serialize JSON: \(error)")
        }
    }
}

struct VerificationCodeInputView: View {
    @Binding var verificationCode: String
    @Binding var isShowingVerificationCodeInput: Bool
    @Binding var isVerified: Bool
    var onSubmit: (String) -> Void
    
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        VStack {
            Text("Eine SMS mit einem 6-stelligen Code wurde an die von Ihnen eingegebene Nummer gesendet. Bitte geben Sie diesen Code oben ein und drücken auf Ok.")
                .font(.headline)
                .padding(.bottom, 10)
            
            TextField("Bestätigungscode", text: $verificationCode)
                .multilineTextAlignment(.center)
                .keyboardType(.numberPad)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding(.horizontal)
            
            Button("OK") {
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
        .onReceive(NotificationCenter.default.publisher(for: .confirmSMSCodeResponse)) { notification in
            if let info = notification.object as? [String: String],
               let payload = info["payload"] {
                
                if let data = Data(base64Encoded: payload),
                   let payloadString = String(data: data, encoding: .utf8) {
                    if let payloadJson = try? JSONSerialization.jsonObject(with: Data(payloadString.utf8), options: []) as? [String: Any],
                       let verificationResult = payloadJson["result"] as? String {
                        if verificationResult == "SUCCESS" {
                            isVerified = true
                            isShowingVerificationCodeInput = false
                        } else if verificationResult == "FAILURE" {
                            alertMessage = "Der von Ihnen eingegebene Bestätigungscode ist falsch. Bitte versuche es erneut."
                            showAlert = true
                        }
                    }
                }
            }
        }
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text("Fehler"),
                message: Text(alertMessage),
                dismissButton: .default(Text("OK"))
            )
        }
    }
}

extension Notification.Name {
    static let confirmSMSCodeResponse = Notification.Name("confirmSMSCodeResponse")
}

struct PhoneVerificationView_Previews: PreviewProvider {
    static var previews: some View {
        PhoneVerificationView().environmentObject(MockWebSocketClientManager())
    }
}
