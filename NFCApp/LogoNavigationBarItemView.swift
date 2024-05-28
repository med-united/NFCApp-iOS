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
        Image("logo")
            .resizable()
            .scaledToFit()
            .frame(width: 200)
    }
}
