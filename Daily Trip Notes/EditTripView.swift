//
//  EditTripView.swift
//  Daily Trip Notes
//
//  Created by Dan Wassink on 8/10/25.
//

import SwiftUI

struct EditTripView: View {
    @Environment(\.dismiss) private var dismiss
    @State var trip: Trip
    @ObservedObject var tripStore: TripStore
    
    @State private var tripName: String
    @State private var startDate: Date
    @State private var endDate: Date
    @State private var description: String
    
    init(trip: Trip, tripStore: TripStore) {
        self.trip = trip
        self.tripStore = tripStore
        self._tripName = State(initialValue: trip.name)
        self._startDate = State(initialValue: trip.startDate)
        self._endDate = State(initialValue: trip.endDate)
        self._description = State(initialValue: trip.description)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Trip Details") {
                    TextField("Trip Name", text: $tripName)
                    
                    DatePicker("Start Date", selection: $startDate, displayedComponents: .date)
                    DatePicker("End Date", selection: $endDate, displayedComponents: .date)
                    
                    TextField("Description (Optional)", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section {
                    HStack {
                        Text("Duration")
                        Spacer()
                        Text("\(Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 0) days")
                            .foregroundColor(.secondary)
                    }
                }
                
                Section {
                    HStack {
                        Text("Journal Entries")
                        Spacer()
                        Text("\(trip.journalEntries.count)")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Photos")
                        Spacer()
                        Text("\(trip.photos.count)")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Edit Trip")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveChanges()
                    }
                    .disabled(tripName.isEmpty || startDate >= endDate)
                }
            }
        }
    }
    
    private func saveChanges() {
        var updatedTrip = trip
        updatedTrip.name = tripName
        updatedTrip.startDate = startDate
        updatedTrip.endDate = endDate
        updatedTrip.description = description
        
        tripStore.updateTrip(updatedTrip)
        dismiss()
    }
}

#Preview {
    EditTripView(trip: Trip(name: "Sample Trip", startDate: Date(), endDate: Date().addingTimeInterval(7 * 24 * 60 * 60)), tripStore: TripStore())
}
