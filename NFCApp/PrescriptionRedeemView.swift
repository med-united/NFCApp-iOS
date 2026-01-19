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
    @State private var prescriptions: [PrescriptionToken]
    let bundles: [PrescriptionBundle]
    @State private var selectedItems = Set<PrescriptionToken>()
    @State private var showingAlert = false
    
    init(prescriptions: [PrescriptionToken], bundles: [PrescriptionBundle]) {
        self._prescriptions = State(initialValue: prescriptions)
        self.bundles = bundles
    }
    
    var body: some View {
        VStack {
            if prescriptions.isEmpty {
                Text("Es wurden keine Rezepte auf Ihrer Karte gefunden.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .padding()
                
                Spacer()
            } else {
                List {
                    ForEach(prescriptions, id: \.self) { prescription in
                        HStack {
                            HStack {
                                if selectedItems.contains(prescription) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(AppColors.baderITBlue)
                                } else {
                                    Image(systemName: "circle")
                                        .foregroundColor(AppColors.baderITBlue)
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if selectedItems.contains(prescription) {
                                    selectedItems.remove(prescription)
                                } else {
                                    selectedItems.insert(prescription)
                                }
                            }
                            
                            VStack(alignment: .leading) {
                                Text(prescription.prescriptionId)
                                    .font(.headline)
                                    .padding(.bottom, 2)
                                Text(prescription.accessCode)
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }
                            .padding(.leading, 5)
                            
                            Spacer()
                            
                            NavigationLink(destination: PrescriptionDetailView(
                                prescriptionId: prescription.prescriptionId,
                                accessCode: prescription.accessCode,
                                bundles: bundles)
                            ) {
                                EmptyView()
                            }
                            .frame(width: 1)
                        }
                        .padding(.trailing)
                    }
                }
                .padding()
                
                if !selectedItems.isEmpty {
                    Button(action: {
                        showingAlert = true
                    }) {
                        Text("Zum Warenkorb hinzufügen")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .background(AppColors.baderITBlue)
                            .cornerRadius(10)
                            .padding()
                    }
                    .alert(isPresented: $showingAlert) {
                        Alert(
                            title: Text("Sie haben \(selectedItems.count) \(selectedItems.count == 1 ? "Rezept" : "Rezepte") bestellt"),
                            dismissButton: .default(Text("Ok")) {
                                prescriptions.removeAll { selectedItems.contains($0) }
                                selectedItems.removeAll()
                            }
                        )
                    }
                }
            }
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
