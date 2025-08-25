//
//  DetailViewController.swift
//  IMDb
//
//  Created by Joel McGillivray on 2023-12-06.
//

import UIKit

class DetailViewController: UIViewController {
    
    /// Title search field
    @IBOutlet var titleField: UITextField!
    /// Year label
    @IBOutlet var yearLabel: UILabel!
    /// IMDBid label
    @IBOutlet var idLabel: UILabel!
    /// Plot label
    @IBOutlet var plotTextField: UITextView!
    
    /// Movie that was selected
    var movie: Movie!
    /// The movie URL that will be passed to the movies view controller if there is information present
    var posterURL = ""
    
    
    /// If there is a movie that has been selected the information for that movie will be here
    /// - Parameter animated: On the load of the selection of movie
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if movie.Title == "<Placeholder>" {
            navigationItem.title = "New Movie"
        } else {
            navigationItem.title = movie.Title
            titleField.text = movie.Title
            yearLabel.text = movie.Year
            idLabel.text = movie.imdbID
            plotTextField.text = movie.Plot
        }
    }
    
    
    /// When a user is searching for a title the information is sent to the web api call and returned as either the movie, or not found
    /// - Parameter sender: The button responsible for the action
    @IBAction func searchButton(_ sender: UIButton) {
        if let input = titleField.text {
            let fixedInput = input.replacingOccurrences(of: " ", with: "+")
                let url = URL(string: "cannotsharethisAPI")
                let task = URLSession.shared.dataTask(with: url!) {
                    (data, response, error) in
                    if let jsonData = data {
                        OperationQueue.main.addOperation {
                            if let jsonString = String(data: jsonData, encoding: .utf8) {
                                print(jsonString)
                            }
                            do {
                                let decoder = JSONDecoder()
                                let movie = try decoder.decode(Movie.self, from: jsonData)
                                self.titleField.text = movie.Title
                                self.yearLabel.text = movie.Year
                                self.idLabel.text = movie.imdbID
                                self.plotTextField.text = movie.Plot
                                self.posterURL = movie.Poster
                            } catch {
                                self.titleField.text = ""
                                self.yearLabel.text = "Not Found"
                                self.idLabel.text = ""
                                self.plotTextField.text = ""
                            }
                        }
                    } else if let requestError = error {
                        print("Error fetching rep: \(requestError)")
                    } else {
                        print("Unexpected error with the request")
                    }
                }
                task.resume()
            }
    }
    
    
    /// The informaiton that is passed back to the Movies view controller if the movie has been found and there is information to be passed.
    /// - Parameter animated: The animated information when a user leaves this screen
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if yearLabel.text != "" && yearLabel.text != "Not Found" {
            movie.Title = titleField.text!
            movie.Year = yearLabel.text!
            movie.imdbID = idLabel.text!
            movie.Plot = plotTextField.text!
            movie.Poster = posterURL
        }
    }
}
