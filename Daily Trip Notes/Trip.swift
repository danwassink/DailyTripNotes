//
//  Trip.swift
//  Daily Trip Notes
//
//  Created by Dan Wassink on 8/10/25.
//

import Foundation
import SwiftUI

struct Trip: Identifiable, Codable, Equatable {
    let id = UUID()
    var name: String
    var startDate: Date
    var endDate: Date
    var description: String
    var journalEntries: [JournalEntry]
    var photos: [TripPhoto]
    
    init(name: String, startDate: Date, endDate: Date, description: String = "") {
        self.name = name
        self.startDate = startDate
        self.endDate = endDate
        self.description = description
        self.journalEntries = []
        self.photos = []
    }
    
    var numberOfDays: Int {
        Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 0
    }
    
    var formattedDateRange: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return "\(formatter.string(from: startDate)) - \(formatter.string(from: endDate))"
    }
}

struct JournalEntry: Identifiable, Codable, Equatable {
    let id = UUID()
    var date: Date
    var text: String
    var tripId: UUID
    
    init(date: Date, text: String, tripId: UUID) {
        self.date = date
        self.text = text
        self.tripId = tripId
    }
}

struct TripPhoto: Identifiable, Codable, Equatable {
    let id = UUID()
    var date: Date
    var imageData: Data
    var latitude: Double?
    var longitude: Double?
    var caption: String
    var tripId: UUID
    
    init(date: Date, imageData: Data, latitude: Double? = nil, longitude: Double? = nil, caption: String = "", tripId: UUID) {
        self.date = date
        self.imageData = imageData
        self.latitude = latitude
        self.longitude = longitude
        self.caption = caption
        self.tripId = tripId
    }
}
