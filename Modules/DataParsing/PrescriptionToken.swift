//
//  PrescriptionToken.swift
//  DataParsing
//
//  Created by Beatriz on 01/07/2024.
//

import Foundation

public struct PrescriptionToken: Hashable {
    public let prescriptionId: String
    public let accessCode: String
    
    public init(prescriptionId: String, accessCode: String) {
        self.prescriptionId = prescriptionId
        self.accessCode = accessCode
    }
}
