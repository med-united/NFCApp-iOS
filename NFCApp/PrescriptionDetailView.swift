//
//  PrescriptionDetailView.swift
//  NFCApp
//
//  Created by Beatriz on 02/07/2024.
//

import Foundation
import SwiftUI
import DataParsing

struct PrescriptionDetailView: View {
    let prescriptionId: String
    let accessCode: String
    let bundles: [PrescriptionBundle]
    
    var body: some View {
        VStack {
            Text("Details for Prescription")
                .font(.largeTitle)
                .padding()
            
            Text("Prescription ID: \(prescriptionId)")
                .font(.headline)
                .padding(.top)
            
            Text("Access Code: \(accessCode)")
                .font(.headline)
                .padding(.top)
            
            if let bundle = bundles.first(where: { $0.prescriptionId == prescriptionId }) {
                Text("Medication Name: \(bundle.medicationName ?? "")")
                    .font(.headline)
                    .padding(.top)
                
                Text("PZN: \(bundle.medicationCode ?? "")")
                    .font(.headline)
                    .padding(.top)
            } else {
                Text("Medication details not found.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .padding(.top)
            }
            
            Spacer()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                LogoNavigationBarItem()
            }
        }
    }
}
