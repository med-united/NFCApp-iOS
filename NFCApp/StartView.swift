//
//  StartView.swift
//  NFCApp
//
//  Created by Beatriz Correia on 18/04/2024.
//

import SwiftUI
import Combine
import WebSocket

struct StartView: View {
    @State private var isShowingPopup = true
    @State private var selectedStringIndex = 0
    @State private var webSocketUrl = ""
    @StateObject private var webSocketClientManager = WebSocketClientManager()
    
    @State private var navigateToPhoneVerificationView = false
    @State private var showSuccessMessage: Bool? = nil
    
    var body: some View {
        NavigationStack {
            VStack {
                Spacer().frame(height: 50)
                
                Image("erezept_website_einloesen")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 180, height: 180)
                
                Spacer().frame(height: 20)
                
                Text("SCHRITT 1")
                    .font(.headline)
                    .foregroundColor(.accentColor)
                
                Spacer().frame(height: 20)
                
                if let showSuccessMessage = showSuccessMessage {
                    if showSuccessMessage {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("Erfolgreich mit Cardlink verbunden")
                                .font(.subheadline)
                                .foregroundColor(.green)
                        }
                    } else {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.red)
                            Text("Nicht mit Cardlink verbunden")
                                .font(.subheadline)
                                .foregroundColor(.red)
                        }
                    }
                }
                
                Spacer().frame(height: 10)
                
                Text("E-Rezept einlösen")
                    .font(.title)
                    .fontWeight(.bold)
                    .padding(.bottom, 5)
                    .padding(.top, 10)
                
                Text("Wie möchten Sie Ihr E-Rezept einlösen?")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                Button(action: {
                    if showSuccessMessage == true {
                        navigateToPhoneVerificationView = true
                    } else {
                        isShowingPopup = true
                    }
                }) {
                    if showSuccessMessage == true {
                        Label("Telefonnummer verifizieren", systemImage: "phone.badge.plus")
                            .padding()
                            .frame(maxWidth: .infinity)
                            .foregroundColor(.white)
                            .background(Color.accentColor)
                            .cornerRadius(10)
                    } else {
                        Label("Wählen Sie Ihre Verbindung zu Cardlink", systemImage: "square.and.arrow.down")
                            .padding()
                            .frame(maxWidth: .infinity)
                            .foregroundColor(.white)
                            .background(Color.accentColor)
                            .cornerRadius(10)
                    }
                }
                .padding()
                
                Spacer()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    LogoNavigationBarItem()
                }
            }
            .sheet(isPresented: $isShowingPopup, onDismiss: {
                if webSocketClientManager.isConnected == false {
                    showSuccessMessage = false
                }
            }) {
                PopupView(longStrings: WebSocketOptions.options, selectedIndex: $selectedStringIndex, onSelect: { url in
                    self.webSocketUrl = url
                    self.webSocketClientManager.connect(to: url)
                    print("Selected WebSocket URL: \(url)")
                }, isShowingPopup: $isShowingPopup)
                .environmentObject(webSocketClientManager)
            }
            .navigationDestination(isPresented: $navigateToPhoneVerificationView) {
                PhoneVerificationView()
                    .environmentObject(webSocketClientManager)
            }
            .onReceive(webSocketClientManager.$isConnected, perform: { isConnected in
                if isConnected {
                    showSuccessMessage = true
                    isShowingPopup = false
                }
            })
        }
    }
}

struct PopupView: View {
    let longStrings: [String]
    @Binding var selectedIndex: Int
    let onSelect: (String) -> Void
    @Binding var isShowingPopup: Bool
    @EnvironmentObject var webSocketClientManager: WebSocketClientManager
    
    @State private var showAlert = false
    @State private var blink = false
    
    var body: some View {
        VStack {
            Text("Wählen Sie die zu verwendende Cardlink WebSocket-Verbindung:")
                .font(.headline)
                .padding()
            
            if showAlert {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.red)
                        .opacity(blink ? 1 : 0)
                    Text("Versuchen Sie eine andere Option")
                        .font(.subheadline)
                        .foregroundColor(.red)
                        .opacity(blink ? 1 : 0)
                }
                .onAppear {
                    blink = false
                    withAnimation(Animation.easeInOut(duration: 0.5).repeatCount(1, autoreverses: true)) {
                        blink.toggle()
                    }
                }
            }
            
            List(0..<longStrings.count, id: \.self) { index in
                Button(action: {
                    selectedIndex = index
                    let selectedUrl = WebSocketOptions.options[index]
                    webSocketClientManager.connect(to: selectedUrl)
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                        if webSocketClientManager.isConnected {
                            onSelect(selectedUrl)
                            showAlert = false
                        } else {
                            showAlert = true
                            blink = false
                            withAnimation(Animation.easeInOut(duration: 0.5).repeatCount(1, autoreverses: true)) {
                                blink.toggle()
                            }
                        }
                    }
                }) {
                    Text(longStrings[index])
                }
                .accessibilityIdentifier("CardlinkOptionListElement_\(index)")
            }
            
            Spacer()
        }
    }
}

struct StartView_Previews: PreviewProvider {
    static var previews: some View {
        StartView().environmentObject(MockWebSocketClientManager())
    }
}
