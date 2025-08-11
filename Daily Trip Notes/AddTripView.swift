//
//  AddTripView.swift
//  Daily Trip Notes
//
//  Created by Dan Wassink on 8/10/25.
//

import SwiftUI

struct AddTripView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var tripStore: TripStore
    
    @State private var tripName = ""
    @State private var startDate = Date()
    @State private var endDate = Date().addingTimeInterval(7 * 24 * 60 * 60) // 7 days from now
    @State private var description = ""
    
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
            }
            .navigationTitle("New Trip")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveTrip()
                    }
                    .disabled(tripName.isEmpty || startDate >= endDate)
                }
            }
        }
    }
    
    private func saveTrip() {
        let newTrip = Trip(
            name: tripName,
            startDate: startDate,
            endDate: endDate,
            description: description
        )
        
        tripStore.addTrip(newTrip)
        dismiss()
    }
}

#Preview {
    AddTripView(tripStore: TripStore())
}
