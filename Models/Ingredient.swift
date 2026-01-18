import Foundation

enum IngredientCategory: String, Codable, CaseIterable {
    case vegetables = "légumes"
    case fruits = "fruits"
    case meat = "viande"
    case fish = "poisson"
    case dairy = "produits laitiers"
    case grains = "céréales"
    case spices = "épices"
    case condiments = "condiments"
    case beverages = "boissons"
    case other = "autre"
}

struct Ingredient: Codable, Identifiable, Hashable {
    let id: UUID
    var name: String
    var quantity: String
    var unit: String?
    var category: IngredientCategory?
    
    init(id: UUID = UUID(), name: String, quantity: String, unit: String? = nil, category: IngredientCategory? = nil) {
        self.id = id
        self.name = name
        self.quantity = quantity
        self.unit = unit
        self.category = category
    }
}
