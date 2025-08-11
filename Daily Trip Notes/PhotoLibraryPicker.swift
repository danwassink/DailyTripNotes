import SwiftUI
import Photos
import PhotosUI

struct PhotoLibraryPicker: View {
    @Environment(\.dismiss) private var dismiss
    let trip: Trip
    @ObservedObject var tripStore: TripStore
    let preSelectedDate: Date?
    
    @State private var selectedDate: Date
    @State private var selectedPhotos: [PHAsset] = []
    @State private var photoAssets: [PHAsset] = []
    @State private var isLoading = true
    @State private var showingDatePicker = false
    @State private var showingImagePicker = false
    @State private var showingPermissionAlert = false
    @State private var permissionStatus: PHAuthorizationStatus = .notDetermined
    
    init(trip: Trip, tripStore: TripStore, preSelectedDate: Date? = nil) {
        self.trip = trip
        self.tripStore = tripStore
        self.preSelectedDate = preSelectedDate
        self._selectedDate = State(initialValue: preSelectedDate ?? Date())
    }
    
    var body: some View {
        NavigationView {
            VStack {
                if isLoading {
                    ProgressView("Loading photos...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if permissionStatus == .denied || permissionStatus == .restricted {
                    VStack(spacing: 16) {
                        Image(systemName: "photo.slash")
                            .font(.system(size: 60))
                            .foregroundColor(.red)
                        
                        Text("Photo Access Denied")
                            .font(.title2)
                            .foregroundColor(.red)
                        
                        Text("This app needs access to your photo library to select photos for your trip journal.")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        Button("Open Settings") {
                            if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(settingsUrl)
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .padding(.top)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if photoAssets.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 60))
                            .foregroundColor(.secondary)
                        
                        Text("No photos found")
                            .font(.title2)
                            .foregroundColor(.secondary)
                        
                        Text("No photos were taken between \(trip.startDate.formatted(date: .abbreviated, time: .omitted)) and \(trip.endDate.formatted(date: .abbreviated, time: .omitted))")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        Button("Show All Photos") {
                            loadAllPhotos()
                        }
                        .buttonStyle(.bordered)
                        .padding(.top)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    VStack {
                        // Date selector
                        HStack {
                            Text("Date: \(selectedDate.formatted(date: .abbreviated, time: .omitted))")
                                .font(.headline)
                            
                            Spacer()
                            
                            Button("Change Date") {
                                showingDatePicker = true
                            }
                            .buttonStyle(.bordered)
                        }
                        .padding(.horizontal)
                        
                        // Photo grid
                        ScrollView {
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                                ForEach(photoAssets, id: \.localIdentifier) { asset in
                                    PhotoThumbnailView(
                                        asset: asset,
                                        isSelected: selectedPhotos.contains(asset),
                                        onTap: {
                                            togglePhotoSelection(asset)
                                        }
                                    )
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
            }
            .navigationTitle("Select Photos")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add \(selectedPhotos.count) Photo\(selectedPhotos.count == 1 ? "" : "s")") {
                        addSelectedPhotos()
                    }
                    .disabled(selectedPhotos.isEmpty)
                }
            }
            .sheet(isPresented: $showingDatePicker) {
                DatePickerSheet(
                    selectedDate: $selectedDate,
                    trip: trip,
                    onDateChanged: { newDate in
                        selectedDate = newDate
                        loadPhotosForDate(newDate)
                    }
                )
            }
            .onAppear {
                print("🔍 PhotoLibraryPicker appeared")
                print("🔍 Current authorization status: \(PHPhotoLibrary.authorizationStatus().rawValue)")
                loadPhotosForDate(selectedDate)
            }
            .alert("Photo Access Required", isPresented: $showingPermissionAlert) {
                Button("Open Settings") {
                    if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(settingsUrl)
                    }
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("This app needs access to your photo library to select photos for your trip journal. Please enable photo access in Settings.")
            }
        }
    }
    
    private func loadPhotosForDate(_ date: Date) {
        isLoading = true
        photoAssets.removeAll()
        selectedPhotos.removeAll()
        
        print("🔍 Starting photo loading process...")
        
        // Always request permission first to ensure we get it
        PHPhotoLibrary.requestAuthorization { status in
            DispatchQueue.main.async {
                print("🔍 Permission request completed with status: \(status.rawValue)")
                self.permissionStatus = status
                
                switch status {
                case .authorized, .limited:
                    print("🔍 Permission granted, fetching photos...")
                    self.fetchPhotosForDate(date)
                case .denied, .restricted:
                    print("🔍 Permission denied or restricted")
                    self.isLoading = false
                case .notDetermined:
                    print("🔍 Permission not determined (this shouldn't happen after request)")
                    self.isLoading = false
                @unknown default:
                    print("🔍 Unknown permission status")
                    self.isLoading = false
                }
            }
        }
    }
    
    private func loadAllPhotos() {
        isLoading = true
        photoAssets.removeAll()
        selectedPhotos.removeAll()
        
        let fetchOptions = PHFetchOptions()
        fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        
        let fetchResult = PHAsset.fetchAssets(with: .image, options: fetchOptions)
        print("🔍 Loading all photos: found \(fetchResult.count)")
        
        var assets: [PHAsset] = []
        fetchResult.enumerateObjects { asset, _, _ in
            assets.append(asset)
        }
        
        DispatchQueue.main.async {
            self.photoAssets = assets
            self.isLoading = false
        }
    }
    
    private func fetchPhotosForDate(_ date: Date) {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        print("🔍 Fetching photos for date: \(date)")
        print("🔍 Date range: \(startOfDay) to \(endOfDay)")
        
        let fetchOptions = PHFetchOptions()
        fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        
        // First try with date filtering
        fetchOptions.predicate = NSPredicate(format: "creationDate >= %@ AND creationDate < %@", startOfDay as NSDate, endOfDay as NSDate)
        
        let fetchResult = PHAsset.fetchAssets(with: .image, options: fetchOptions)
        print("🔍 Found \(fetchResult.count) photos with date filtering")
        
        var assets: [PHAsset] = []
        fetchResult.enumerateObjects { asset, _, _ in
            if let creationDate = asset.creationDate {
                print("🔍 Photo creation date: \(creationDate)")
            }
            assets.append(asset)
        }
        
        // If no photos found with strict date filtering, try a broader range
        if assets.isEmpty {
            print("🔍 No photos found with strict filtering, trying broader range...")
            
            // Try a 3-day window around the selected date
            let broaderStart = calendar.date(byAdding: .day, value: -1, to: startOfDay)!
            let broaderEnd = calendar.date(byAdding: .day, value: 2, to: startOfDay)!
            
            fetchOptions.predicate = NSPredicate(format: "creationDate >= %@ AND creationDate < %@", broaderStart as NSDate, broaderEnd as NSDate)
            
            let broaderFetchResult = PHAsset.fetchAssets(with: .image, options: fetchOptions)
            print("🔍 Found \(broaderFetchResult.count) photos with broader filtering")
            
            broaderFetchResult.enumerateObjects { asset, _, _ in
                if let creationDate = asset.creationDate {
                    print("🔍 Broader photo creation date: \(creationDate)")
                }
                assets.append(asset)
            }
        }
        
        DispatchQueue.main.async {
            self.photoAssets = assets
            self.isLoading = false
            print("🔍 Final photo count: \(assets.count)")
        }
    }
    
    private func showPermissionAlert() {
        showingPermissionAlert = true
    }
    
    private func togglePhotoSelection(_ asset: PHAsset) {
        if let index = selectedPhotos.firstIndex(of: asset) {
            selectedPhotos.remove(at: index)
        } else {
            selectedPhotos.append(asset)
        }
    }
    
    private func addSelectedPhotos() {
        let group = DispatchGroup()
        var newPhotos: [TripPhoto] = []
        
        for asset in selectedPhotos {
            group.enter()
            
            let options = PHImageRequestOptions()
            options.isSynchronous = false
            options.deliveryMode = .highQualityFormat
            
            PHImageManager.default().requestImage(
                for: asset,
                targetSize: PHImageManagerMaximumSize,
                contentMode: .aspectFit,
                options: options
            ) { image, _ in
                defer { group.leave() }
                
                if let image = image,
                   let imageData = image.jpegData(compressionQuality: 0.8) {
                    let newPhoto = TripPhoto(
                        date: selectedDate,
                        imageData: imageData,
                        caption: "",
                        tripId: trip.id
                    )
                    newPhotos.append(newPhoto)
                }
            }
        }
        
        group.notify(queue: .main) {
            var updatedTrip = self.trip
            updatedTrip.photos.append(contentsOf: newPhotos)
            self.tripStore.updateTrip(updatedTrip)
            self.dismiss()
        }
    }
}

struct PhotoThumbnailView: View {
    let asset: PHAsset
    let isSelected: Bool
    let onTap: () -> Void
    
    @State private var thumbnail: UIImage?
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                if let thumbnail = thumbnail {
                    Image(uiImage: thumbnail)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 100, height: 100)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                } else {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(.systemGray5))
                        .frame(width: 100, height: 100)
                        .overlay(
                            ProgressView()
                                .scaleEffect(0.8)
                        )
                }
                
                // Selection indicator
                if isSelected {
                    VStack {
                        HStack {
                            Spacer()
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.blue)
                                .background(Color.white)
                                .clipShape(Circle())
                        }
                        Spacer()
                    }
                    .padding(4)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
        .onAppear {
            loadThumbnail()
        }
    }
    
    private func loadThumbnail() {
        let options = PHImageRequestOptions()
        options.deliveryMode = .fastFormat
        
        PHImageManager.default().requestImage(
            for: asset,
            targetSize: CGSize(width: 200, height: 200),
            contentMode: .aspectFill,
            options: options
        ) { image, _ in
            DispatchQueue.main.async {
                self.thumbnail = image
            }
        }
    }
}

struct DatePickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedDate: Date
    let trip: Trip
    let onDateChanged: (Date) -> Void
    
    var body: some View {
        NavigationView {
            VStack {
                DatePicker(
                    "Select Date",
                    selection: $selectedDate,
                    in: trip.startDate...trip.endDate,
                    displayedComponents: .date
                )
                .datePickerStyle(.wheel)
                .padding()
                
                Spacer()
            }
            .navigationTitle("Select Date")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        onDateChanged(selectedDate)
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    PhotoLibraryPicker(trip: Trip(name: "Sample Trip", startDate: Date(), endDate: Date().addingTimeInterval(7 * 24 * 60 * 60)), tripStore: TripStore())
}
