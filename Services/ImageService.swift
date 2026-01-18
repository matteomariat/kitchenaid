import Foundation
import UIKit

class ImageService {
    static let shared = ImageService()
    
    private let cache = NSCache<NSString, UIImage>()
    
    private init() {
        cache.countLimit = 100
        cache.totalCostLimit = 50 * 1024 * 1024 // 50MB
    }
    
    // MARK: - Search Default Images
    
    func searchRecipeImage(query: String) async throws -> String? {
        guard !Constants.unsplashAccessKey.isEmpty else {
            return nil
        }
        
        guard var components = URLComponents(string: Constants.unsplashAPIEndpoint) else {
            throw ImageError.invalidURL
        }
        
        components.queryItems = [
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "per_page", value: "1"),
            URLQueryItem(name: "client_id", value: Constants.unsplashAccessKey)
        ]
        
        guard let url = components.url else {
            throw ImageError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.setValue("v1", forHTTPHeaderField: "Accept-Version")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw ImageError.requestFailed
        }
        
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let results = json["results"] as? [[String: Any]],
              let firstResult = results.first,
              let urls = firstResult["urls"] as? [String: Any],
              let regularURL = urls["regular"] as? String else {
            return nil
        }
        
        return regularURL
    }
    
    // MARK: - Load and Cache Images
    
    func loadImage(from urlString: String) async throws -> UIImage? {
        // Check cache first
        if let cachedImage = cache.object(forKey: urlString as NSString) {
            return cachedImage
        }
        
        guard let url = URL(string: urlString) else {
            throw ImageError.invalidURL
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        
        guard let image = UIImage(data: data) else {
            throw ImageError.invalidImageData
        }
        
        // Cache the image
        cache.setObject(image, forKey: urlString as NSString)
        
        return image
    }
    
    // MARK: - Upload User Images
    
    func uploadImage(_ image: UIImage, recipeId: UUID, userId: UUID) async throws -> String {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw ImageError.invalidImageData
        }
        
        let path = "\(userId.uuidString)/\(recipeId.uuidString)/\(UUID().uuidString).jpg"
        
        return try await SupabaseService.shared.uploadImage(imageData, path: path)
    }
    
    // MARK: - Image Picker Helper
    
    func compressImage(_ image: UIImage, maxSize: Int = 1024 * 1024) -> Data? {
        var compression: CGFloat = 0.8
        var imageData = image.jpegData(compressionQuality: compression)
        
        while let data = imageData, data.count > maxSize && compression > 0.1 {
            compression -= 0.1
            imageData = image.jpegData(compressionQuality: compression)
        }
        
        return imageData
    }
}

enum ImageError: Error {
    case invalidURL
    case requestFailed
    case invalidImageData
    case uploadFailed
}
