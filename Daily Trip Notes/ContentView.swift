//
//  ContentView.swift
//  Daily Trip Notes
//
//  Created by Dan Wassink on 8/10/25.
//

import SwiftUI

struct ContentView: View {
    @State private var showingAddTrip = false
    @StateObject private var tripStore = TripStore()
    
    var body: some View {
        NavigationView {
            TripListView()
                .navigationTitle("Daily Trip Journal")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: {
                            showingAddTrip = true
                        }) {
                            Image(systemName: "plus")
                        }
                    }
                }
                .sheet(isPresented: $showingAddTrip) {
                    AddTripView(tripStore: tripStore)
                }
        }
        .environmentObject(tripStore)
    }
}

#Preview {
    ContentView()
}
