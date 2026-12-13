//
//  FavoriteStation.swift
//  BikeHop - ISTE-454 final project
//
//  Frane Gobin (fg1754) and Nik Kaucic (nk5431)
//

import Foundation
import SwiftData

@Model
final class FavoriteStation {
    @Attribute(.unique) var stationID: String
    var name: String
    var networkID: String
    var addedAt: Date

    init(stationID: String, name: String, networkID: String, addedAt: Date = .now) {
        self.stationID = stationID
        self.name = name
        self.networkID = networkID
        self.addedAt = addedAt
    }
}
