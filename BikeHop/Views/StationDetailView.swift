//
//  StationDetailView.swift
//  BikeHop - ISTE-454 final project
//
//  Frane Gobin (fg1754) and Nik Kaucic (nk5431)
//

import SwiftUI
import MapKit
import CoreLocation
import SwiftData

struct StationDetailView: View {
    let station: Station
    @Environment(LocationManager.self) private var location
    @Environment(\.modelContext) private var modelContext
    @Query private var favorites: [FavoriteStation]
    @AppStorage("networkID") private var networkID = "nextbike-zagreb"

    private var isFavorite: Bool {
        favorites.contains { $0.stationID == station.id }
    }

    var body: some View {
        Form {
            Section(header: Text("Availability")) {
                HStack {
                    Text("Free bikes")
                    Spacer()
                    Text("\(station.freeBikes)")
                        .bold()
                        .foregroundStyle(Color.bikes(station.freeBikes))
                }
                if let slots = station.emptySlots {
                    HStack {
                        Text("Free slots")
                        Spacer()
                        Text("\(slots)")
                            .bold()
                    }
                }
                HStack {
                    Text("Last update")
                    Spacer()
                    Text(lastUpdateText)
                        .foregroundStyle(.secondary)
                }
            }

            Section(header: Text("Location")) {
                if let distance = distanceText {
                    HStack {
                        Text("Distance")
                        Spacer()
                        Text(distance)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text("Turn on location to see the distance.")
                        .foregroundStyle(.secondary)
                }
                Button {
                    openWalkingDirections()
                } label: {
                    Label("Walking directions", systemImage: "figure.walk")
                }
                .buttonStyle(.borderedProminent)
                .tint(.blue)
            }

            Section {
                Button {
                    toggleFavorite()
                } label: {
                    Label(isFavorite ? "Remove from favourites" : "Add to favourites",
                          systemImage: isFavorite ? "heart.fill" : "heart")
                }
                .buttonStyle(.bordered)
                .tint(.pink)
            }
        }
        .navigationTitle(station.name)
        .bikeHopBackground()
        .navigationBarTitleDisplayMode(.inline)
    }

    private var lastUpdateText: String {
        let trimmed = String(station.timestamp.prefix(19)) + "Z"
        if let date = ISO8601DateFormatter().date(from: trimmed) {
            return date.formatted(date: .abbreviated, time: .shortened)
        }
        return station.timestamp
    }

    private var distanceText: String? {
        guard let userLocation = location.location else { return nil }
        let stationLocation = CLLocation(latitude: station.latitude, longitude: station.longitude)
        let meters = stationLocation.distance(from: userLocation)
        if meters < 1000 {
            return "\(Int(meters)) m"
        }
        return String(format: "%.1f km", meters / 1000)
    }

    private func openWalkingDirections() {
        let stationLocation = CLLocation(latitude: station.latitude,
                                         longitude: station.longitude)
        let mapItem = MKMapItem(location: stationLocation, address: nil)
        mapItem.name = station.name
        mapItem.openInMaps(launchOptions: [
            MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeWalking
        ])
    }

    private func toggleFavorite() {
        if let existing = favorites.first(where: { $0.stationID == station.id }) {
            modelContext.delete(existing)
        } else {
            modelContext.insert(FavoriteStation(stationID: station.id,
                                                name: station.name,
                                                networkID: networkID))
        }
    }
}

#Preview {
    NavigationStack {
        StationDetailView(station: Station(id: "1",
                                           name: "Trg bana Jelačića",
                                           latitude: 45.8131,
                                           longitude: 15.9775,
                                           freeBikes: 5,
                                           emptySlots: 7,
                                           timestamp: "2026-12-13T12:00:00.000000Z"))
    }
    .environment(LocationManager())
    .modelContainer(for: FavoriteStation.self, inMemory: true)
}
