import Foundation
import SwiftData

struct ShoppingListItem: Codable, Identifiable {
    let id: UUID
    var name: String
    var quantity: String
    var unit: String?
    var isChecked: Bool
    
    init(id: UUID = UUID(), name: String, quantity: String, unit: String? = nil, isChecked: Bool = false) {
        self.id = id
        self.name = name
        self.quantity = quantity
        self.unit = unit
        self.isChecked = isChecked
    }
}

@Model
final class ShoppingList: Identifiable {
    @Attribute(.unique) var id: UUID
    var name: String
    var items: [ShoppingListItem]
    var createdAt: Date
    var updatedAt: Date
    var userId: UUID
    var isSynced: Bool
    
    init(
        id: UUID = UUID(),
        name: String,
        items: [ShoppingListItem] = [],
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        userId: UUID,
        isSynced: Bool = false
    ) {
        self.id = id
        self.name = name
        self.items = items
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.userId = userId
        self.isSynced = isSynced
    }
}

extension ShoppingList: Codable {
    enum CodingKeys: String, CodingKey {
        case id, name, items, createdAt, updatedAt, userId
    }
    
    convenience init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let id = try container.decode(UUID.self, forKey: .id)
        let name = try container.decode(String.self, forKey: .name)
        let items = try container.decode([ShoppingListItem].self, forKey: .items)
        let createdAt = try container.decode(Date.self, forKey: .createdAt)
        let updatedAt = try container.decode(Date.self, forKey: .updatedAt)
        let userId = try container.decode(UUID.self, forKey: .userId)
        
        self.init(
            id: id,
            name: name,
            items: items,
            createdAt: createdAt,
            updatedAt: updatedAt,
            userId: userId
        )
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(items, forKey: .items)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(updatedAt, forKey: .updatedAt)
        try container.encode(userId, forKey: .userId)
    }
}
