//
//  TripStore.swift
//  Daily Trip Notes
//
//  Created by Dan Wassink on 8/10/25.
//

import Foundation
import SwiftUI

class TripStore: ObservableObject {
    @Published var trips: [Trip] = []
    
    init() {
        loadTrips()
    }
    
    func addTrip(_ trip: Trip) {
        trips.append(trip)
        saveTrips()
    }
    
    func updateTrip(_ trip: Trip) {
        if let index = trips.firstIndex(where: { $0.id == trip.id }) {
            trips[index] = trip
            saveTrips()
        }
    }
    
    func deleteTrips(at offsets: IndexSet) {
        trips.remove(atOffsets: offsets)
        saveTrips()
    }
    
    func deleteTrip(_ trip: Trip) {
        trips.removeAll { $0.id == trip.id }
        saveTrips()
    }
    
    func getTrip(by id: UUID) -> Trip? {
        trips.first { $0.id == id }
    }
    
    private func saveTrips() {
        if let encoded = try? JSONEncoder().encode(trips) {
            UserDefaults.standard.set(encoded, forKey: "SavedTrips")
        }
    }
    
    private func loadTrips() {
        if let data = UserDefaults.standard.data(forKey: "SavedTrips"),
           let decoded = try? JSONDecoder().decode([Trip].self, from: data) {
            trips = decoded
        } else {
            // Add sample data for first launch
            addSampleTrips()
        }
    }
    
    private func addSampleTrips() {
        let sampleTrip = Trip(
            name: "Weekend in San Francisco",
            startDate: Date(),
            endDate: Calendar.current.date(byAdding: .day, value: 3, to: Date()) ?? Date(),
            description: "A fun weekend exploring the city by the bay!"
        )
        
        trips.append(sampleTrip)
        saveTrips()
    }
}
