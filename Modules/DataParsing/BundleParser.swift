//
//  BundleParser.swift
//  DataParsing
//
//  Created by Beatriz on 01/07/2024.
//

import Foundation

public class BundleParser: NSObject, XMLParserDelegate {
    var medicationName = ""
    var pzn = ""
    var prescriptionId = ""
    var currentElement = ""
    var patientGivenName = ""
    var patientFamilyName = ""
    var isCorrectCodeSystem = false
    var isCorrectIdentifierSystem = false
    var isInsideName = false
    
    public func parseXmlBundle(xmlString: String) -> PrescriptionBundle? {
        let data = xmlString.data(using: .utf8)!
        let parser = XMLParser(data: data)
        parser.delegate = self
        if parser.parse() {
            return PrescriptionBundle(medicationName: medicationName, medicationCode: pzn, prescriptionId: prescriptionId, patientGivenName: patientGivenName, patientFamilyName: patientFamilyName)
        }
        return nil
    }
    
    public func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String : String] = [:]) {
        currentElement = elementName
        
        if elementName == "name" {
            isInsideName = true
        }
        if isInsideName {
            if elementName == "family" {
                patientFamilyName = attributeDict["value"] ?? ""
            }
            if elementName == "given" {
                patientGivenName = attributeDict["value"] ?? ""
                isInsideName = false
            }
        }
        
        if elementName == "system" && attributeDict["value"] == "http://fhir.de/CodeSystem/ifa/pzn" {
            isCorrectCodeSystem = true
        }
        if isCorrectCodeSystem {
            if elementName == "code" {
                pzn = attributeDict["value"] ?? ""
            }
            if elementName == "text" {
                medicationName = attributeDict["value"] ?? ""
                isCorrectCodeSystem = false
            }
        }
        
        if elementName == "system" && attributeDict["value"] == "https://gematik.de/fhir/erp/NamingSystem/GEM_ERP_NS_PrescriptionId" {
            isCorrectIdentifierSystem = true
        }
        if isCorrectIdentifierSystem {
            if elementName == "value" {
                prescriptionId = attributeDict["value"] ?? ""
                isCorrectIdentifierSystem = false
            }
        }
    }
    
    public func parser(_ parser: XMLParser, parseErrorOccurred parseError: Error) {
        print("XML Parse error: \(parseError.localizedDescription)")
    }
}

public func parseXmlBundle(xmlString: String) -> PrescriptionBundle? {
    let parser = BundleParser()
    return parser.parseXmlBundle(xmlString: xmlString)
}
