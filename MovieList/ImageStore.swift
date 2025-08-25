//
//  ImageStore.swift
//  LootLogger
//

import UIKit

class ImageStore {
    /// The cache
    let cache = NSCache<NSString,UIImage>()
    
    
    /// Setting the image of the movie in this case
    /// - Parameters:
    ///   - image: the image that will be used
    ///   - key: the key of that movie something unique in this case it would be the imdbID
    func setImage(_ image: UIImage, forKey key: String) {
        cache.setObject(image, forKey: key as NSString)
        
        // Create full URL for image
        let url = imageURL(forKey: key)
        
        // Turn image into JPEG data
        if let data = image.jpegData(compressionQuality: 0.5) {
            // Write it to full URL
            try? data.write(to: url)
        }
    }
    
    
    /// The image that is loaded from the disk
    /// - Parameter key: the key of that movie something unique in this case it would be the imdbID
    /// - Returns: If the image has been saved it can be used from the cache rather than re-downloaded
    func image(forKey key: String) -> UIImage? {
        if let existingImage = cache.object(forKey: key as NSString) {
            return existingImage
        }
        
        let url = imageURL(forKey: key)
        guard let imageFromDisk = UIImage(contentsOfFile: url.path) else {
            return nil
        }
        
        cache.setObject(imageFromDisk, forKey: key as NSString)
        return imageFromDisk
    }
    
    
    /// If the image needed to be deleted from the disk
    /// - Parameter key: the key of that movie something unique in this case it would be the imdbID
    func deleteImage(forKey key: String) {
        cache.removeObject(forKey: key as NSString)
        
        do {
            try FileManager.default.removeItem(at: imageURL(forKey: key))
        } catch {
            print("Error removing the image from disk: \(error)")
        }
    }
    
    
    /// Getting the information from the stored file directories 
    /// - Parameter key: the key of that movie something unique in this case it would be the imdbID
    /// - Returns: the key for the imdbID in this case that would have been used
    func imageURL(forKey key: String) -> URL {
        let documentDirectories = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        let documentDirectory = documentDirectories.first!
        return documentDirectory.appending(component: key)
    }
}
