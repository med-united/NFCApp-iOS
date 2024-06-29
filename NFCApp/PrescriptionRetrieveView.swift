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
    @State private var bundles: [Bundle] = []
    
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
            .navigationDestination(isPresented: $navigateToPrescriptionRedeemView) {
                PrescriptionRedeemView(prescriptions: prescriptions, bundles: bundles)
            }
            
            Spacer()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                LogoNavigationBarItem()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .receivedERezeptTokensFromAVS)) { notification in
            if let objectReceived = notification.object as? [String: Any],
               let base64Payload = objectReceived["payload"] as? String {
                
                if let data = Data(base64Encoded: base64Payload),
                   let jsonString = String(data: data, encoding: .utf8),
                   let jsonData = jsonString.data(using: .utf8) {
                    do {
                        if let jsonObject = try JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any],
                           let tokens = jsonObject["tokens"] as? String {
                            print("Tokens content: \(tokens)")
                            prescriptions = parseXmlPrescriptions(xmlString: tokens)
                            
                        } else {
                            print("Failed to extract tokens")
                        }
                    } catch {
                        print("Error parsing JSON: \(error)")
                    }
                } else {
                    print("Failed to convert jsonString to Data")
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .receivedERezeptBundlesFromAVS)) { notification in
            if let objectReceived = notification.object as? [String: Any],
               let base64Payload = objectReceived["payload"] as? String {
                
                if let data = Data(base64Encoded: base64Payload),
                   let jsonString = String(data: data, encoding: .utf8),
                   let jsonData = jsonString.data(using: .utf8) {
                    do {
                        if let jsonObject = try JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any],
                           let bundlesArray = jsonObject["bundles"] as? [String] {
                            
                            for bundleString in bundlesArray {
                                
                                if let bundle = parseXmlBundle(xmlString: bundleString) {
                                    bundles.append(bundle)
                                    
                                    print("Medication Name: \(bundle.medicationName ?? "")")
                                    print("PZN: \(bundle.medicationCode ?? "")")
                                    print("Prescription ID: \(bundle.prescriptionId ?? "")")
                                    print("---")
                                } else {
                                    print("Error parsing XML bundle: \(bundleString)")
                                }
                            }
                            
                        } else {
                            print("Failed to extract bundles")
                        }
                    } catch {
                        print("Error parsing JSON: \(error)")
                    }
                } else {
                    print("Failed to convert jsonString to Data")
                }
            }
        }
    }
}

struct Bundle: Hashable {
    var medicationName: String?
    var medicationCode: String?
    var prescriptionId: String?
}

class BundleParser: NSObject, XMLParserDelegate {
    var foundMedicationName: String?
    var foundMedicationCode: String?
    var foundPrescriptionId: String?
    var currentElement = ""
    var isCorrectCodeSystem = false
    var isCorrectIdentifierSystem = false
    
    func parseXmlBundle(xmlString: String) -> Bundle? {
        let data = xmlString.data(using: .utf8)!
        let parser = XMLParser(data: data)
        parser.delegate = self
        if parser.parse() {
            return Bundle(medicationName: foundMedicationName, medicationCode: foundMedicationCode, prescriptionId: foundPrescriptionId)
        }
        return nil
    }
    
    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String : String] = [:]) {
        currentElement = elementName
        if elementName == "coding" {
            isCorrectCodeSystem = false
        }
        if elementName == "identifier" {
            isCorrectIdentifierSystem = false
        }
        
        if elementName == "system" && attributeDict["value"] == "http://fhir.de/CodeSystem/ifa/pzn" {
            isCorrectCodeSystem = true
        }
        
        if elementName == "system" && attributeDict["value"] == "https://gematik.de/fhir/erp/NamingSystem/GEM_ERP_NS_PrescriptionId" {
            isCorrectIdentifierSystem = true
        }
        
        if isCorrectCodeSystem {
            if elementName == "code" {
                foundMedicationCode = attributeDict["value"]
            }
            if elementName == "text" {
                foundMedicationName = attributeDict["value"]
            }
        }
        
        if isCorrectIdentifierSystem {
            if elementName == "value" {
                foundPrescriptionId = attributeDict["value"]
            }
        }
    }
    
    func parser(_ parser: XMLParser, foundCharacters string: String) {
        if currentElement == "text" && isCorrectCodeSystem {
            foundMedicationName = string
        }
    }
    
    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
        currentElement = ""
    }
    
    func parser(_ parser: XMLParser, parseErrorOccurred parseError: Error) {
        print("XML Parse error: \(parseError.localizedDescription)")
    }
}

func parseXmlBundle(xmlString: String) -> Bundle? {
    let parser = BundleParser()
    return parser.parseXmlBundle(xmlString: xmlString)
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
            
            if isParsingIdentifier {
                if elementName == "system" {
                    systemValue = attributeDict["value"] ?? ""
                } else if elementName == "value" {
                    if systemValue == "https://gematik.de/fhir/erp/NamingSystem/GEM_ERP_NS_PrescriptionId" {
                        prescriptionId = attributeDict["value"] ?? ""
                    } else if systemValue == "https://gematik.de/fhir/erp/NamingSystem/GEM_ERP_NS_AccessCode" {
                        accessCode = attributeDict["value"] ?? ""
                    }
                }
            }
        },
        foundCharacters: { string in
            // no need to capture found characters as we're working with attributes
        },
        didEndElement: { elementName in
            if elementName == "identifier" {
                isParsingIdentifier = false
            } else if elementName == "entry" {
                if !prescriptionId.isEmpty && !accessCode.isEmpty {
                    let prescription = Prescription(prescriptionId: prescriptionId, accessCode: accessCode)
                    prescriptions.append(prescription)
                    prescriptionId = ""
                    accessCode = ""
                }
            }
        }
    )
    
    let parser = XMLParser(data: xmlString.data(using: .utf8)!)
    parser.delegate = delegate
    parser.parse()
    
    return prescriptions
}

extension Notification.Name {
    static let receivedERezeptTokensFromAVS = Notification.Name("receivedERezeptTokensFromAVS")
    static let receivedERezeptBundlesFromAVS = Notification.Name("receivedERezeptBundlesFromAVS")
}

struct PrescriptionRetrieveView_Previews: PreviewProvider {
    static var previews: some View {
        PrescriptionRetrieveView()
    }
}
