//
//  PrescriptionDetailView.swift
//  NFCApp
//
//  Created by Beatriz on 02/07/2024.
//

import Foundation
import SwiftUI
import DataParsing
import ModelsR4

struct PrescriptionDetailView: View {
    let prescriptionId: String
    let accessCode: String
    let bundles: [PrescriptionBundle]

    @State private var selectedBundle: PrescriptionBundle?

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            headerView
            Divider()
            generalDetailsView
            Divider()
            medicationDetailsView
            Divider()
            Spacer()
        }
        .padding()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                LogoNavigationBarItem()
            }
        }
    }

    private var headerView: some View {
        Text("E-Rezept")
            .font(.title)
            .fontWeight(.bold)
            .padding(.bottom, 20)
            .frame(maxWidth: .infinity, alignment: .center)
    }

    private var generalDetailsView: some View {
        Group {
            DetailText(label: "Prescription ID:", value: prescriptionId)
            DetailText(label: "Access Code:", value: accessCode)
        }
        .padding(.horizontal)
    }

    private var medicationDetailsView: some View {
        let matchingBundles = bundles.filter { $0.prescriptionId == prescriptionId }

        return Group {
            if matchingBundles.isEmpty {
                Text("Medication details not found.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .padding(.horizontal)
            } else {
                ForEach(matchingBundles, id: \.self) { bundle in
                    Group {
                        DetailText(label: "Medikamente:", value: bundle.medicationName ?? "N/A")
                        DetailText(label: "PZN:", value: bundle.medicationCode ?? "N/A")
                        DetailText(label: "Given name:", value: bundle.patientGivenName ?? "N/A")
                        DetailText(label: "Family name:", value: bundle.patientFamilyName ?? "N/A")
                    }
                    .padding(.horizontal)
                    .onAppear {
                        if let givenName = bundle.patientGivenName {
                            selectedBundle = bundle
                        }
                    }
                }
            }
        }
    }
}

struct DetailText: View {
    let label: String
    let value: String

    var body: some View {
        HStack(alignment: .top) {
            Text(label)
                .font(.headline)
                .padding(5)
                .background(Color.blue.opacity(0.2))
                .cornerRadius(5)
            Spacer()
            Text(value)
                .font(.body)
                .padding(5)
                .background(Color.gray.opacity(0.2))
                .cornerRadius(5)
        }
    }
}

struct PrescriptionDetailView_Previews: PreviewProvider {
    static var previews: some View {
        PrescriptionDetailView(
            prescriptionId: "160.000.226.360.054.17",
            accessCode: "88d5129ede4c0ea54bd88b12fef4cfced2ed80594104e39f1c8e33ef3ebc5fed",
            bundles: [
                PrescriptionBundle(
                    medicationName: "Ibuprofen Atid 600mg 10 ST",
                    medicationCode: "00027950",
                    prescriptionId: "160.000.226.360.054.17"
                ),
                PrescriptionBundle(
                    medicationName: "BEN-U-RON 500 mg",
                    medicationCode: "02622929",
                    prescriptionId: "160.000.226.360.054.18"
                )
            ]
        )
    }
}
