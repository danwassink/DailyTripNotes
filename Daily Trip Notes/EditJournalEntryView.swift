//
//  EditJournalEntryView.swift
//  Daily Trip Notes
//
//  Created by Dan Wassink on 8/10/25.
//

import SwiftUI

struct EditJournalEntryView: View {
    @Environment(\.dismiss) private var dismiss
    let trip: Trip
    let journalEntry: JournalEntry
    @ObservedObject var tripStore: TripStore
    
    @State private var selectedDate: Date
    @State private var journalText: String
    @State private var showingImagePicker = false
    @State private var selectedImage: UIImage?
    @State private var imageCaption: String
    @State private var hasExistingPhoto: Bool
    
    init(trip: Trip, journalEntry: JournalEntry, tripStore: TripStore) {
        self.trip = trip
        self.journalEntry = journalEntry
        self.tripStore = tripStore
        
        // Find existing photo for this entry
        let existingPhoto = trip.photos.first { $0.date == journalEntry.date }
        self._hasExistingPhoto = State(initialValue: existingPhoto != nil)
        self._imageCaption = State(initialValue: existingPhoto?.caption ?? "")
        
        self._selectedDate = State(initialValue: journalEntry.date)
        self._journalText = State(initialValue: journalEntry.text)
        
        if let existingPhoto = existingPhoto,
           let uiImage = UIImage(data: existingPhoto.imageData) {
            self._selectedImage = State(initialValue: uiImage)
        }
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Date") {
                    DatePicker("Date", selection: $selectedDate, in: trip.startDate...trip.endDate, displayedComponents: .date)
                }
                
                Section("Journal Entry") {
                    TextField("Write about your day...", text: $journalText, axis: .vertical)
                        .lineLimit(5...10)
                }
                
                Section("Photo") {
                    if let selectedImage = selectedImage {
                        Image(uiImage: selectedImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 200)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        
                        TextField("Photo Caption", text: $imageCaption)
                        
                        Button("Remove Photo") {
                            self.selectedImage = nil
                            self.imageCaption = ""
                            self.hasExistingPhoto = false
                        }
                        .foregroundColor(.red)
                    } else {
                        Button(action: {
                            showingImagePicker = true
                        }) {
                            HStack {
                                Image(systemName: "photo")
                                Text("Add Photo")
                            }
                        }
                    }
                }
            }
            .navigationTitle("Edit Entry")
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
                    .disabled(journalText.isEmpty)
                }
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(selectedImage: $selectedImage)
            }
        }
    }
    
    private func saveChanges() {
        // Update journal entry
        var updatedTrip = trip
        
        // Find and update the journal entry
        if let entryIndex = updatedTrip.journalEntries.firstIndex(where: { $0.id == journalEntry.id }) {
            updatedTrip.journalEntries[entryIndex].date = selectedDate
            updatedTrip.journalEntries[entryIndex].text = journalText
        }
        
        // Handle photo updates
        if let selectedImage = selectedImage,
           let imageData = selectedImage.jpegData(compressionQuality: 0.8) {
            // Check if there's an existing photo for this date
            if let photoIndex = updatedTrip.photos.firstIndex(where: { $0.date == journalEntry.date }) {
                // Update existing photo
                updatedTrip.photos[photoIndex].imageData = imageData
                updatedTrip.photos[photoIndex].caption = imageCaption
                updatedTrip.photos[photoIndex].date = selectedDate
            } else {
                // Add new photo
                let newPhoto = TripPhoto(
                    date: selectedDate,
                    imageData: imageData,
                    caption: imageCaption,
                    tripId: trip.id
                )
                updatedTrip.photos.append(newPhoto)
            }
        } else if hasExistingPhoto {
            // Remove existing photo
            updatedTrip.photos.removeAll { $0.date == journalEntry.date }
        }
        
        tripStore.updateTrip(updatedTrip)
        dismiss()
    }
}

#Preview {
    EditJournalEntryView(
        trip: Trip(name: "Sample Trip", startDate: Date(), endDate: Date().addingTimeInterval(7 * 24 * 60 * 60)),
        journalEntry: JournalEntry(date: Date(), text: "Sample entry", tripId: UUID()),
        tripStore: TripStore()
    )
}
