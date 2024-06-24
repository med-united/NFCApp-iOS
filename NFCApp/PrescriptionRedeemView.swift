//
//  PrescriptionRedeemView.swift
//  NFCApp
//
//  Created by Beatriz on 24/06/2024.
//

import Foundation
import SwiftUI

struct PrescriptionRedeemView: View {
    let prescriptions: [Prescription]
    @State private var selectedItem: Prescription?
    
    var body: some View {
        VStack {
            List(prescriptions, id: \.self, selection: $selectedItem) { prescription in
                NavigationLink(destination: PrescriptionDetailView(item: prescription.prescriptionId)) {
                    Text(prescription.prescriptionId)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.gray.opacity(0.2))
                }
                .tag(prescription)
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

struct PrescriptionDetailView: View {
    let item: String
    
    var body: some View {
        VStack {
            Text("Details for \(item)")
                .font(.largeTitle)
                .padding()
            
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

struct PrescriptionRedeemView_Previews: PreviewProvider {
    static var previews: some View {
        PrescriptionRedeemView(prescriptions: [
            Prescription(prescriptionId: "160.000.226.360.054.17", accessCode: "88d5129ede4c0ea54bd88b12fef4cfced2ed80594104e39f1c8e33ef3ebc5fed")
        ])
    }
}
