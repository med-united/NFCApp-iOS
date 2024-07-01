//
//  TokensParser.swift
//  DataParsing
//
//  Created by Beatriz on 01/07/2024.
//

import Foundation

public class TokensParser {
    public static func parseXmlPrescriptions(xmlString: String) -> [PrescriptionToken] {
        var prescriptions: [PrescriptionToken] = []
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
                        let prescription = PrescriptionToken(prescriptionId: prescriptionId, accessCode: accessCode)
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
}
