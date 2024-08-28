//
//  PatientDetailView.swift
//  NFCApp
//
//  Created by Beatriz on 28/08/2024.
//

import Foundation
import SwiftUI
import Combine
import ModelsR4

struct PatientDetailView: View {
    let patient: Patient
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                
                // Needs to be generalized to use the official one
                Text("\(String(describing: patient.name?.first?.prefix?.first?.value ?? "")) \(String(describing: patient.name?.first?.given?.first?.value ?? "")) \(String(describing: patient.name?.first?.family?.value ?? ""))")
                    .font(.headline)
                
                Text("Id: \(String(describing: patient.id?.value ?? "unknown"))")
                    .font(.subheadline)
                
                Text("Birthdate: \(patient.birthDate?.value ?? "unknown")")
                    .font(.subheadline)
                
                Text("Gender: \(patient.gender?.value?.rawValue ?? "unknown")")
                    .font(.subheadline)
                
                if let deceased = patient.deceased {
                    switch deceased {
                    case .boolean(let fHIRBoolPrimitive):
                        let isDeceased = fHIRBoolPrimitive.value?.bool ?? false
                        Text("Deceased: \(isDeceased ? "Yes" : "No")")
                            .font(.subheadline)
                    case .dateTime(let fHIRDateTimePrimitive):
                        Text("Deceased Date: \(fHIRDateTimePrimitive.value?.date ?? "")")
                            .font(.subheadline)
                    }
                }
                
                // Needs to be generalized to find the identifier corresponding to the KVNR (http://fhir.de/sid/gkv/kvid-10)
                Text("KVNR: \(patient.identifier?.first?.value?.value ?? "unknown")")
                
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                LogoNavigationBarItem()
            }
        }
    }
}
