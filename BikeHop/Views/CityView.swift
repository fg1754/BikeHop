//
//  CityView.swift
//  BikeHop - ISTE-454 final project
//
//  Frane Gobin (fg1754) and Nik Kaucic (nk5431)
//

import SwiftUI
import CoreLocation

struct CityView: View {
    @State private var cities = CitiesViewModel()
    @Environment(LocationManager.self) private var location
    @AppStorage("networkID") private var networkID = "nextbike-zagreb"

    var body: some View {
        NavigationStack {
            Group {
                if cities.isLoading && cities.networks.isEmpty {
                    ProgressView("Loading cities…")
                } else if cities.networks.isEmpty {
                    ContentUnavailableView {
                        Label("No cities", systemImage: "wifi.slash")
                    } description: {
                        Text(cities.errorMessage ?? "Tap Try again to reload.")
                    } actions: {
                        Button("Try again") {
                            Task { await cities.load() }
                        }
                    }
                } else {
                    List {
                        if cities.searchText.isEmpty, let nearest = cities.nearest(to: location.location) {
                            Section("Suggested near you") {
                                CityRow(
                                    network: nearest,
                                    isSelected: nearest.id == networkID,
                                    onSelect: { networkID = nearest.id }
                                )
                            }
                        }
                        Section("All cities") {
                            ForEach(cities.filtered) { network in
                                CityRow(
                                    network: network,
                                    isSelected: network.id == networkID,
                                    onSelect: { networkID = network.id }
                                )
                            }
                        }
                    }
                }
            }
            .navigationTitle("City")
            .bikeHopBackground()
            .task { await cities.load() }
            .searchable(text: $cities.searchText, prompt: "Search city or country code")
            .onAppear { location.requestPermission() }
        }
    }
}

struct CityRow: View {
    let network: Network
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            HStack {
                VStack(alignment: .leading) {
                    Text(network.location.city)
                        .font(.headline)
                    Text("\(network.name), \(network.location.country)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.tint)
                }
            }
        }
        .foregroundStyle(.primary)
    }
}

#Preview {
    CityView()
        .environment(LocationManager())
}
