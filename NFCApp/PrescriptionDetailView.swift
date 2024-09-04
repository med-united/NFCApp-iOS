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

class PatientDataFetcher: ObservableObject {
    @Published var patient: Patient?
    @Published var error: Error?

    private typealias NetworkError = NSError

    func fetchPatient(givenName: String) {
        guard let url = makeURL(for: givenName) else {
            setError("Invalid URL")
            return
        }

        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self else { return }

            if let error = error {
                self.setError(error.localizedDescription)
                return
            }

            guard let data = data else {
                self.setError("No data received")
                return
            }

            do {
                let bundle = try JSONDecoder().decode(Bundle.self, from: data)
                DispatchQueue.main.async {
                    self.patient = self.extractPatient(from: bundle)
                }
            } catch {
                self.setError(error.localizedDescription)
            }
        }.resume()
    }

    private func makeURL(for givenName: String) -> URL? {
        var components = URLComponents(string: "https://hapi.fhir.org/baseR4/Patient")
        components?.queryItems = [
            URLQueryItem(name: "_profile", value: "https://gematik.de/fhir/isip/v1/Basismodul/StructureDefinition/ISiPPflegeempfaenger"),
            URLQueryItem(name: "given", value: givenName),
            URLQueryItem(name: "_count", value: "1")
        ]
        return components?.url
    }

    private func extractPatient(from bundle: ModelsR4.Bundle) -> Patient? {
        let decoder = JSONDecoder()

        return bundle.entry?
            .compactMap { entry in
                guard let resource = entry.resource else {
                    return nil
                }

                if resource.resourceType.lowercased() == "patient" {
                    do {
                        let resourceData = try JSONEncoder().encode(resource)
                        return try decoder.decode(Patient.self, from: resourceData)
                    } catch {
                        print("Failed to decode Patient: \(error)")
                        return nil
                    }
                }

                return nil
            }
            .first
    }

    private func setError(_ message: String) {
        DispatchQueue.main.async {
            self.error = NetworkError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: message])
        }
    }
}

struct PrescriptionDetailView: View {
    let prescriptionId: String
    let accessCode: String
    let bundles: [PrescriptionBundle]

    @StateObject private var patientDataFetcher = PatientDataFetcher()
    @State private var selectedBundle: PrescriptionBundle?

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            headerView
            Divider()
            generalDetailsView
            Divider()
            medicationDetailsView
            Divider()
            patientDetailsView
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
                            patientDataFetcher.fetchPatient(givenName: "Erika")
                            //patientDataFetcher.fetchPatient(givenName: givenName)
                        }
                    }
                }
            }
        }
    }

    private var patientDetailsView: some View {
        Group {
            if let patient = patientDataFetcher.patient {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Patient Details:")
                        .font(.headline)
                    DetailText(label: "ID:", value: patient.birthDate?.value?.description ?? "N/A")
                }
                .padding(.horizontal)
            } else if let error = patientDataFetcher.error {
                Text("Error fetching patient: \(error.localizedDescription)")
                    .font(.subheadline)
                    .foregroundColor(.red)
                    .padding(.horizontal)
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
