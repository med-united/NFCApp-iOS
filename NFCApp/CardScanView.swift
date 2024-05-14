//
//  CardScanView.swift
//  NFCApp
//
//  Created by Beatriz on 08/05/2024.
//

import Foundation
import SwiftUI
import CoreNFC
import Egk

struct CardScanView: View {
    @State private var isShowingPopup = false
    
    var body: some View {
        VStack {
            Image("kartenverbindung_framed")
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 400)
                .padding(.bottom, 20)
            
            Text("SCHRITT 3")
                .font(.headline)
                .foregroundColor(.accentColor)
            
            Text("Karte scannen")
                .font(.title)
                .fontWeight(.bold)
                .padding(.bottom, 5)
                .padding(.top, 10)
            
            Text("Bitte Gesundheitskarte hinten auf das Handy legen")
                .font(.subheadline)
                .foregroundColor(.gray)
                .padding(.bottom, 5)
                .multilineTextAlignment(.center)
            
            Button(action: {
                isShowingPopup.toggle()
                Task {
                    await CardReaderManager()
                }
            }) {
                Label("Karte verbinden", systemImage: "person.text.rectangle")
                    .padding()
                    .foregroundColor(.white)
                    .background(Color.accentColor)
                    .cornerRadius(10)
            }
            .padding(.top, 10)
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                LogoNavigationBarItem()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $isShowingPopup, content: {
            CardScanPopupView(isShowingPopup: $isShowingPopup)
        })
    }
}

struct CardScanPopupView: View {
    @Binding var isShowingPopup: Bool
    @State private var progressValue: Float = 0.0
    @State private var isFinished = false
    
    var body: some View {
        VStack {
            Text("Bereit zum Scannen")
                .font(.headline)
                .padding(.top, 10)
            
            Image("nfc")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 150, height: 150)
            
            Text("NFC wird gelesen. Bitte Gesundheitskarte ruhig und lange genug an das Phone halten")
                .font(.subheadline)
                .padding(.top, 10)
                .multilineTextAlignment(.center)
            
            ProgressView(value: progressValue, total: 100)
                .padding(.top, 20)
            
            Button(action: {
                isShowingPopup = false
            }) {
                Text("Abbrechen")
                    .padding()
                    .foregroundColor(.white)
                    .background(Color.accentColor)
                    .cornerRadius(10)
            }
            .padding(.top, 20)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(20)
        .shadow(radius: 10)
        .padding()
    }
}

struct CardScanView_Previews: PreviewProvider {
    static var previews: some View {
        CardScanView()
    }
}

