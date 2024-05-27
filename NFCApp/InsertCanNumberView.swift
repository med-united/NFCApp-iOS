//
//  InsertCanNumberView.swift
//  NFCApp
//
//  Created by Beatriz on 06/05/2024.
//

import Foundation
import SwiftUI
import Combine
import Broker

struct InsertCanNumberView: View {
    @EnvironmentObject var webSocketClientManager: WebSocketClientManager
    
    @State private var digits = Array(repeating: "", count: 6)
    @State private var activeTextFieldIndex: Int? = nil
    @State private var isCANComplete = false
    @State private var canNumber = ""
    
    var body: some View {
        NavigationView {
            VStack {
                Image("gesundheitskarte")
                    .resizable()
                    .scaledToFit()
                
                Text("SCHRITT 2")
                    .font(.headline)
                    .foregroundColor(.accentColor)
                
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
                    ForEach(digits.indices, id: \.self) { index in
                        DigitTextField(text: $digits[index], isActive: index == activeTextFieldIndex)
                            .frame(width: 1, height: 100)
                            .onChange(of: digits[index]) {
                                if digits.joined().count == 6 {
                                    canNumber = digits.joined()
                                    print("CAN number:", canNumber)
                                    isCANComplete = true
                                }
                                else if digits[index].count == 1 {
                                    moveToNextTextField(currentIndex: index)
                                }
                            }
                    }
                }
                .frame(alignment: .center)
                .navigationDestination(isPresented: $isCANComplete) {
                    CardScanView(canNumber: canNumber)
                        .environmentObject(webSocketClientManager)
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                LogoNavigationBarItem()
            }
        }
    }
    private func moveToNextTextField(currentIndex: Int) {
        if currentIndex < digits.count - 1 {
            activeTextFieldIndex = currentIndex + 1
        }
    }
}

struct DigitTextField: View {
    @Binding var text: String
    var isActive: Bool
    
    var body: some View {
        CustomTextField(text: $text, isActive: isActive)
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
    var isActive: Bool
    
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
        if isActive {
            DispatchQueue.main.async {
                if !uiView.isFirstResponder {
                    uiView.becomeFirstResponder()
                }
            }
        } else {
            DispatchQueue.main.async {
                if uiView.isFirstResponder {
                    uiView.resignFirstResponder()
                }
            }
        }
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
                return true
            }
            let newText = textFieldText.replacingCharacters(in: range, with: string)
            text = newText
            return false
        }
    }
}

struct InsertCanNumberView_Previews: PreviewProvider {
    static var previews: some View {
        InsertCanNumberView().environmentObject(MockWebSocketClientManager())
    }
}
