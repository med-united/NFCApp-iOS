//
//  PrescriptionRetrieveView.swift
//  NFCApp
//
//  Created by Beatriz on 31/05/2024.
//

import Foundation
import SwiftUI

struct PrescriptionRetrieveView: View {
    @State private var navigateToPrescriptionRedeemView = false
    @State private var prescriptions: [Prescription] = []
    
    var body: some View {
        VStack {
            Spacer().frame(height: 50)
            
            Image("erezept_website_anzeigen")
                .resizable()
                .scaledToFit()
                .frame(width: 180, height: 180)
            
            Spacer().frame(height: 20)
            
            Text("SCHRITT 5")
                .font(.headline)
                .foregroundColor(.accentColor)
            
            Text("E-Rezept anzeigen")
                .font(.title)
                .fontWeight(.bold)
                .padding(.bottom, 5)
                .padding(.top, 10)
            
            Text("Möchten Sie jetzt Ihre Rezepte anzeigen?")
                .font(.subheadline)
                .foregroundColor(.gray)
            
            Button(action: {
                navigateToPrescriptionRedeemView = true
            }) {
                Label("E-Rezepte anzeigen", systemImage: "eye")
                    .padding()
                    .frame(maxWidth: .infinity)
                    .foregroundColor(.white)
                    .background(Color.accentColor)
                    .cornerRadius(10)
            }
            .padding()
            /*.navigationDestination(isPresented: $navigateToPrescriptionRedeemView) {
                PrescriptionRedeemView(prescriptions: prescriptions)
            }*/
            
            Spacer()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                LogoNavigationBarItem()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .receivedERezeptBundlesFromAVS)) { notification in
            if let userInfo = notification.object as? [String: Any],
               let base64Payload = userInfo["payload"] as? String {
                if let decodedPayload = decodeBase64String(base64Payload) {
                    prescriptions = parseXmlPrescriptions(xmlString: decodedPayload)
                }
            }
        }
    }
}

func decodeBase64String(_ base64String: String) -> String? {
    if let data = Data(base64Encoded: base64String) {
        return String(data: data, encoding: .utf8)
    }
    return nil
}

struct Prescription: Hashable {
    let prescriptionId: String
    let accessCode: String
}

func parseXmlPrescriptions(xmlString: String) -> [Prescription] {
    var prescriptions: [Prescription] = []
    var currentElement = ""
    var prescriptionId = ""
    var accessCode = ""
    var isParsingIdentifier = false
    var systemValue = ""
    
    class XMLParserDelegateProxy: NSObject, XMLParserDelegate {
        var didStartElement: ((String, [String: String]) -> Void)?
        var foundCharacters: ((String) -> Void)?
        var didEndElement: ((String) -> Void)?
        
        init(
            didStartElement: ((String, [String: String]) -> Void)? = nil,
            foundCharacters: ((String) -> Void)? = nil,
            didEndElement: ((String) -> Void)? = nil
        ) {
            self.didStartElement = didStartElement
            self.foundCharacters = foundCharacters
            self.didEndElement = didEndElement
        }
        
        func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String : String] = [:]) {
            didStartElement?(elementName, attributeDict)
        }
        
        func parser(_ parser: XMLParser, foundCharacters string: String) {
            foundCharacters?(string)
        }
        
        func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
            didEndElement?(elementName)
        }
    }
    
    let delegate = XMLParserDelegateProxy(
        didStartElement: { elementName, attributeDict in
            currentElement = elementName
            if elementName == "identifier" {
                isParsingIdentifier = true
                systemValue = ""
            }
        },
        foundCharacters: { string in
            if isParsingIdentifier {
                if currentElement == "system" {
                    systemValue = string
                } else if currentElement == "value" {
                    if systemValue == "https://gematik.de/fhir/erp/NamingSystem/GEM_ERP_NS_PrescriptionId" {
                        prescriptionId = string
                    } else if systemValue == "https://gematik.de/fhir/erp/NamingSystem/GEM_ERP_NS_AccessCode" {
                        accessCode = string
                    }
                }
            }
        },
        didEndElement: { elementName in
            if elementName == "identifier" {
                isParsingIdentifier = false
            } else if elementName == "entry" {
                let prescription = Prescription(prescriptionId: prescriptionId, accessCode: accessCode)
                prescriptions.append(prescription)
                prescriptionId = ""
                accessCode = ""
            }
        }
    )
    
    let parser = XMLParser(data: xmlString.data(using: .utf8)!)
    parser.delegate = delegate
    parser.parse()
    
    return prescriptions
}

extension Notification.Name {
    static let receivedERezeptBundlesFromAVS = Notification.Name("receivedERezeptBundlesFromAVS")
}

struct PrescriptionRetrieveView_Previews: PreviewProvider {
    static var previews: some View {
        PrescriptionRetrieveView()
    }
}
