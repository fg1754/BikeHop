//
//  BikeHopApp.swift
//  BikeHop - ISTE-454 final project
//
//  Frane Gobin (fg1754) and Nik Kaucic (nk5431)
//

import SwiftUI
import SwiftData

@main
struct BikeHopApp: App {
    @State private var location = LocationManager()
    @State private var stations = StationsViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(location)
                .environment(stations)
                .modelContainer(for: [FavoriteStation.self, Ride.self])
        }
    }
}
