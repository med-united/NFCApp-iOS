//
//  AppColors.swift
//  NFCApp
//
//  Created by Beatriz on 18/01/2026.
//

import SwiftUI
import UIKit

extension UIColor {
    convenience init(hex: String, alpha: CGFloat = 1.0) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)

        let r, g, b: UInt64
        switch cleaned.count {
        case 6: // RRGGBB
            (r, g, b) = (int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        case 3: // RGB (shorthand)
            let rr = (int >> 8) & 0xF
            let gg = (int >> 4) & 0xF
            let bb = int & 0xF
            (r, g, b) = (rr * 17, gg * 17, bb * 17)
        default:
            (r, g, b) = (0, 0, 0)
        }

        self.init(
            red: CGFloat(r) / 255.0,
            green: CGFloat(g) / 255.0,
            blue: CGFloat(b) / 255.0,
            alpha: alpha
        )
    }
}

enum AppColors {

    static let baderITBlueUIColor: UIColor = UIColor { traitCollection in
        let hex = (traitCollection.userInterfaceStyle == .dark)
            ? "#1A5FB4"   // Dark Mode
            : "#0c5d94"   // Light Mode

        return UIColor(hex: hex)
    }

    static let baderITBlue: Color = Color(baderITBlueUIColor)

}
