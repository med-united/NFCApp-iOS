//
//  Item.swift
//  NFCApp-iOS
//
//  Created by Beatriz Correia on 18/04/2024.
//

import Foundation
import SwiftData

@Model
public final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
