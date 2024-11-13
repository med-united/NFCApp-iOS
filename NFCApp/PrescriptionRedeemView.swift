//
//  PrescriptionRedeemView.swift
//  NFCApp
//
//  Created by Beatriz on 24/06/2024.
//

import Foundation
import SwiftUI
import DataParsing
import CryptoKit

struct PrescriptionRedeemView: View {
    @State private var prescriptions: [PrescriptionToken]
    let bundles: [PrescriptionBundle]
    @State private var selectedItems = Set<PrescriptionToken>()
    @State private var showingAlert = false
    
    @State private var alertMessage = ""
    
    init(prescriptions: [PrescriptionToken], bundles: [PrescriptionBundle]) {
        self._prescriptions = State(initialValue: prescriptions)
        self.bundles = bundles
    }
    
    var body: some View {
        VStack {
            List {
                ForEach(prescriptions, id: \.self) { prescription in
                    HStack {
                        HStack {
                            if selectedItems.contains(prescription) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.blue)
                            } else {
                                Image(systemName: "circle")
                                    .foregroundColor(.gray)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if selectedItems.contains(prescription) {
                                selectedItems.remove(prescription)
                            } else {
                                selectedItems.insert(prescription)
                            }
                        }
                        
                        VStack(alignment: .leading) {
                            Text(prescription.prescriptionId)
                                .font(.headline)
                                .padding(.bottom, 2)
                            Text(prescription.accessCode)
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        .padding(.leading, 5)
                        
                        Spacer()
                        
                        NavigationLink(destination: PrescriptionDetailView(
                            prescriptionId: prescription.prescriptionId,
                            accessCode: prescription.accessCode,
                            bundles: bundles)
                        ) {
                            EmptyView()
                        }
                        .frame(width: 1)
                    }
                    .padding(.trailing)
                }
            }
            .padding()
            
            if !selectedItems.isEmpty {
                Button(action: {
                    guard let publicKey = loadPublicKey() else { return }

                    let dispatchGroup = DispatchGroup()
                    var allRequestsSuccessful = true

                    for prescription in selectedItems {
                        dispatchGroup.enter()
                        
                        addToCart(prescription: prescription, publicKey: publicKey) { success in
                            if !success { allRequestsSuccessful = false }
                            dispatchGroup.leave()
                        }
                    }
                    
                    dispatchGroup.notify(queue: .main) {
                        showingAlert = true
                        if allRequestsSuccessful {
                            alertMessage = "All prescriptions were successfully added to the cart."
                        } else {
                            alertMessage = "Some prescriptions failed to add to the cart."
                        }
                        prescriptions.removeAll { selectedItems.contains($0) }
                        selectedItems.removeAll()
                    }
                }) {
                    Text("Zum Warenkorb hinzufügen")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color(UIColor(red: 228/255, green: 50/255, blue: 44/255, alpha: 1.0)))
                        .cornerRadius(10)
                        .padding()
                }

                .alert(isPresented: $showingAlert) {
                    Alert(
                        title: Text(alertMessage),
                        dismissButton: .default(Text("Ok"))
                    )
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                LogoNavigationBarItem()
            }
        }
    }
}

func loadPublicKey() -> SecKey? {
    guard let filePath = Bundle.main.path(forResource: "public_key", ofType: "pem"),
          let pemString = try? String(contentsOfFile: filePath, encoding: .utf8) else {
        print("Failed to locate public key file.")
        return nil
    }
    
    let keyString = pemString
        .replacingOccurrences(of: "-----BEGIN PUBLIC KEY-----", with: "")
        .replacingOccurrences(of: "-----END PUBLIC KEY-----", with: "")
        .replacingOccurrences(of: "\n", with: "")
    
    guard let keyData = Data(base64Encoded: keyString) else {
        print("Failed to decode base64 public key.")
        return nil
    }
    
    let keyDict: [CFString: Any] = [
        kSecAttrKeyType: kSecAttrKeyTypeRSA,
        kSecAttrKeyClass: kSecAttrKeyClassPublic,
        kSecAttrKeySizeInBits: 1024,
        kSecReturnPersistentRef: true
    ]
    
    guard let secKey = SecKeyCreateWithData(keyData as CFData, keyDict as CFDictionary, nil) else {
        print("Failed to create SecKey from public key data.")
        return nil
    }
    
    return secKey
}

func addToCart(prescription: PrescriptionToken, publicKey: SecKey, completion: @escaping (Bool) -> Void) {
    let taskId = prescription.prescriptionId
    let accessCode = prescription.accessCode
    let jsonPayload = """
    {
        "urls": ["Task/\(taskId)/$accept?ac=\(accessCode)"]
    }
    """
    
    guard let encryptedString = encryptPayload(jsonPayload, with: publicKey) else {
        completion(false)
        return
    }
    
    guard let url = URL(string: "https://shop.apotal.de/addToCartBarcodeProduct") else { return }
    
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.addValue("application/x-www-form-urlencoded; charset=UTF-8", forHTTPHeaderField: "Content-Type")
    request.addValue("XMLHttpRequest", forHTTPHeaderField: "x-requested-with")
    
    let bodyString = "encryptedString=\(encryptedString)&hash=1552f66ada016ecdc36bd211fb5f83c702c487f85cf4a8913dc74df6a70842a2"
    request.httpBody = bodyString.data(using: .utf8)
    
    URLSession.shared.dataTask(with: request) { data, response, error in
        if let error = error {
            print("Error:", error)
            completion(false)
            return
        }
        completion(true)
    }.resume()
}

func encryptPayload(_ payload: String, with publicKey: SecKey) -> String? {
    guard let data = payload.data(using: .utf8) else { return nil }
    var error: Unmanaged<CFError>?
    
    if let encryptedData = SecKeyCreateEncryptedData(publicKey, .rsaEncryptionPKCS1, data as CFData, &error) as Data? {
        return encryptedData.base64EncodedString()
    } else {
        if let error = error?.takeRetainedValue() {
            print("Encryption error: \(error)")
        }
        return nil
    }
}

struct PrescriptionRedeemView_Previews: PreviewProvider {
    static var previews: some View {
    PrescriptionRedeemView(prescriptions: [
        PrescriptionToken(prescriptionId: "160.000.226.360.054.17", accessCode: "88d5129ede4c0ea54bd88b12fef4cfced2ed80594104e39f1c8e33ef3ebc5fed"),
        PrescriptionToken(prescriptionId: "160.000.226.360.054.18", accessCode: "98d5129ede4c0ea54bd88b12fef4cfced2ed80594104e39f1c8e33ef3ebc5ffg")
    ],
    bundles: [
        PrescriptionBundle(medicationName: "Ibuprofen Atid 600mg 10 ST", medicationCode: "00027950", prescriptionId: "160.000.226.360.054.17"),
        PrescriptionBundle(medicationName: "BEN-U-RON 500 mg", medicationCode: "02622929", prescriptionId: "160.000.226.360.054.18")])
    }
}
