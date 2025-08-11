//
//  TripListView.swift
//  Daily Trip Notes
//
//  Created by Dan Wassink on 8/10/25.
//

import SwiftUI

struct TripListView: View {
    @EnvironmentObject var tripStore: TripStore
    @State private var showingAddTrip = false
    
    var body: some View {
        List {
            ForEach(tripStore.trips) { trip in
                NavigationLink(destination: TripDetailView(trip: trip, tripStore: tripStore)) {
                    TripRowView(trip: trip)
                }
            }
            .onDelete(perform: deleteTrips)
        }
        .sheet(isPresented: $showingAddTrip) {
            AddTripView(tripStore: tripStore)
        }
    }
    
    private func deleteTrips(offsets: IndexSet) {
        tripStore.deleteTrips(at: offsets)
    }
}

struct TripRowView: View {
    let trip: Trip
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(trip.name)
                .font(.headline)
            
            Text(trip.formattedDateRange)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            if !trip.description.isEmpty {
                Text(trip.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            HStack {
                Label("\(trip.journalEntries.count)", systemImage: "book")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Label("\(trip.photos.count)", systemImage: "photo")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    TripListView()
}
