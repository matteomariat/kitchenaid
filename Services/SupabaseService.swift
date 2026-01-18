import Foundation
import Supabase

class SupabaseService {
    static let shared = SupabaseService()
    
    private var client: SupabaseClient?
    
    private init() {
        setupClient()
    }
    
    private func setupClient() {
        guard !Constants.supabaseURL.isEmpty,
              !Constants.supabaseAnonKey.isEmpty else {
            print("⚠️ Supabase credentials not configured")
            return
        }
        
        client = SupabaseClient(
            supabaseURL: URL(string: Constants.supabaseURL)!,
            supabaseKey: Constants.supabaseAnonKey
        )
    }
    
    // MARK: - Authentication
    
    func signUp(email: String, password: String) async throws -> User {
        guard let client = client else {
            throw SupabaseError.notConfigured
        }
        
        let response = try await client.auth.signUp(
            email: email,
            password: password
        )
        
        guard let user = response.user else {
            throw SupabaseError.authenticationFailed
        }
        
        return User(
            id: UUID(uuidString: user.id.uuidString) ?? UUID(),
            email: user.email ?? email,
            name: user.userMetadata?["name"] as? String,
            createdAt: user.createdAt ?? Date()
        )
    }
    
    func signIn(email: String, password: String) async throws -> User {
        guard let client = client else {
            throw SupabaseError.notConfigured
        }
        
        let response = try await client.auth.signIn(
            email: email,
            password: password
        )
        
        guard let user = response.user else {
            throw SupabaseError.authenticationFailed
        }
        
        return User(
            id: UUID(uuidString: user.id.uuidString) ?? UUID(),
            email: user.email ?? email,
            name: user.userMetadata?["name"] as? String,
            createdAt: user.createdAt ?? Date()
        )
    }
    
    func signOut() async throws {
        guard let client = client else {
            throw SupabaseError.notConfigured
        }
        
        try await client.auth.signOut()
    }
    
    func getCurrentUser() async throws -> User? {
        guard let client = client else {
            throw SupabaseError.notConfigured
        }
        
        guard let session = try await client.auth.session else {
            return nil
        }
        
        let user = session.user
        return User(
            id: UUID(uuidString: user.id.uuidString) ?? UUID(),
            email: user.email ?? "",
            name: user.userMetadata?["name"] as? String,
            createdAt: user.createdAt ?? Date()
        )
    }
    
    // MARK: - Recipes
    
    func saveRecipe(_ recipe: Recipe) async throws {
        guard let client = client else {
            throw SupabaseError.notConfigured
        }
        
        let recipeDict: [String: Any] = [
            "id": recipe.id.uuidString,
            "title": recipe.title,
            "description": recipe.description as Any,
            "ingredients": try JSONEncoder().encode(recipe.ingredients),
            "steps": try JSONEncoder().encode(recipe.steps),
            "prep_time": recipe.prepTime as Any,
            "cook_time": recipe.cookTime as Any,
            "servings": recipe.servings as Any,
            "difficulty": recipe.difficulty as Any,
            "image_url": recipe.imageURL as Any,
            "custom_images": try JSONEncoder().encode(recipe.customImages),
            "rating": recipe.rating as Any,
            "comments": try JSONEncoder().encode(recipe.comments),
            "created_at": ISO8601DateFormatter().string(from: recipe.createdAt),
            "updated_at": ISO8601DateFormatter().string(from: recipe.updatedAt),
            "user_id": recipe.userId.uuidString
        ]
        
        try await client.database
            .from("recipes")
            .upsert(recipeDict)
            .execute()
    }
    
    func fetchRecipes(userId: UUID) async throws -> [Recipe] {
        guard let client = client else {
            throw SupabaseError.notConfigured
        }
        
        let response: [RecipeDTO] = try await client.database
            .from("recipes")
            .select()
            .eq("user_id", value: userId.uuidString)
            .execute()
            .value
        
        return response.compactMap { try? $0.toRecipe() }
    }
    
    func deleteRecipe(_ recipe: Recipe) async throws {
        guard let client = client else {
            throw SupabaseError.notConfigured
        }
        
        try await client.database
            .from("recipes")
            .delete()
            .eq("id", value: recipe.id.uuidString)
            .execute()
    }
    
    // MARK: - Fridge Items
    
    func saveFridgeItem(_ item: FridgeItem) async throws {
        guard let client = client else {
            throw SupabaseError.notConfigured
        }
        
        let itemDict: [String: Any] = [
            "id": item.id.uuidString,
            "name": item.name,
            "quantity": item.quantity,
            "expiry_date": item.expiryDate.map { ISO8601DateFormatter().string(from: $0) } as Any,
            "category": item.category,
            "added_at": ISO8601DateFormatter().string(from: item.addedAt),
            "user_id": item.userId.uuidString
        ]
        
        try await client.database
            .from("fridge_items")
            .upsert(itemDict)
            .execute()
    }
    
    func fetchFridgeItems(userId: UUID) async throws -> [FridgeItem] {
        guard let client = client else {
            throw SupabaseError.notConfigured
        }
        
        let response: [FridgeItemDTO] = try await client.database
            .from("fridge_items")
            .select()
            .eq("user_id", value: userId.uuidString)
            .execute()
            .value
        
        return response.compactMap { try? $0.toFridgeItem() }
    }
    
    func deleteFridgeItem(_ item: FridgeItem) async throws {
        guard let client = client else {
            throw SupabaseError.notConfigured
        }
        
        try await client.database
            .from("fridge_items")
            .delete()
            .eq("id", value: item.id.uuidString)
            .execute()
    }
    
    // MARK: - Shopping Lists
    
    func saveShoppingList(_ list: ShoppingList) async throws {
        guard let client = client else {
            throw SupabaseError.notConfigured
        }
        
        let listDict: [String: Any] = [
            "id": list.id.uuidString,
            "name": list.name,
            "items": try JSONEncoder().encode(list.items),
            "created_at": ISO8601DateFormatter().string(from: list.createdAt),
            "updated_at": ISO8601DateFormatter().string(from: list.updatedAt),
            "user_id": list.userId.uuidString
        ]
        
        try await client.database
            .from("shopping_lists")
            .upsert(listDict)
            .execute()
    }
    
    func fetchShoppingLists(userId: UUID) async throws -> [ShoppingList] {
        guard let client = client else {
            throw SupabaseError.notConfigured
        }
        
        let response: [ShoppingListDTO] = try await client.database
            .from("shopping_lists")
            .select()
            .eq("user_id", value: userId.uuidString)
            .execute()
            .value
        
        return response.compactMap { try? $0.toShoppingList() }
    }
    
    func deleteShoppingList(_ list: ShoppingList) async throws {
        guard let client = client else {
            throw SupabaseError.notConfigured
        }
        
        try await client.database
            .from("shopping_lists")
            .delete()
            .eq("id", value: list.id.uuidString)
            .execute()
    }
    
    // MARK: - Image Upload
    
    func uploadImage(_ imageData: Data, path: String) async throws -> String {
        guard let client = client else {
            throw SupabaseError.notConfigured
        }
        
        let file = File(name: path, data: imageData, fileName: path, contentType: "image/jpeg")
        
        try await client.storage
            .from("recipe-images")
            .upload(path: path, file: file, options: FileOptions(upsert: true))
        
        let publicURL = try client.storage
            .from("recipe-images")
            .getPublicURL(path: path)
        
        return publicURL.absoluteString
    }
}

// MARK: - DTOs

struct RecipeDTO: Codable {
    let id: String
    let title: String
    let description: String?
    let ingredients: Data
    let steps: Data
    let prep_time: Int?
    let cook_time: Int?
    let servings: Int?
    let difficulty: String?
    let image_url: String?
    let custom_images: Data?
    let rating: Double?
    let comments: Data?
    let created_at: String
    let updated_at: String
    let user_id: String
    
    func toRecipe() throws -> Recipe {
        let formatter = ISO8601DateFormatter()
        let ingredientsArray = try JSONDecoder().decode([Ingredient].self, from: ingredients)
        let stepsArray = try JSONDecoder().decode([RecipeStep].self, from: steps)
        let customImages = custom_images.flatMap { try? JSONDecoder().decode([String].self, from: $0) } ?? []
        let commentsArray = comments.flatMap { try? JSONDecoder().decode([Comment].self, from: $0) } ?? []
        
        return Recipe(
            id: UUID(uuidString: id) ?? UUID(),
            title: title,
            description: description,
            ingredients: ingredientsArray,
            steps: stepsArray,
            prepTime: prep_time,
            cookTime: cook_time,
            servings: servings,
            difficulty: difficulty.flatMap { Difficulty(rawValue: $0) },
            imageURL: image_url,
            customImages: customImages,
            rating: rating,
            comments: commentsArray,
            createdAt: formatter.date(from: created_at) ?? Date(),
            updatedAt: formatter.date(from: updated_at) ?? Date(),
            userId: UUID(uuidString: user_id) ?? UUID(),
            isSynced: true
        )
    }
}

struct FridgeItemDTO: Codable {
    let id: String
    let name: String
    let quantity: String
    let expiry_date: String?
    let category: String
    let added_at: String
    let user_id: String
    
    func toFridgeItem() throws -> FridgeItem {
        let formatter = ISO8601DateFormatter()
        let expiryDate = expiry_date.flatMap { formatter.date(from: $0) }
        let addedAt = formatter.date(from: added_at) ?? Date()
        let categoryEnum = IngredientCategory(rawValue: category) ?? .other
        
        return FridgeItem(
            id: UUID(uuidString: id) ?? UUID(),
            name: name,
            quantity: quantity,
            expiryDate: expiryDate,
            category: categoryEnum,
            addedAt: addedAt,
            userId: UUID(uuidString: user_id) ?? UUID(),
            isSynced: true
        )
    }
}

struct ShoppingListDTO: Codable {
    let id: String
    let name: String
    let items: Data
    let created_at: String
    let updated_at: String
    let user_id: String
    
    func toShoppingList() throws -> ShoppingList {
        let formatter = ISO8601DateFormatter()
        let itemsArray = try JSONDecoder().decode([ShoppingListItem].self, from: items)
        
        return ShoppingList(
            id: UUID(uuidString: id) ?? UUID(),
            name: name,
            items: itemsArray,
            createdAt: formatter.date(from: created_at) ?? Date(),
            updatedAt: formatter.date(from: updated_at) ?? Date(),
            userId: UUID(uuidString: user_id) ?? UUID(),
            isSynced: true
        )
    }
}

enum SupabaseError: Error {
    case notConfigured
    case authenticationFailed
    case networkError
}
