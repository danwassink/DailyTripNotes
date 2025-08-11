//
//  AddJournalEntryView.swift
//  Daily Trip Notes
//
//  Created by Dan Wassink on 8/10/25.
//

import SwiftUI

struct AddJournalEntryView: View {
    @Environment(\.dismiss) private var dismiss
    let trip: Trip
    @ObservedObject var tripStore: TripStore
    let preSelectedDate: Date?
    
    @State private var selectedDate: Date
    @State private var journalText = ""
    @State private var showingImagePicker = false
    @State private var selectedImage: UIImage?
    @State private var imageCaption = ""
    
    init(trip: Trip, tripStore: TripStore, preSelectedDate: Date? = nil) {
        self.trip = trip
        self.tripStore = tripStore
        self.preSelectedDate = preSelectedDate
        self._selectedDate = State(initialValue: preSelectedDate ?? Date())
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Date") {
                    DatePicker("Date", selection: $selectedDate, in: trip.startDate...trip.endDate, displayedComponents: .date)
                }
                
                Section("Journal Entry (Optional)") {
                    TextField("Write about your day...", text: $journalText, axis: .vertical)
                        .lineLimit(5...10)
                }
                
                Section("Add Photo (Optional)") {
                    Button(action: {
                        showingImagePicker = true
                    }) {
                        HStack {
                            Image(systemName: "photo")
                            Text(selectedImage == nil ? "Select Photo" : "Change Photo")
                        }
                    }
                    
                    if let selectedImage = selectedImage {
                        Image(uiImage: selectedImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 200)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        
                        TextField("Photo Caption", text: $imageCaption)
                    }
                }
            }
            .navigationTitle("Add Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveEntry()
                    }
                    .disabled(selectedImage == nil && journalText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(selectedImage: $selectedImage)
            }
        }
    }
    
    private func saveEntry() {
        // Create journal entry if text is provided
        var journalEntry: JournalEntry?
        if !journalText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            journalEntry = JournalEntry(
                date: selectedDate,
                text: journalText,
                tripId: trip.id
            )
        }
        
        // Create photo if image was selected
        var photo: TripPhoto?
        if let selectedImage = selectedImage,
           let imageData = selectedImage.jpegData(compressionQuality: 0.8) {
            photo = TripPhoto(
                date: selectedDate,
                imageData: imageData,
                caption: imageCaption,
                tripId: trip.id
            )
        }
        
        // Update trip with new entry and photo
        var updatedTrip = trip
        if let journalEntry = journalEntry {
            updatedTrip.journalEntries.append(journalEntry)
        }
        if let photo = photo {
            updatedTrip.photos.append(photo)
        }
        
        tripStore.updateTrip(updatedTrip)
        dismiss()
    }
}

#Preview {
    AddJournalEntryView(trip: Trip(name: "Sample Trip", startDate: Date(), endDate: Date().addingTimeInterval(7 * 24 * 60 * 60)), tripStore: TripStore())
}
