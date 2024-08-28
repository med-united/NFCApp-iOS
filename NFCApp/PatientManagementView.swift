//
//  PatientManagementView.swift
//  NFCApp
//
//  Created by Beatriz on 27/08/2024.
//

import Foundation
import SwiftUI
import Combine
import ModelsR4

class PatientManagementViewModel: ObservableObject {
    @Published var patients: [Patient] = []
    @Published var isLoading: Bool = false
    @Published var error: Error? = nil
    
    private var cancellables = Set<AnyCancellable>()
    
    func fetchPatients() {
        guard let url = URL(string: "https://hapi.fhir.org/baseR4/Patient?_profile=https://gematik.de/fhir/isip/v1/Basismodul/StructureDefinition/ISiPPflegeempfaenger&_count=50") else {
            DispatchQueue.main.async {
                self.error = NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"])
            }
            return
        }
        
        DispatchQueue.main.async {
            self.isLoading = true
        }
        
        URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .sink(receiveCompletion: { completion in
                DispatchQueue.main.async {
                    self.isLoading = false
                    if case .failure(let error) = completion {
                        self.error = error
                    }
                }
            }, receiveValue: { data in
                do {
                    try self.processBundleData(data)
                } catch {
                    DispatchQueue.main.async {
                        self.error = error
                    }
                }
            })
            .store(in: &cancellables)
    }
    
    private func processBundleData(_ data: Data) throws {
        let decoder = JSONDecoder()
        
        let bundle = try decoder.decode(Bundle.self, from: data)
        
        let patients: [Patient] = bundle.entry?.compactMap { entry in
            guard let resource = entry.resource,
                  resource.resourceType.lowercased() == "patient" else {
                return nil
            }
            
            do {
                let patientData = try JSONEncoder().encode(resource)
                return try decoder.decode(Patient.self, from: patientData)
            } catch {
                return nil
            }
        } ?? []
        
        DispatchQueue.main.async {
            self.patients = patients
        }
    }
}

struct PatientRow: View {
    let patient: Patient
    
    var body: some View {
        NavigationLink(destination: PatientDetailView(patient: patient)) {
            VStack(alignment: .leading) {
                Text("\(String(describing: patient.name?.first?.prefix?.first?.value ?? "")) \(String(describing: patient.name?.first?.given?.first?.value ?? "")) \(String(describing: patient.name?.first?.family?.value ?? ""))")
                    .font(.headline)
                
                Text("\(patient.birthDate?.value ?? "unknown")")
                    .font(.subheadline)
            }
            .padding(.vertical, 8)
        }
    }
}

struct PatientManagementView: View {
    @StateObject private var viewModel = PatientManagementViewModel()
    
    var body: some View {
        NavigationStack {
            VStack {
                if viewModel.isLoading {
                    ProgressView("Loading...")
                } else if let error = viewModel.error {
                    Text("Error: \(error.localizedDescription)")
                        .foregroundColor(.red)
                } else {
                    List(viewModel.patients, id: \.id) { patient in
                        PatientRow(patient: patient)
                    }
                }
            }
            .onAppear {
                viewModel.fetchPatients()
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
