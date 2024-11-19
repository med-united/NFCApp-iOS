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
import WebKit

struct PrescriptionRedeemView: View {
    @State private var prescriptions: [PrescriptionToken]
    let bundles: [PrescriptionBundle]
    @State private var selectedItems = Set<PrescriptionToken>()
    @State private var showingAlert = false
    
    @State private var alertMessage = ""
    @State private var showWebView = false
    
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
                        DispatchQueue.global().asyncAfter(deadline: .now() + 1) {
                            let success = true
                            allRequestsSuccessful = allRequestsSuccessful && success
                            dispatchGroup.leave()
                        }
                    }
                    
                    dispatchGroup.notify(queue: .main) {
                        if allRequestsSuccessful {
                            self.showWebView = true
                            print("WebView should now show: \(self.showWebView)")
                        }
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
        .navigationDestination(isPresented: $showWebView) {
            MyWebView(url: URL(string: "https://apotal.platin.prokasshop.de/view/showcart")!)
                .navigationBarTitle("Apotal website", displayMode: .inline)
        }
    }
}

func loadPublicKey() -> String? {
    
    guard let filePath = Bundle.main.path(forResource: "public_key", ofType: "pem") else {
        print("Public key file not found in bundle.")
        return nil
    }
    print("Public key file found at: \(filePath)")
    
    guard let pemString = try? String(contentsOfFile: filePath, encoding: .utf8) else {
        print("Failed to read the public key file.")
        return nil
    }
    
    print("Raw PEM content: \(pemString)")
    
    let keyString = pemString
        .replacingOccurrences(of: "-----BEGIN PUBLIC KEY-----", with: "")
        .replacingOccurrences(of: "-----END PUBLIC KEY-----", with: "")
        .replacingOccurrences(of: "\n", with: "")
        .trimmingCharacters(in: .whitespacesAndNewlines)
    
    if keyString.isEmpty {
        print("Public key string is empty after cleaning.")
        return nil
    }
    
    print("Cleaned public key string: \(keyString)")
    return keyString
}

struct MyWebView: UIViewRepresentable {
    func updateUIView(_ uiView: WKWebView, context: Context) {
    }
    
    let url: URL
    
    class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
        var parent: MyWebView
        
        init(parent: MyWebView) {
            self.parent = parent
        }
        
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            print("WebView: Page loaded successfully.")
            
            let publicKey = loadPublicKey() ?? "NoPublicKeyLoaded"
            print("Public key loaded: \(publicKey)")
            
            let injectPublicKeyScript = """
            window.publicKey = '\(publicKey)';
            console.log('Public key injected into window object.');
            """
            
            webView.evaluateJavaScript(injectPublicKeyScript) { result, error in
                if let error = error {
                    print("Error injecting public key: \(error.localizedDescription)")
                } else {
                    print("Public key injected successfully.")
                }
            }
            
            let injectScript = """
            if (!sessionStorage.getItem('postRequestDone')) { // Check if the POST request is already done
                var script = document.createElement('script');
                script.src = 'https://shop.apotal.de/ecommerce/images/js/KronsoftEncryptor.min.js';
                script.onload = function() {
                    console.log('KronsoftEncryptor loaded successfully.');
                    try {
                        if (typeof KronsoftEncryptor === 'undefined') {
                            console.error('KronsoftEncryptor is not defined.');
                            return;
                        }
            
                        var publicKey = window.publicKey;
                        var jsonString = JSON.stringify({
                            urls: [
                                "Task/160.000.641.291.432.93/$accept?ac=4284d62febfe8603375c47a08080b551ec14d26aeb01e99f684fd2bb72221e09"
                            ]
                        });
            
                        var encryptedString = KronsoftEncryptor.encrypt(publicKey, jsonString);
            
                        fetch('https://apotal.platin.prokasshop.de/addToCartBarcodeProduct', {
                            method: 'POST',
                            headers: {
                                'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8',
                                'Accept-Language': 'de,en;q=0.9',
                                'X-Requested-With': 'XMLHttpRequest'
                            },
                            body: 'encryptedString=' + encodeURIComponent(encryptedString) + '&hash=5a4dc7ba8e0a86c72ec0c704c77c039cee68f804eb4378c613693970f83ffaf0'
                        })
                        .then(response => {
                            if (!response.ok) {
                                throw new Error('HTTP error, status = ' + response.status);
                            }
                            return response.text();
                        })
                        .then(data => {
                            console.log('POST request successful. Response:', data);
                            sessionStorage.setItem('postRequestDone', 'true'); // Mark POST request as done
                            location.reload(); // Reload the WebView
                        })
                        .catch(error => {
                            console.error('Error during POST request:', error);
                        });
                    } catch (error) {
                        console.error('Error during encryption or POST process:', error);
                    }
                };
                script.onerror = function() {
                    console.error('Failed to load KronsoftEncryptor.');
                };
                document.head.appendChild(script);
            } else {
                console.log('POST request skipped. Already done in this session.');
            }
            """
            
            webView.evaluateJavaScript(injectScript) { result, error in
                if let error = error {
                    print("Error injecting script: \(error.localizedDescription)")
                } else if let result = result {
                    print("Script result: \(result)")
                } else {
                    print("Script injected without return value.")
                }
            }
            
            
        }
        
        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            if let messageBody = message.body as? [String: Any] {
                if var encryptedString = messageBody["encryptedString"] as? String {
                    print("Encrypted String: \(encryptedString)")
                }
                if let jsonString = messageBody["jsonString"] as? String {
                    print("JSON String: \(jsonString)")
                }
                if let error = messageBody["error"] as? String {
                    print("Error: \(error)")
                }
            } else {
                print("Received unexpected message format: \(message.body)")
            }
        }
    }
    
    func makeCoordinator() -> Coordinator {
        return Coordinator(parent: self)
    }
    
    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        let config = URLSessionConfiguration.default
        config.httpCookieStorage = HTTPCookieStorage.shared
        let userContentController = WKUserContentController()
        
        let jsConsoleLog = """
        console.log = (function (oldLog) {
            return function (message) {
                oldLog(message); // Calls original console.log for normal output
                // Send log messages to Swift
                window.webkit.messageHandlers.logHandler.postMessage({
                    encryptedString: window.encryptedString,
                    jsonString: window.jsonString,
                    logMessage: message
                });
            };
        })(console.log);
        """
        userContentController.addUserScript(WKUserScript(
            source: jsConsoleLog,
            injectionTime: .atDocumentEnd,
            forMainFrameOnly: false
        ))
        
        userContentController.add(context.coordinator, name: "logHandler")
        configuration.userContentController = userContentController
        
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        
        webView.load(URLRequest(url: url))
        return webView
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
                                PrescriptionBundle(medicationName: "BEN-U-RON 500 mg", medicationCode: "02622929", prescriptionId: "160.000.226.360.054.18")
                               ])
    }
}
