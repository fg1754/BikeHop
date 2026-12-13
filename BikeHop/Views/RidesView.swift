//
//  RidesView.swift
//  BikeHop - ISTE-454 final project
//
//  Frane Gobin (fg1754) and Nik Kaucic (nk5431)
//

import SwiftUI
import SwiftData
import CoreLocation
import Pow

struct RidesView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(StationsViewModel.self) private var viewModel
    @AppStorage("networkID") private var networkID = "nextbike-zagreb"
    @Query(sort: \Ride.startedAt, order: .reverse) private var rides: [Ride]
    @State private var selectedStationID = ""
    @State private var rideToDelete: Ride?
    @State private var showDeleteAlert = false

    private var activeRide: Ride? {
        rides.first { $0.endedAt == nil }
    }

    private var finishedRides: [Ride] {
        rides.filter { $0.endedAt != nil }
    }

    private var weekRides: [Ride] {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: .now) ?? .now
        return finishedRides.filter { $0.startedAt >= weekAgo }
    }
    
    private var pickerStations: [Station] {
        let sorted = viewModel.stations.sorted { $0.name < $1.name }
        guard let ride = activeRide else { return sorted }
        return sorted.filter { $0.name != ride.startStationName }
    }

    private func durationText(_ seconds: TimeInterval) -> String {
        let total = Int(seconds)
        return "\(total / 60) min \(total % 60) s"
    }

    private func distanceText(_ meters: Double) -> String {
        if meters < 1000 {
            return "\(Int(meters)) m"
        }
        return String(format: "%.1f km", meters / 1000)
    }

    var body: some View {
        NavigationStack {
            List {
                Section(activeRide == nil ? "Start a ride" : "Ride in progress") {
                    if let ride = activeRide {
                        Text("From \(ride.startStationName)")
                            .font(.headline)
                        Text(ride.startedAt, style: .timer)
                            .font(.title2)
                            .monospacedDigit()
                    }
                    Picker("Station", selection: $selectedStationID) {
                        Text("Choose a station").tag("")
                        ForEach(pickerStations) { station in
                            Text(station.name).tag(station.id)
                        }
                    }
                    .pickerStyle(.navigationLink)
                    Button {
                        if activeRide == nil {
                            startRide()
                        } else {
                            endRide()
                        }
                    } label: {
                        Text(activeRide == nil ? "Start ride" : "End ride")
                            .bold()
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .tint(activeRide == nil ? .green : .red)
                    .disabled(selectedStationID.isEmpty)
                }

                Section("Last 7 days") {
                    HStack {
                        Text("Rides")
                        Spacer()
                        Text("\(weekRides.count)")
                            .foregroundStyle(.secondary)
                    }
                    .changeEffect(
                        .spray(layer: .named("rides")) {
                            Image(systemName: "star.fill")
                                .font(.largeTitle)
                                .foregroundStyle(.yellow)
                        },
                        value: finishedRides.count
                    )
                    HStack {
                        Text("Time")
                        Spacer()
                        Text(durationText(weekRides.reduce(0) { $0 + ($1.duration ?? 0) }))
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("Distance")
                        Spacer()
                        Text(distanceText(weekRides.reduce(0) { $0 + ($1.distanceMeters ?? 0) }))
                            .foregroundStyle(.secondary)
                    }
                }

                Section("History") {
                    if finishedRides.isEmpty {
                        ContentUnavailableView("No rides yet",
                                               systemImage: "bicycle",
                                               description: Text("Pick a station above to start your first ride."))
                    } else {
                        ForEach(finishedRides) { ride in
                            VStack(alignment: .leading) {
                                Text("\(ride.startStationName) → \(ride.endStationName ?? "")")
                                    .font(.headline)
                                Text(ride.startedAt, format: .dateTime.day().month().hour().minute())
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Text("\(durationText(ride.duration ?? 0)) · \(distanceText(ride.distanceMeters ?? 0))")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            .swipeActions {
                                Button("Delete", role: .destructive) {
                                    rideToDelete = ride
                                    showDeleteAlert = true
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Rides")
            .bikeHopBackground()
            .particleLayer(name: "rides")
            .task {
                if viewModel.stations.isEmpty {
                    await viewModel.load(networkID: networkID)
                }
            }
            .alert("Delete this ride?", isPresented: $showDeleteAlert) {
                Button("Delete", role: .destructive) {
                    if let rideToDelete {
                        modelContext.delete(rideToDelete)
                    }
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("This can't be undone.")
            }
        }
    }

    private func startRide() {
        guard let station = viewModel.stations.first(where: { $0.id == selectedStationID }) else { return }
        modelContext.insert(Ride(
            startStationName: station.name,
            networkID: networkID,
            startLatitude: station.latitude,
            startLongitude: station.longitude
        ))
        selectedStationID = ""
    }

    private func endRide() {
        guard let ride = activeRide,
              let station = viewModel.stations.first(where: { $0.id == selectedStationID }) else { return }
        ride.endStationName = station.name
        ride.endedAt = .now
        let startLocation = CLLocation(latitude: ride.startLatitude, longitude: ride.startLongitude)
        let endLocation = CLLocation(latitude: station.latitude, longitude: station.longitude)
        ride.distanceMeters = startLocation.distance(from: endLocation)
        selectedStationID = ""
    }
}

#Preview {
    RidesView()
        .environment(StationsViewModel())
        .modelContainer(for: [FavoriteStation.self, Ride.self], inMemory: true)
}
