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
                        verifySMSCode()
                    }
                }
        .navigationDestination(isPresented: $isVerified) {
            InsertCanNumberView()
                .environmentObject(webSocketClientManager)
        }
    }
    
    private func verifySMSCode() {
        if verificationCode == "12345" {
            print("SMS code verified.")
            isVerified = true
        } else {
            print("Invalid SMS code. Please enter the correct code.")
        }
    }
}

struct VerificationCodeInputView: View {
    @Binding var verificationCode: String
    @Binding var isShowingVerificationCodeInput: Bool
    var onSubmit: () -> Void
    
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
                onSubmit()
                if verificationCode == "12345" {
                    isShowingVerificationCodeInput = false
                }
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
