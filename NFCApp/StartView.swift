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
    @Published var navigateToPatientManagementView = false
    @Published var showSuccessMessage: Bool? = nil
    
    private(set) var webSocketClientManager: WebSocketClientManager
    
    init(webSocketClientManager: WebSocketClientManager = WebSocketClientManager()) {
        self.webSocketClientManager = webSocketClientManager
    }
    
    func buttonAction(isPatientManagementButton: Bool = false) {
        if isPatientManagementButton {
            navigateToPatientManagementView = true
        } else {
            if showSuccessMessage == true {
                navigateToPhoneVerificationView = true
            } else {
                isShowingPopup = true
            }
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
                Image("erezept_website_einloesen")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 190, height: 190)
                
                Spacer().frame(height: 20)
                
                HStack {
                    Text("Willkommen zurück!")
                        .font(.title)
                        .fontWeight(.medium)
                    Spacer()
                }
                .padding(.horizontal, 20)
                
                RoundedBox {
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Möchten Sie Rezepte von einer Gesundheitskarte einlösen?")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        if let showSuccessMessage = viewModel.showSuccessMessage {
                            if showSuccessMessage {
                                SuccessMessageView()
                            } else {
                                ErrorMessageView()
                            }
                        }
                        
                        PrimaryButton(
                            title: viewModel.showSuccessMessage == true ? "Telefonnummer verifizieren" : "Wählen Sie Ihre Verbindung zu Cardlink",
                            systemImage: viewModel.showSuccessMessage == true ? "phone.badge.plus" : "square.and.arrow.down",
                            action: {
                                viewModel.buttonAction()
                            }
                        )
                    }
                }
                .padding(.horizontal, 20)
                
                RoundedBox {
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Möchten Sie Patienteninformationen verwalten?")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        PrimaryButton(
                            title: "Patientenverwaltung",
                            systemImage: "person.3.sequence",
                            action: {
                                viewModel.buttonAction(isPatientManagementButton: true)
                            }                                        )
                    }
                }
                .padding(.horizontal, 20)
                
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
            .navigationDestination(isPresented: $viewModel.navigateToPatientManagementView) {
                PatientManagementView()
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

struct SuccessMessageView: View {
    var body: some View {
        HStack {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
            Text("Erfolgreich mit Cardlink verbunden")
                .font(.subheadline)
                .foregroundColor(.green)
        }
    }
}

struct ErrorMessageView: View {
    var body: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.red)
            Text("Nicht mit Cardlink verbunden")
                .font(.subheadline)
                .foregroundColor(.red)
        }
    }
}

struct PrimaryButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: systemImage)
                Text(title)
                    .fontWeight(.medium)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color(UIColor(red: 228/255, green: 50/255, blue: 44/255, alpha: 1.0)))
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .padding(.vertical, 10)
    }
}

struct RoundedBox<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            content
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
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
