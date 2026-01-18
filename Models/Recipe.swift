import Foundation
import SwiftData

enum Difficulty: String, Codable, CaseIterable {
    case easy = "facile"
    case medium = "moyen"
    case hard = "difficile"
}

struct RecipeStep: Codable, Identifiable {
    let id: UUID
    var stepNumber: Int
    var instruction: String
    
    init(id: UUID = UUID(), stepNumber: Int, instruction: String) {
        self.id = id
        self.stepNumber = stepNumber
        self.instruction = instruction
    }
}

struct Comment: Codable, Identifiable {
    let id: UUID
    var text: String
    var createdAt: Date
    var userId: UUID
    var userName: String?
    
    init(id: UUID = UUID(), text: String, createdAt: Date = Date(), userId: UUID, userName: String? = nil) {
        self.id = id
        self.text = text
        self.createdAt = createdAt
        self.userId = userId
        self.userName = userName
    }
}

@Model
final class Recipe: Identifiable {
    @Attribute(.unique) var id: UUID
    var title: String
    var description: String?
    var ingredients: [Ingredient]
    var steps: [RecipeStep]
    var prepTime: Int? // minutes
    var cookTime: Int? // minutes
    var servings: Int?
    var difficulty: String? // Difficulty rawValue
    var imageURL: String?
    var customImages: [String]
    var rating: Double?
    var comments: [Comment]
    var createdAt: Date
    var updatedAt: Date
    var userId: UUID
    var isSynced: Bool
    
    init(
        id: UUID = UUID(),
        title: String,
        description: String? = nil,
        ingredients: [Ingredient] = [],
        steps: [RecipeStep] = [],
        prepTime: Int? = nil,
        cookTime: Int? = nil,
        servings: Int? = nil,
        difficulty: Difficulty? = nil,
        imageURL: String? = nil,
        customImages: [String] = [],
        rating: Double? = nil,
        comments: [Comment] = [],
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        userId: UUID,
        isSynced: Bool = false
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.ingredients = ingredients
        self.steps = steps
        self.prepTime = prepTime
        self.cookTime = cookTime
        self.servings = servings
        self.difficulty = difficulty?.rawValue
        self.imageURL = imageURL
        self.customImages = customImages
        self.rating = rating
        self.comments = comments
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.userId = userId
        self.isSynced = isSynced
    }
    
    var difficultyEnum: Difficulty? {
        get {
            guard let difficulty = difficulty else { return nil }
            return Difficulty(rawValue: difficulty)
        }
        set {
            difficulty = newValue?.rawValue
        }
    }
}

extension Recipe: Codable {
    enum CodingKeys: String, CodingKey {
        case id, title, description, ingredients, steps
        case prepTime, cookTime, servings, difficulty
        case imageURL, customImages, rating, comments
        case createdAt, updatedAt, userId
    }
    
    convenience init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let id = try container.decode(UUID.self, forKey: .id)
        let title = try container.decode(String.self, forKey: .title)
        let description = try container.decodeIfPresent(String.self, forKey: .description)
        let ingredients = try container.decode([Ingredient].self, forKey: .ingredients)
        let steps = try container.decode([RecipeStep].self, forKey: .steps)
        let prepTime = try container.decodeIfPresent(Int.self, forKey: .prepTime)
        let cookTime = try container.decodeIfPresent(Int.self, forKey: .cookTime)
        let servings = try container.decodeIfPresent(Int.self, forKey: .servings)
        let difficultyStr = try container.decodeIfPresent(String.self, forKey: .difficulty)
        let difficulty = difficultyStr.flatMap { Difficulty(rawValue: $0) }
        let imageURL = try container.decodeIfPresent(String.self, forKey: .imageURL)
        let customImages = try container.decodeIfPresent([String].self, forKey: .customImages) ?? []
        let rating = try container.decodeIfPresent(Double.self, forKey: .rating)
        let comments = try container.decodeIfPresent([Comment].self, forKey: .comments) ?? []
        let createdAt = try container.decode(Date.self, forKey: .createdAt)
        let updatedAt = try container.decode(Date.self, forKey: .updatedAt)
        let userId = try container.decode(UUID.self, forKey: .userId)
        
        self.init(
            id: id,
            title: title,
            description: description,
            ingredients: ingredients,
            steps: steps,
            prepTime: prepTime,
            cookTime: cookTime,
            servings: servings,
            difficulty: difficulty,
            imageURL: imageURL,
            customImages: customImages,
            rating: rating,
            comments: comments,
            createdAt: createdAt,
            updatedAt: updatedAt,
            userId: userId
        )
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encodeIfPresent(description, forKey: .description)
        try container.encode(ingredients, forKey: .ingredients)
        try container.encode(steps, forKey: .steps)
        try container.encodeIfPresent(prepTime, forKey: .prepTime)
        try container.encodeIfPresent(cookTime, forKey: .cookTime)
        try container.encodeIfPresent(servings, forKey: .servings)
        try container.encodeIfPresent(difficulty, forKey: .difficulty)
        try container.encodeIfPresent(imageURL, forKey: .imageURL)
        try container.encode(customImages, forKey: .customImages)
        try container.encodeIfPresent(rating, forKey: .rating)
        try container.encode(comments, forKey: .comments)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(updatedAt, forKey: .updatedAt)
        try container.encode(userId, forKey: .userId)
    }
}
