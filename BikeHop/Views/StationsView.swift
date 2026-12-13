//
//  StationsView.swift
//  BikeHop - ISTE-454 final project
//
//  Frane Gobin (fg1754) and Nik Kaucic (nk5431)
//

import SwiftUI
import CoreLocation
import SwiftData

struct StationsView: View {
    @Environment(StationsViewModel.self) private var viewModel
    @Environment(LocationManager.self) private var location
    @AppStorage("networkID") private var networkID = "nextbike-zagreb"
    @Query(sort: \FavoriteStation.addedAt) private var favorites: [FavoriteStation]

    private var sortedStations: [Station] {
        guard let userLocation = location.location else {
            return viewModel.stations.sorted { $0.name < $1.name }
        }
        let withDistance = viewModel.stations.map { station in
            (station: station, meters: distance(to: station, from: userLocation))
        }
        return withDistance.sorted { $0.meters < $1.meters }.map { $0.station }
    }

    private var favoriteStations: [Station] {
        let ids = favorites
            .filter { $0.networkID == networkID }
            .map { $0.stationID }
        return sortedStations.filter { ids.contains($0.id) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.stations.isEmpty {
                    ProgressView("Loading stations…")
                } else if viewModel.stations.isEmpty {
                    ContentUnavailableView {
                        Label("No stations", systemImage: "wifi.slash")
                    } description: {
                        Text(viewModel.errorMessage ?? "Pull down to try again.")
                    } actions: {
                        Button("Try again") {
                            Task { await viewModel.load(networkID: networkID) }
                        }
                    }
                } else {
                    List {
                        if let message = viewModel.errorMessage {
                            Label(message, systemImage: "wifi.slash")
                                .foregroundStyle(.orange)
                        }
                        if !favoriteStations.isEmpty {
                            Section("Favourites") {
                                ForEach(favoriteStations) { station in
                                    stationLink(station)
                                }
                            }
                        }
                        Section("All stations") {
                            ForEach(sortedStations) { station in
                                stationLink(station)
                            }
                        }
                    }
                }
            }
            .navigationTitle(viewModel.networkName.isEmpty ? "Stations" : viewModel.networkName)
            .bikeHopBackground()
            .refreshable { await viewModel.load(networkID: networkID) }
            .task(id: networkID) { await viewModel.load(networkID: networkID) }
        }
    }

    private func stationLink(_ station: Station) -> some View {
        NavigationLink(destination: StationDetailView(station: station,
                                                      distanceText: distanceText(for: station))) {
            StationRow(station: station, distanceText: distanceText(for: station))
        }
    }

    private func distance(to station: Station, from userLocation: CLLocation) -> CLLocationDistance {
        CLLocation(latitude: station.latitude, longitude: station.longitude).distance(from: userLocation)
    }

    private func distanceText(for station: Station) -> String? {
        guard let userLocation = location.location else { return nil }
        let meters = distance(to: station, from: userLocation)
        if meters < 1000 {
            return "\(Int(meters)) m"
        }
        return String(format: "%.1f km", meters / 1000)
    }
}

struct StationRow: View {
    let station: Station
    let distanceText: String?

    var body: some View {
        HStack {
            Image(systemName: "bicycle")
                .foregroundStyle(Color.bikes(station.freeBikes))
            VStack(alignment: .leading) {
                Text(station.name)
                    .font(.headline)
                if let slots = station.emptySlots {
                    Text("\(station.freeBikes) bikes · \(slots) free slots")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    Text("\(station.freeBikes) bikes")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            if let distanceText {
                Text(distanceText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    StationsView()
        .environment(StationsViewModel())
        .environment(LocationManager())
        .modelContainer(for: FavoriteStation.self, inMemory: true)
}
