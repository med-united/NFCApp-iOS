import SwiftUI
import Combine
import Broker

struct ContentView: View {
    @State private var isShowingPopup = true
    @State private var selectedStringIndex = 0
    @State private var brokerUrl = ""
    @StateObject private var webSocketClientManager = WebSocketClientManager()
    
    @State private var navigateToPhoneVerificationView = false
    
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
                
                Text("E-Rezept einlösen")
                    .font(.title)
                    .fontWeight(.bold)
                    .padding(.bottom, 5)
                    .padding(.top, 10)
                
                Text("Wie möchten Sie Ihr E-Rezept einlösen?")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                Button(action: {
                    navigateToPhoneVerificationView = true
                }) {
                    Label("Telefonnummer verifizieren", systemImage: "phone.badge.plus")
                        .padding()
                        .frame(maxWidth: .infinity)
                        .foregroundColor(.white)
                        .background(Color.accentColor)
                        .cornerRadius(10)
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
            .sheet(isPresented: $isShowingPopup) {
                PopupView(longStrings: BrokerOptions.options, selectedIndex: $selectedStringIndex, onSelect: { url in
                    self.brokerUrl = url
                    self.isShowingPopup = false
                    self.webSocketClientManager.connect(to: url)
                    print("Selected broker URL: \(url)")
                }, isShowingPopup: $isShowingPopup)
            }
            .navigationDestination(isPresented: $navigateToPhoneVerificationView) {
                PhoneVerificationView()
                    .environmentObject(webSocketClientManager)
            }
        }
    }
}

struct PopupView: View {
    let longStrings: [String]
    @Binding var selectedIndex: Int
    let onSelect: (String) -> Void
    @Binding var isShowingPopup: Bool
    
    var body: some View {
        VStack {
            Text("Wählen Sie einen Broker:")
                .font(.headline)
                .padding()
            
            List(0..<longStrings.count, id: \.self) { index in
                Button(action: {
                    selectedIndex = index
                    onSelect(BrokerOptions.options[index])
                    isShowingPopup = false
                }) {
                    Text(longStrings[index])
                }
            }
            
            Spacer()
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView().environmentObject(MockWebSocketClientManager())
    }
}
