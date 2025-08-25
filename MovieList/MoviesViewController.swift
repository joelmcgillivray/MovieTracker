//
//  MoviesViewController.swift
//  IMDb
//
//  Created by Joel McGillivray on 2023-12-05.

import UIKit

class MovieViewController: UICollectionViewController {
    /// Movies variable that gets the movie class and initializes it
    var movies = [Movie]()
    /// The image store class and initializes it
    let imageStore = ImageStore()
    
    
    /// The errors that will appear if there are any errors within the saving/loading of movie images (posters)
    enum ImageFetchError: Error {
        case missingImageURL
        case imageProcessingFailed
    }
    
    
    /// When a user comes to the screen the information will be reloaded if there is information to be loaded
    /// - Parameter animated: Upon the reload the information will have be reloaded to show the new information
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        collectionView.reloadData()
    }
    
    
    /// The collection view that has how many movies there are in the array
    /// - Parameters:
    ///   - collectionView: the collection view that is responsible for the movies
    ///   - section: the amount of movies within the section of the collection view
    /// - Returns: the total count of movies
    override func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return movies.count
    }
    
    
    /// The cell that is used for the movie and its information including the poster
    /// - Parameters:
    ///   - collectionView: the collection view that is responsible for the movies
    ///   - indexPath: the index that the movie belongs to
    /// - Returns: the cell with data or a brand bew movie
    override func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let identifier = "MovieCollectionViewCell"
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: identifier, for: indexPath) as! MovieCell
        let movie = movies[indexPath.row]
        
        fetchImage(for: movie) { (result) -> Void in
            switch result {
            case let .success(image):
                cell.imageView?.image = image
            case let .failure(error):
                if movie.Title == "<Placeholder>" || movie.Poster == "N/A" {
                    cell.imageView?.image = UIImage(named: "movie_reel")
                }
                print("Error fetching image for photo \(error)")
            }
        }
        return cell
    }
    
    
    /// The action event that is creating a new movie and adding it to the list of movies at the index path within the collection view
    /// - Parameter sender: the button that is responsible for the action event
    @IBAction func newMovie(_ sender: UIBarButtonItem) {
        let movie = Movie()
        
        movies.append(movie)
        
        let indexPath = IndexPath(item: movies.count - 1, section: 0)
        
        collectionView.insertItems(at: [indexPath])
    }
    
    
    
    /// The segue that goes from movie view controller to the detail view controller
    /// - Parameters:
    ///   - segue: the segue that is being used
    ///   - sender: the information that comes back when the movie is saved or not saved
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        
        if let selectedIndexPath = collectionView.indexPathsForSelectedItems?.first {
            let movie = movies[selectedIndexPath.row]
            let destination = segue.destination as! DetailViewController
            destination.movie = movie
        }
    }
    
    
    /// The class that fetches the image, gets the image and stores it in the image store, otherwise it shares an error
    /// - Parameters:
    ///   - movie: the class that is being passed in
    ///   - completion: Whether or not the method was able to actually fetch the image
    func fetchImage(for movie: Movie,
                    completion: @escaping (Result<UIImage, Error>) -> Void) {
        let movieKey = movie.imdbID
        print(movieKey)
        if let image = imageStore.image(forKey: movieKey) {
            print(image)
            OperationQueue.main.addOperation {
                completion(.success(image))
            }
            
            return
        }
        
        guard let posterURL = URL(string: movie.Poster) else {
            completion(.failure(ImageFetchError.missingImageURL))
            return
        }
        
        let request = URLRequest(url: posterURL)
        // may or may not need to be shared?
        let task = URLSession.shared.dataTask(with: request) {
            (data, response, error) in
            
            let result = self.processImageRequest(data: data,
                                                    error: error)
            if case let .success(image) = result {
                self.imageStore.setImage(image, forKey: movieKey)
            }
            
            OperationQueue.main.addOperation {
                completion(result)
            }
        }
        task.resume()
    }
    
    
    /// The method is processing the data to get an image with the provided data
    /// - Parameters:
    ///   - data: the data that is going into the method
    ///   - error: if there was an error this would be shared
    /// - Returns: Whether the image was successful or if there was an error
    private func processImageRequest(data: Data?,
                                     error: Error?) -> Result<UIImage, Error> {
        guard
            let imageData = data,
            let image = UIImage(data: imageData) else {
                // Couldn't create an image
                if data == nil {
                    return .failure(error!)
                } else {
                    return .failure(ImageFetchError.imageProcessingFailed)
                }
        }
        
        return .success(image)
    }
    
    
}
