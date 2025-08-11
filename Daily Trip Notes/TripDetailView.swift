//
//  TripDetailView.swift
//  Daily Trip Notes
//
//  Created by Dan Wassink on 8/10/25.
//

import SwiftUI
import MapKit

struct TripDetailView: View {
    @State var trip: Trip
    @ObservedObject var tripStore: TripStore
    @State private var showingAddEntry = false
    @State private var showingAddPhoto = false
    @State private var showingEditTrip = false
    @State private var selectedTab = 0
    @State private var selectedDateForEntry = Date()
    
    var body: some View {
        VStack(spacing: 0) {
            // Trip Header
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(trip.name)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text(trip.formattedDateRange)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        if !trip.description.isEmpty {
                            Text(trip.description)
                                .font(.body)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                    
                    VStack {
                        Button(action: {
                            showingEditTrip = true
                        }) {
                            Image(systemName: "pencil")
                                .font(.title2)
                        }
                        .buttonStyle(.bordered)
                        
                        Menu {
                            Button(action: {
                                showingAddPhoto = true
                            }) {
                                Label("Add Photo", systemImage: "photo.badge.plus")
                            }
                            
                            Button(action: {
                                showingAddEntry = true
                            }) {
                                Label("Add Journal Entry", systemImage: "book.closed")
                            }
                        } label: {
                            Image(systemName: "plus")
                                .font(.title2)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                
                HStack {
                    Label("\(trip.journalEntries.count) entries", systemImage: "book")
                    Spacer()
                    Label("\(trip.photos.count) photos", systemImage: "photo")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemBackground))
            
            // Tab View
            Picker("View", selection: $selectedTab) {
                Text("Timeline").tag(0)
                Text("Map").tag(1)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            
            if selectedTab == 0 {
                TimelineView(trip: trip, tripStore: tripStore, onAddEntry: { date in
                    selectedDateForEntry = date
                    showingAddEntry = true
                }, onAddPhoto: { date in
                    selectedDateForEntry = date
                    showingAddPhoto = true
                })
                    .overlay(
                        // Floating action button for adding entries when timeline is empty
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                                        if trip.journalEntries.isEmpty && trip.photos.isEmpty {
                            VStack(spacing: 12) {
                                Button(action: {
                                    showingAddPhoto = true
                                }) {
                                    Image(systemName: "photo.badge.plus")
                                        .font(.title2)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)
                                        .frame(width: 56, height: 56)
                                        .background(Color.green)
                                        .clipShape(Circle())
                                        .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                                }
                                
                                Button(action: {
                                    showingAddEntry = true
                                }) {
                                    Image(systemName: "book.closed")
                                        .font(.title2)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)
                                        .frame(width: 56, height: 56)
                                        .background(Color.blue)
                                        .clipShape(Circle())
                                        .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                                }
                            }
                            .padding(.trailing, 20)
                            .padding(.bottom, 20)
                        }
                            }
                        }
                    )
            } else {
                MapView(trip: trip)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingAddEntry) {
            AddJournalEntryView(trip: trip, tripStore: tripStore, preSelectedDate: selectedDateForEntry)
        }
        .sheet(isPresented: $showingAddPhoto) {
            AddPhotoView(trip: trip, tripStore: tripStore, preSelectedDate: selectedDateForEntry)
        }
        .sheet(isPresented: $showingEditTrip) {
            EditTripView(trip: trip, tripStore: tripStore)
        }
        .onChange(of: tripStore.trips) { _ in
            if let updatedTrip = tripStore.getTrip(by: trip.id) {
                trip = updatedTrip
            }
        }
    }
}

struct TimelineView: View {
    let trip: Trip
    @ObservedObject var tripStore: TripStore
    let onAddEntry: (Date) -> Void
    let onAddPhoto: (Date) -> Void
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                let daysWithContent = generateDateRange(from: trip.startDate, to: trip.endDate).filter { date in
                    let hasJournalEntry = trip.journalEntries.contains { Calendar.current.isDate($0.date, inSameDayAs: date) }
                    let hasPhotos = trip.photos.contains { Calendar.current.isDate($0.date, inSameDayAs: date) }
                    return hasJournalEntry || hasPhotos
                }
                
                if daysWithContent.isEmpty {
                    // Show message and add button if no content exists
                    VStack(spacing: 16) {
                        Text("No entries yet")
                            .font(.title2)
                            .foregroundColor(.secondary)
                        
                        Text("Start documenting your trip by adding photos and journal entries!")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        HStack(spacing: 16) {
                            Button(action: {
                                onAddPhoto(Date())
                            }) {
                                Label("Add Photo", systemImage: "photo.badge.plus")
                                    .font(.headline)
                            }
                            .buttonStyle(.borderedProminent)
                            
                            Button(action: {
                                onAddEntry(Date())
                            }) {
                                Label("Add Journal", systemImage: "book.closed")
                                    .font(.headline)
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                } else {
                    // Show only days with content
                    ForEach(daysWithContent, id: \.self) { date in
                        DayView(
                            date: date,
                            trip: trip,
                            tripStore: tripStore,
                            onAddEntry: { selectedDate in
                                // This will be handled by the parent view
                            },
                            onAddPhoto: { selectedDate in
                                // This will be handled by the parent view
                            }
                        )
                    }
                }
            }
            .padding()
        }
    }
}

struct DayView: View {
    let date: Date
    let trip: Trip
    @ObservedObject var tripStore: TripStore
    let onAddEntry: (Date) -> Void
    let onAddPhoto: (Date) -> Void
    
    var journalEntry: JournalEntry? {
        trip.journalEntries.first { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }
    
    var photos: [TripPhoto] {
        trip.photos.filter { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(date, style: .date)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                if journalEntry != nil || !photos.isEmpty {
                    Text("Day \(Calendar.current.dateComponents([.day], from: trip.startDate, to: date).day ?? 0 + 1)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(.systemGray6))
                        .clipShape(Capsule())
                }
            }
            
            if let journalEntry = journalEntry {
                VStack(alignment: .leading, spacing: 8) {
                    Text(journalEntry.text)
                        .font(.body)
                        .lineLimit(nil)
                    
                    HStack {
                        Button("Add Photo") {
                            onAddPhoto(date)
                        }
                        .font(.caption)
                        .foregroundColor(.green)
                        
                        Spacer()
                        
                        NavigationLink("Edit") {
                            EditJournalEntryView(
                                trip: trip,
                                journalEntry: journalEntry,
                                tripStore: tripStore
                            )
                        }
                        .font(.caption)
                        .foregroundColor(.blue)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            
            if !photos.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(photos) { photo in
                                VStack(alignment: .leading, spacing: 4) {
                                    if let uiImage = UIImage(data: photo.imageData) {
                                        Image(uiImage: uiImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 120, height: 120)
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
                                    }
                                    
                                    if !photo.caption.isEmpty {
                                        Text(photo.caption)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                            .lineLimit(2)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 4)
                    }
                    
                    HStack {
                        Button("Add Journal Entry") {
                            onAddEntry(date)
                        }
                        .font(.caption)
                        .foregroundColor(.orange)
                        
                        Spacer()
                        
                        Button("Add Photo") {
                            onAddPhoto(date)
                        }
                        .font(.caption)
                        .foregroundColor(.green)
                    }
                }
            }
            
            // No need to show "no entries" message since we only display days with content
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}

struct MapView: View {
    let trip: Trip
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194),
        span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
    )
    
    var body: some View {
        Map(coordinateRegion: $region, annotationItems: trip.photos.filter { $0.latitude != nil && $0.longitude != nil }) { photo in
            MapAnnotation(coordinate: CLLocationCoordinate2D(latitude: photo.latitude!, longitude: photo.longitude!)) {
                VStack {
                    Image(systemName: "photo.circle.fill")
                        .font(.title)
                        .foregroundColor(.blue)
                    
                    if let uiImage = UIImage(data: photo.imageData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 40, height: 40)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.white, lineWidth: 2))
                    }
                }
            }
        }
        .onAppear {
            updateMapRegion()
        }
    }
    
    private func updateMapRegion() {
        let photosWithLocation = trip.photos.filter { $0.latitude != nil && $0.longitude != nil }
        
        if !photosWithLocation.isEmpty {
            let latitudes = photosWithLocation.compactMap { $0.latitude }
            let longitudes = photosWithLocation.compactMap { $0.longitude }
            
            let minLat = latitudes.min()!
            let maxLat = latitudes.max()!
            let minLon = longitudes.min()!
            let maxLon = longitudes.max()!
            
            let centerLat = (minLat + maxLat) / 2
            let centerLon = (minLon + maxLon) / 2
            let spanLat = (maxLat - minLat) * 1.5
            let spanLon = (maxLon - minLon) * 1.5
            
            region = MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: centerLat, longitude: centerLon),
                span: MKCoordinateSpan(latitudeDelta: max(spanLat, 0.01), longitudeDelta: max(spanLon, 0.01))
            )
        }
    }
}

// Helper function to generate date range
func generateDateRange(from startDate: Date, to endDate: Date) -> [Date] {
    var dates: [Date] = []
    var currentDate = startDate
    
    while currentDate <= endDate {
        dates.append(currentDate)
        currentDate = Calendar.current.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
    }
    
    return dates
}

#Preview {
    NavigationView {
        TripDetailView(
            trip: Trip(name: "Sample Trip", startDate: Date(), endDate: Date().addingTimeInterval(7 * 24 * 60 * 60)),
            tripStore: TripStore()
        )
    }
}
