//
//  BundleParser.swift
//  DataParsing
//
//  Created by Beatriz on 01/07/2024.
//

import Foundation

public class BundleParser: NSObject, XMLParserDelegate {
    var foundMedicationName: String?
    var foundMedicationCode: String?
    var foundPrescriptionId: String?
    var currentElement = ""
    var isCorrectCodeSystem = false
    var isCorrectIdentifierSystem = false
    
    public func parseXmlBundle(xmlString: String) -> PrescriptionBundle? {
        let data = xmlString.data(using: .utf8)!
        let parser = XMLParser(data: data)
        parser.delegate = self
        if parser.parse() {
            return PrescriptionBundle(medicationName: foundMedicationName, medicationCode: foundMedicationCode, prescriptionId: foundPrescriptionId)
        }
        return nil
    }
    
    public func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String : String] = [:]) {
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
    
    public func parser(_ parser: XMLParser, foundCharacters string: String) {
        if currentElement == "text" && isCorrectCodeSystem {
            foundMedicationName = string
        }
    }
    
    public func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
        currentElement = ""
    }
    
    public func parser(_ parser: XMLParser, parseErrorOccurred parseError: Error) {
        print("XML Parse error: \(parseError.localizedDescription)")
    }
}

public func parseXmlBundle(xmlString: String) -> PrescriptionBundle? {
    let parser = BundleParser()
    return parser.parseXmlBundle(xmlString: xmlString)
}
