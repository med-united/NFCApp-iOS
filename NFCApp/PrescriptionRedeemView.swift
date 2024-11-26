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
    
    @State private var jsonToInject: String = ""
    
    init(prescriptions: [PrescriptionToken], bundles: [PrescriptionBundle]) {
        self._prescriptions = State(initialValue: prescriptions)
        self.bundles = bundles
        self._selectedItems = State(initialValue: Set(prescriptions))
    }
    
    var body: some View {
        VStack {
            List {
                ForEach(prescriptions, id: \.self) { prescription in
                    HStack {
                        HStack {
                            if selectedItems.contains(prescription) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(Color(UIColor(red: 228/255, green: 50/255, blue: 44/255, alpha: 1.0)))
                            } else {
                                Image(systemName: "circle")
                                    .foregroundColor(Color(UIColor(red: 228/255, green: 50/255, blue: 44/255, alpha: 1.0)))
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
                    
                    let selectedItemsArray = selectedItems.map { item in
                        return [
                            "prescriptionId": item.prescriptionId,
                            "accessCode": item.accessCode
                        ]
                    }
                    
                    let jsonData: [String: Any] = [
                        "selectedItems": selectedItemsArray
                    ]
                    
                    guard let jsonData = try? JSONSerialization.data(withJSONObject: jsonData, options: .prettyPrinted),
                          let jsonString = String(data: jsonData, encoding: .utf8) else { return }
                    
                    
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
                            self.jsonToInject = jsonString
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
            MyWebView(url: URL(string: "https://apotal.platin.prokasshop.de/view/showcart")!, jsonString: jsonToInject)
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
    var jsonString: String
    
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
            
            let injectItemsScript = """
                window.selectedItems = \(parent.jsonString);
                console.log('Selected items injected into window object:', window.selectedItems);
                """
            
            webView.evaluateJavaScript(injectItemsScript) { result, error in
                if let error = error {
                    print("Error injecting selected items: \(error.localizedDescription)")
                } else {
                    print("Selected items injected successfully.")
                }
            }
            
            let injectScript = """
                console.log('Injecting KronsoftEncryptor...');
                var script = document.createElement('script');
                script.src = 'https://shop.apotal.de/ecommerce/images/js/KronsoftEncryptor.min.js';
                script.onload = function () {
                    console.log('KronsoftEncryptor loaded successfully.');
            
                    try {
                        if (typeof KronsoftEncryptor === 'undefined') {
                            console.error('KronsoftEncryptor is not defined.');
                            return;
                        }
            
                        var publicKey = window.publicKey;
                        var selectedItemsContainer = window.selectedItems;
            
                        console.log('Selected items container:', selectedItemsContainer);
            
                        var selectedItems = selectedItemsContainer?.selectedItems || selectedItemsContainer;
            
                        console.log('Processed selected items:', selectedItems);
            
                        if (!Array.isArray(selectedItems)) {
                            console.error('selectedItems is not an array. Aborting operation.');
                            return;
                        }
            
                        if (selectedItems.length === 0) {
                            console.error('selectedItems is empty. Aborting operation.');
                            return;
                        }
            
                        if (sessionStorage.getItem('postRequestDone')) {
                            console.log('POST requests have already been processed. Skipping reload.');
                            return;
                        }
            
                        var operations = [];
            
                        selectedItems.forEach(function (item) {
                            var itemFlag = 'postRequestDone_' + item.prescriptionId;
                            if (sessionStorage.getItem(itemFlag)) {
                                console.log('POST request skipped for item with ID: ' + item.prescriptionId + '. Already done in this session.');
                                return;
                            }
            
                            if (!item.prescriptionId || !item.accessCode) {
                                console.error('Invalid item structure:', item);
                                return;
                            }
            
                            var prescriptionUrl = "Task/" + item.prescriptionId + "/$accept?ac=" + item.accessCode;
                            var jsonString = JSON.stringify({
                                urls: [prescriptionUrl],
                            });
            
                            console.log('Prepared JSON string for encryption:', jsonString);
            
                            operations.push(
                                hashValue(prescriptionUrl)
                                    .then((hash) => {
                                        console.log('Generated hash:', hash);
            
                                        try {
                                            var encryptedString = KronsoftEncryptor.encrypt(publicKey, jsonString);
                                            console.log('Encryption successful. Encrypted String:', encryptedString);
            
                                            var body = 'encryptedString=' + encodeURIComponent(encryptedString) +
                                                       '&hash=' + hash;
            
                                            console.log('POST Request Body:', body);
            
                                            return fetch('https://apotal.platin.prokasshop.de/addToCartBarcodeProduct', {
                                                method: 'POST',
                                                headers: {
                                                    'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8',
                                                    'Accept-Language': 'de,en;q=0.9',
                                                    'X-Requested-With': 'XMLHttpRequest',
                                                },
                                                body: body,
                                            }).then((response) => {
                                                if (!response.ok) {
                                                    throw new Error('HTTP error, status = ' + response.status);
                                                }
                                                return response.text();
                                            }).then((data) => {
                                                console.log('POST request successful for item:', item, 'Response:', data);
                                                sessionStorage.setItem(itemFlag, 'true');
                                            });
                                        } catch (encryptionError) {
                                            console.error('Error during encryption for item:', item, encryptionError.message || encryptionError);
                                            return Promise.reject(encryptionError);
                                        }
                                    })
                                    .catch((error) => {
                                        console.error('Error generating hash or during POST request for item:', item, error.message || error);
                                    })
                            );
                        });
            
                        Promise.all(operations)
                            .then(() => {
                                console.log('All POST requests finished successfully. Reloading the page.');
                                sessionStorage.setItem('postRequestDone', 'true');
                                location.reload();
                            })
                            .catch((error) => {
                                console.error('Error while waiting for all POST requests to finish:', error);
                            });
            
                    } catch (processError) {
                        console.error('Error during encryption or POST process:', processError.message || processError);
                    }
                };
                script.onerror = function () {
                    console.error('Failed to load KronsoftEncryptor.');
                };
                document.head.appendChild(script);
            
                null;
            
                function hashValue(val) {
                    return crypto.subtle
                        .digest('SHA-256', new TextEncoder('utf-8').encode(val))
                        .then(h => {
                            let hexes = [],
                                view = new DataView(h);
                            for (let i = 0; i < view.byteLength; i += 4)
                                hexes.push(('00000000' + view.getUint32(i).toString(16)).slice(-8));
                            return hexes.join('');
                        });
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
            if message.name == "logHandler", let body = message.body as? [String: Any] {
                if let type = body["type"] as? String, let logMessage = body["message"] as? String {
                    switch type {
                    case "log":
                        print("JavaScript console.log: \(logMessage)")
                    case "error":
                        print("JavaScript console.error: \(logMessage)")
                    default:
                        print("JavaScript console message of unknown type: \(logMessage)")
                    }
                } else {
                    print("Received log message with unexpected format: \(message.body)")
                }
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
        (function() {
            var oldLog = console.log;
            console.log = function(...args) {
                oldLog.apply(console, args);
        
                var message = args.map(arg => {
                    if (typeof arg === 'object') {
                        try {
                            return JSON.stringify(arg, null, 2);
                        } catch (e) {
                            return `[Unserializable object: ${e.message}]`;
                        }
                    }
                    return String(arg);
                }).join(' ');
        
                try {
                    window.webkit.messageHandlers.logHandler.postMessage({
                        type: "log",
                        message: message
                    });
                } catch (error) {
                    oldLog("Error sending log to Swift:", error);
                }
            };
        
            var oldError = console.error;
            console.error = function(...args) {
                oldError.apply(console, args);
        
                var message = args.map(arg => {
                    if (typeof arg === 'object') {
                        try {
                            return JSON.stringify(arg, null, 2);
                        } catch (e) {
                            return `[Unserializable object: ${e.message}]`;
                        }
                    }
                    return String(arg);
                }).join(' ');
        
                try {
                    window.webkit.messageHandlers.logHandler.postMessage({
                        type: "error",
                        message: message
                    });
                } catch (error) {
                    oldError("Error sending error to Swift:", error);
                }
            };
        })();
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
