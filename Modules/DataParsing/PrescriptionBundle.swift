//
//  PrescriptionBundle.swift
//  DataParsing
//
//  Created by Beatriz on 01/07/2024.
//

import Foundation

public struct PrescriptionBundle: Hashable {
    public let medicationName: String?
    public let medicationCode: String?
    public let prescriptionId: String?
    public let patientGivenName: String?
    public let patientFamilyName: String?
    
    public init(medicationName: String? = nil, medicationCode: String? = nil, prescriptionId: String? = nil, patientGivenName: String? = nil, patientFamilyName: String? = nil) {
        self.medicationName = medicationName
        self.medicationCode = medicationCode
        self.prescriptionId = prescriptionId
        self.patientGivenName = patientGivenName
        self.patientFamilyName = patientFamilyName
    }
}
