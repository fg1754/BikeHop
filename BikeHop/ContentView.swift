//
//  ContentView.swift
//  BikeHop - ISTE-454 final project
//
//  Frane Gobin (fg1754) and Nik Kaucic (nk5431)
//


import SwiftUI
import SwiftData

enum AppTab: Hashable {
    case map, stations, rides, city
}

struct ContentView: View {
    @State private var selectedTab = AppTab.stations
    @Environment(LocationManager.self) private var location

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Map", systemImage: "map", value: AppTab.map) {
                MapView()
            }
            Tab("Stations", systemImage: "bicycle", value: AppTab.stations) {
                StationsView()
            }
            Tab("Rides", systemImage: "clock.arrow.circlepath", value: AppTab.rides) {
                RidesView()
            }
            Tab("City", systemImage: "building.2", value: AppTab.city) {
                CityView()
            }
        }
        .task { await location.startCurrentLocationUpdates() }
    }
}

#Preview {
    ContentView()
        .environment(LocationManager())
        .environment(StationsViewModel())
        .modelContainer(for: [FavoriteStation.self, Ride.self], inMemory: true)
}
