//
//  LogoNavigationBarItem.swift
//  NFCApp
//
//  Created by Beatriz on 28/05/2024.
//

import Foundation
import SwiftUI

struct LogoNavigationBarItem: View {
    var body: some View {
        VStack(spacing: 0) {
            Image("logo")
                .resizable()
                .scaledToFit()
                .frame(width: 200)
                .padding(.bottom, 10)
            
            Divider()
                .background(Color.gray.opacity(0.5))
        }
    }
}
