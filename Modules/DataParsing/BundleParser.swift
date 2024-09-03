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
    var isInsidePatient = false
    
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
        
        switch elementName {
            
        case "Patient":
            isInsidePatient = true
            
        case "name":
            isInsideName = true
            
        case "family":
            if isInsidePatient && isInsideName {
                patientFamilyName = attributeDict["value"] ?? ""
            }
            
        case "given":
            if isInsidePatient && isInsideName {
                patientGivenName = attributeDict["value"] ?? ""
                isInsidePatient = false
                isInsideName = false
            }
            
        case "system":
            if attributeDict["value"] == "http://fhir.de/CodeSystem/ifa/pzn" {
                isCorrectCodeSystem = true
            } else if attributeDict["value"] == "https://gematik.de/fhir/erp/NamingSystem/GEM_ERP_NS_PrescriptionId" {
                isCorrectIdentifierSystem = true
            }
            
        case "code":
            if isCorrectCodeSystem {
                pzn = attributeDict["value"] ?? ""
            }
            
        case "text":
            if isCorrectCodeSystem {
                medicationName = attributeDict["value"] ?? ""
                isCorrectCodeSystem = false
            }
            
        case "value":
            if isCorrectIdentifierSystem {
                prescriptionId = attributeDict["value"] ?? ""
                isCorrectIdentifierSystem = false
            }
            
        default:
            break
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
