//
//  InsertCanNumberView.swift
//  NFCApp
//
//  Created by Beatriz on 06/05/2024.
//

import Foundation
import SwiftUI
import Combine
import WebSocket

class CanNumberModel: ObservableObject {
    @Published var digits: [String] = Array(repeating: "", count: 6)
    @Published var canNumber: String = ""
    @Published var isCANComplete: Bool = false
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        $digits
            .map { $0.joined() }
            .assign(to: &$canNumber)
        
        $canNumber
            .map { $0.count == 6 }
            .assign(to: &$isCANComplete)
        
        $digits
            .sink { [weak self] digits in
                if digits.joined().count == 6 {
                    self?.isCANComplete = true
                }
            }
            .store(in: &cancellables)
    }
    
    func moveToNextTextField(currentIndex: Int, digitsCount: Int) -> Int? {
        guard currentIndex >= 0, currentIndex < digitsCount - 1 else {
            return nil
        }
        return currentIndex + 1
    }
}

struct InsertCanNumberView: View {
    @EnvironmentObject var webSocketClientManager: WebSocketClientManager
    @StateObject private var canNumberModel = CanNumberModel()
    
    @FocusState private var focusedField: Int?
    
    var body: some View {
        NavigationStack {
            VStack {
                Image("gesundheitskarte")
                    .resizable()
                    .scaledToFit()
                
                Text("SCHRITT 3")
                    .font(.headline)
                    .foregroundColor(Color(UIColor(red: 228/255, green: 50/255, blue: 44/255, alpha: 1.0)))
                
                Text("Zugangsnummer eingeben")
                    .font(.title)
                    .fontWeight(.bold)
                    .padding(.bottom, 5)
                    .padding(.top, 10)
                
                Text("Ihre Zugangsnummer finden Sie in der rechten oberern Ecke Ihrer Gesundheitskarte")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .padding(.bottom, 5)
                    .multilineTextAlignment(.center)
                
                HStack(spacing: 55) {
                    ForEach(canNumberModel.digits.indices, id: \.self) { index in
                        DigitTextField(text: $canNumberModel.digits[index])
                            .frame(width: 1, height: 100)
                            .focused($focusedField, equals: index)
                            .onChange(of: canNumberModel.digits[index]) { newValue in
                                if newValue.count == 1 {
                                    if let nextIndex = canNumberModel.moveToNextTextField(currentIndex: index, digitsCount: canNumberModel.digits.count) {
                                        focusedField = nextIndex
                                    }
                                }
                            }
                    }
                }
                .frame(alignment: .center)
                .navigationDestination(isPresented: $canNumberModel.isCANComplete) {
                    CardScanView(canNumber: canNumberModel.canNumber, correlationId: "")
                        .environmentObject(webSocketClientManager)
                }
            }
            .onAppear {
                focusedField = 0
            }
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                LogoNavigationBarItem()
            }
        }
    }
}

struct DigitTextField: View {
    @Binding var text: String
    
    var body: some View {
        CustomTextField(text: $text)
            .frame(width: 20, height: 38)
            .font(.title)
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(8)
            .multilineTextAlignment(.center)
            .keyboardType(.numberPad)
            .textContentType(.oneTimeCode)
    }
}

struct CustomTextField: UIViewRepresentable {
    @Binding var text: String
    
    func makeUIView(context: Context) -> UITextField {
        let textField = UITextField()
        textField.delegate = context.coordinator
        textField.textAlignment = .center
        textField.font = UIFont.preferredFont(forTextStyle: .title1)
        textField.keyboardType = .numberPad
        textField.textContentType = .oneTimeCode
        return textField
    }
    
    func updateUIView(_ uiView: UITextField, context: Context) {
        uiView.text = text
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text)
    }
    
    class Coordinator: NSObject, UITextFieldDelegate {
        @Binding var text: String
        
        init(text: Binding<String>) {
            _text = text
        }
        
        func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
            guard let textFieldText = textField.text,
                  let range = Range(range, in: textFieldText) else {
                return false
            }
            
            let newText = textFieldText.replacingCharacters(in: range, with: string)
            if newText.count > 1 {
                return false
            }
            
            text = newText
            return newText.count <= 1
        }
    }
}

struct InsertCanNumberView_Previews: PreviewProvider {
    static var previews: some View {
        InsertCanNumberView().environmentObject(MockWebSocketClientManager())
    }
}
