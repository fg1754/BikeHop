//
//  BikeColors.swift
//  BikeHop - ISTE-454 final project
//
//  Frane Gobin (fg1754) and Nik Kaucic (nk5431)
//

import SwiftUI

extension Color {
    static func bikes(_ count: Int) -> Color {
        switch count {
        case 0:     return .red
        case 1...2: return .orange
        default:    return .green
        }
    }
}

extension View {
    func bikeHopBackground() -> some View {
        self
            .scrollContentBackground(.hidden)
            .background(
                LinearGradient(
                    colors: [Color.green.opacity(0.35),
                             Color.teal.opacity(0.15),
                             Color(.systemGroupedBackground)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            )
    }
}
