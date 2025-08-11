import SwiftUI

struct AddPhotoView: View {
    @Environment(\.dismiss) private var dismiss
    let trip: Trip
    @ObservedObject var tripStore: TripStore
    let preSelectedDate: Date?
    
    @State private var selectedDate: Date
    @State private var showingPhotoLibraryPicker = false
    
    init(trip: Trip, tripStore: TripStore, preSelectedDate: Date? = nil) {
        self.trip = trip
        self.tripStore = tripStore
        self.preSelectedDate = preSelectedDate
        self._selectedDate = State(initialValue: preSelectedDate ?? Date())
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Spacer()
                
                Image(systemName: "photo.badge.plus")
                    .font(.system(size: 80))
                    .foregroundColor(.blue)
                
                Text("Add Photos to Your Trip")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Select photos from your library taken between \(trip.startDate.formatted(date: .abbreviated, time: .omitted)) and \(trip.endDate.formatted(date: .abbreviated, time: .omitted))")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                VStack(spacing: 16) {
                    Button(action: {
                        showingPhotoLibraryPicker = true
                    }) {
                        Label("Browse Photo Library", systemImage: "photo.on.rectangle")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    
                    Button("Cancel") {
                        dismiss()
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.horizontal)
                
                Spacer()
            }
            .navigationTitle("Add Photos")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingPhotoLibraryPicker) {
                PhotoLibraryPicker(trip: trip, tripStore: tripStore, preSelectedDate: selectedDate)
            }
        }
    }
    
    // Photo saving is now handled by PhotoLibraryPicker
}

#Preview {
    AddPhotoView(trip: Trip(name: "Sample Trip", startDate: Date(), endDate: Date().addingTimeInterval(7 * 24 * 60 * 60)), tripStore: TripStore())
}
