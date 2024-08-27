//
//  PatientManagementView.swift
//  NFCApp
//
//  Created by Beatriz on 27/08/2024.
//

import Foundation
import SwiftUI

struct PatientManagementView: View {
    //@StateObject var viewModel: PatientManagementViewModel
    
    var body: some View {
        NavigationStack {
            VStack {
                HStack {
                    Text("PatientManagementView")
                        .font(.title)
                        .fontWeight(.medium)
                    Spacer()
                }
                .padding(.horizontal, 20)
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
