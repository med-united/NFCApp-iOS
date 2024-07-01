//
//  PrescriptionRedeemView.swift
//  NFCApp
//
//  Created by Beatriz on 24/06/2024.
//

import Foundation
import SwiftUI
import DataParsing

struct PrescriptionRedeemView: View {
    let prescriptions: [PrescriptionToken]
    let bundles: [PrescriptionBundle]
    @State private var selectedItem: PrescriptionToken?
    
    var body: some View {
        VStack {
            List(prescriptions, id: \.self, selection: $selectedItem) { prescription in
                NavigationLink(destination: PrescriptionDetailView(
                    prescriptionId: prescription.prescriptionId,
                    accessCode: prescription.accessCode,
                    bundles: bundles)
                ) {
                    VStack(alignment: .leading) {
                        Text(prescription.prescriptionId)
                            .font(.headline)
                            .padding(.bottom, 2)
                        Text(prescription.accessCode)
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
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

struct PrescriptionRedeemView_Previews: PreviewProvider {
    static var previews: some View {
        PrescriptionRedeemView(prescriptions: [
            PrescriptionToken(prescriptionId: "160.000.226.360.054.17", accessCode: "88d5129ede4c0ea54bd88b12fef4cfced2ed80594104e39f1c8e33ef3ebc5fed"),
            PrescriptionToken(prescriptionId: "160.000.226.360.054.18", accessCode: "98d5129ede4c0ea54bd88b12fef4cfced2ed80594104e39f1c8e33ef3ebc5ffg")
        ],
                               bundles: [PrescriptionBundle(medicationName: "Ibuprofen Atid 600mg 10 ST", medicationCode: "00027950", prescriptionId: "160.000.226.360.054.17"),
                                         PrescriptionBundle(medicationName: "BEN-U-RON 500 mg", medicationCode: "02622929", prescriptionId: "160.000.226.360.054.18")])
    }
}
