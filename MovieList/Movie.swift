//
//  Movie.swift
//  IMDb
//
//  Created by Joel McGillivray on 2023-12-05.
//

import UIKit

class Movie: Codable {
    /// The title
    var Title: String
    /// The year
    var Year: String
    /// The plot
    var Plot: String
    /// The poster url
    var Poster: String
    /// The id of the movie
    var imdbID: String
    
    
    /// The initializer of the movie all blank minus the title which is placeholder
    init() {
        self.Title = "<Placeholder>"
        self.Year = ""
        self.Plot = ""
        self.Poster = ""
        self.imdbID = ""
    }
}
