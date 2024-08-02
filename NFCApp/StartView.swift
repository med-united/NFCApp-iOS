//
//  StartView.swift
//  NFCApp
//
//  Created by Beatriz Correia on 18/04/2024.
//

import Combine
import WebSocket
import SwiftUI

class StartViewModel: ObservableObject {
    @Published var isShowingPopup = true
    @Published var selectedStringIndex = 0
    @Published var webSocketUrl = ""
    @Published var navigateToPhoneVerificationView = false
    @Published var showSuccessMessage: Bool? = nil
    
    private(set) var webSocketClientManager: WebSocketClientManager
    
    init(webSocketClientManager: WebSocketClientManager = WebSocketClientManager()) {
        self.webSocketClientManager = webSocketClientManager
    }
    
    func buttonAction() {
        if showSuccessMessage == true {
            navigateToPhoneVerificationView = true
        } else {
            isShowingPopup = true
        }
    }
    
    func connectToWebSocket(url: String) {
        webSocketUrl = url
        webSocketClientManager.connect(to: url)
        if webSocketClientManager.isConnected {
            showSuccessMessage = true
            isShowingPopup = false
        } else {
            showSuccessMessage = false
        }
    }
}

struct StartView: View {
    @StateObject private var viewModel: StartViewModel
    
    init(viewModel: StartViewModel = StartViewModel()) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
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
                
                if let showSuccessMessage = viewModel.showSuccessMessage {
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
                    viewModel.buttonAction()
                }) {
                    if viewModel.showSuccessMessage == true {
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
            .sheet(isPresented: $viewModel.isShowingPopup, onDismiss: {
                if viewModel.webSocketClientManager.isConnected == false {
                    viewModel.showSuccessMessage = false
                }
            }) {
                PopupView(longStrings: WebSocketOptions.options, selectedIndex: $viewModel.selectedStringIndex, onSelect: { url in
                    viewModel.connectToWebSocket(url: url)
                    print("Selected WebSocket URL: \(url)")
                }, isShowingPopup: $viewModel.isShowingPopup)
                .environmentObject(viewModel.webSocketClientManager)
            }
            .navigationDestination(isPresented: $viewModel.navigateToPhoneVerificationView) {
                PhoneVerificationView(viewModel: PhoneVerificationViewModel(webSocketClientManager: viewModel.webSocketClientManager))
            }
            .onReceive(viewModel.webSocketClientManager.$isConnected, perform: { isConnected in
                if isConnected {
                    viewModel.showSuccessMessage = true
                    viewModel.isShowingPopup = false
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
        StartView(viewModel: StartViewModel(webSocketClientManager: MockWebSocketClientManager()))
    }
}
