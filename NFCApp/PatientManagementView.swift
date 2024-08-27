//
//  PatientManagementView.swift
//  NFCApp
//
//  Created by Beatriz on 27/08/2024.
//

import Foundation
import SwiftUI
import Combine

class PatientManagementViewModel: ObservableObject {
    @Published var patients: [Patient] = []
    @Published var isLoading: Bool = false
    @Published var error: Error? = nil
    
    private var cancellables = Set<AnyCancellable>()
    
    func fetchPatients() {
        
        // Fetch 50 Patient FHIR resources
        // guard let url = URL(string: "https://hapi.fhir.org/baseR4/Patient?_count=50")
        
        // Fetch 50 Patient FHIR resources with ISiP profile
        guard let url = URL(string: "https://hapi.fhir.org/baseR4/Patient?_profile=https://gematik.de/fhir/isip/v1/Basismodul/StructureDefinition/ISiPPflegeempfaenger&_count=50")
                
        else {
            self.error = NSError(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"])
            return
        }
        
        self.isLoading = true
        
        URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: BundleResource.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: { completion in
                self.isLoading = false
                if case .failure(let error) = completion {
                    self.error = error
                }
            }, receiveValue: { bundle in
                self.patients = bundle.entry.map { $0.resource }
            })
            .store(in: &cancellables)
    }
}

// TO BE CHANGED (data models)
struct BundleResource: Codable {
    let entry: [Entry]
    
    struct Entry: Codable {
        let resource: Patient
    }
}

struct Patient: Codable, Identifiable {
    var id: String
    var gender: String?
    
    enum CodingKeys: String, CodingKey {
        case id = "id"
        case gender = "gender"
    }
}

struct PatientRow: View {
    let patient: Patient
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("ID: \(patient.id)")
                .font(.headline)
            Text("Gender: \(patient.gender ?? "unknown")")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 8)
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
                    List(viewModel.patients) { patient in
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
