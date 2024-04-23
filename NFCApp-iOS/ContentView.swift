//
//  ContentView.swift
//  NFCApp-iOS
//
//  Created by Beatriz Correia on 18/04/2024.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        NavigationView {
            VStack {
                Spacer().frame(height: 50)
                
                Image("erezept_website_einloesen")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 200)
                
                Text("E-Rezept einlösen")
                    .font(.title)
                    .fontWeight(.bold)
                    .padding()
                
                Text("Wie möchten Sie Ihr E-Rezept einlösen?")
                    .font(.headline)
                    .foregroundColor(.gray)
                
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
}

struct LogoNavigationBarItem: View {
    var body: some View {
        Image("logo")
            .resizable()
            .scaledToFit()
            .frame(width: 200)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
