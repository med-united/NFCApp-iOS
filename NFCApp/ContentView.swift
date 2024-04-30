import SwiftUI
import Combine
import Broker

struct ContentView: View {
    @State private var isShowingPopup = true
    @State private var selectedStringIndex = 0
    @State private var brokerUrl = ""
    
    var body: some View {
        NavigationView {
            VStack {
                Spacer().frame(height: 50)
                
                Image("erezept_website_einloesen")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 200)
                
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
                    .font(.headline)
                    .foregroundColor(.gray)
                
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
                    print("Selected broker URL: \(url)")
                })
            }
            .onReceive(Just(brokerUrl)) { url in
                if !url.isEmpty {
                    let webSocketClient = WebSocketClient(brokerUrl: url)
                }
            }
        }
    }
}

struct PopupView: View {
    let longStrings: [String]
    @Binding var selectedIndex: Int
    let onSelect: (String) -> Void
    
    var body: some View {
        VStack {
            Text("Wählen Sie einen Broker:")
                .font(.headline)
                .padding()
            
            List(0..<longStrings.count, id: \.self) { index in
                Button(action: {
                    selectedIndex = index
                    onSelect(BrokerOptions.options[index])
                }) {
                    Text(longStrings[index])
                }
            }
            
            Spacer()
        }
    }
}

struct LogoNavigationBarItem: View {
    var body: some View {
        Image("logo")
            .resizable()
            .scaledToFit()
            .frame(width: 200)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
