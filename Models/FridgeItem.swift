import Foundation
import SwiftData

@Model
final class FridgeItem: Identifiable {
    @Attribute(.unique) var id: UUID
    var name: String
    var quantity: String
    var expiryDate: Date?
    var category: String // IngredientCategory rawValue
    var addedAt: Date
    var userId: UUID
    var isSynced: Bool
    
    init(
        id: UUID = UUID(),
        name: String,
        quantity: String,
        expiryDate: Date? = nil,
        category: IngredientCategory,
        addedAt: Date = Date(),
        userId: UUID,
        isSynced: Bool = false
    ) {
        self.id = id
        self.name = name
        self.quantity = quantity
        self.expiryDate = expiryDate
        self.category = category.rawValue
        self.addedAt = addedAt
        self.userId = userId
        self.isSynced = isSynced
    }
    
    var categoryEnum: IngredientCategory {
        get {
            IngredientCategory(rawValue: category) ?? .other
        }
        set {
            category = newValue.rawValue
        }
    }
}

extension FridgeItem: Codable {
    enum CodingKeys: String, CodingKey {
        case id, name, quantity, expiryDate, category, addedAt, userId
    }
    
    convenience init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let id = try container.decode(UUID.self, forKey: .id)
        let name = try container.decode(String.self, forKey: .name)
        let quantity = try container.decode(String.self, forKey: .quantity)
        let expiryDate = try container.decodeIfPresent(Date.self, forKey: .expiryDate)
        let categoryStr = try container.decode(String.self, forKey: .category)
        let category = IngredientCategory(rawValue: categoryStr) ?? .other
        let addedAt = try container.decode(Date.self, forKey: .addedAt)
        let userId = try container.decode(UUID.self, forKey: .userId)
        
        self.init(
            id: id,
            name: name,
            quantity: quantity,
            expiryDate: expiryDate,
            category: category,
            addedAt: addedAt,
            userId: userId
        )
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(quantity, forKey: .quantity)
        try container.encodeIfPresent(expiryDate, forKey: .expiryDate)
        try container.encode(category, forKey: .category)
        try container.encode(addedAt, forKey: .addedAt)
        try container.encode(userId, forKey: .userId)
    }
}
