import Foundation
import SwiftData

class LocalStorageService {
    static let shared = LocalStorageService()
    
    private var modelContext: ModelContext?
    
    private init() {}
    
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }
    
    // MARK: - Recipes
    
    func saveRecipeLocally(_ recipe: Recipe) throws {
        guard let context = modelContext else {
            throw LocalStorageError.contextNotSet
        }
        
        context.insert(recipe)
        try context.save()
    }
    
    func fetchRecipesLocally(userId: UUID) throws -> [Recipe] {
        guard let context = modelContext else {
            throw LocalStorageError.contextNotSet
        }
        
        let descriptor = FetchDescriptor<Recipe>(
            predicate: #Predicate { $0.userId == userId }
        )
        
        return try context.fetch(descriptor)
    }
    
    func deleteRecipeLocally(_ recipe: Recipe) throws {
        guard let context = modelContext else {
            throw LocalStorageError.contextNotSet
        }
        
        context.delete(recipe)
        try context.save()
    }
    
    // MARK: - Fridge Items
    
    func saveFridgeItemLocally(_ item: FridgeItem) throws {
        guard let context = modelContext else {
            throw LocalStorageError.contextNotSet
        }
        
        context.insert(item)
        try context.save()
    }
    
    func fetchFridgeItemsLocally(userId: UUID) throws -> [FridgeItem] {
        guard let context = modelContext else {
            throw LocalStorageError.contextNotSet
        }
        
        let descriptor = FetchDescriptor<FridgeItem>(
            predicate: #Predicate { $0.userId == userId }
        )
        
        return try context.fetch(descriptor)
    }
    
    func deleteFridgeItemLocally(_ item: FridgeItem) throws {
        guard let context = modelContext else {
            throw LocalStorageError.contextNotSet
        }
        
        context.delete(item)
        try context.save()
    }
    
    // MARK: - Shopping Lists
    
    func saveShoppingListLocally(_ list: ShoppingList) throws {
        guard let context = modelContext else {
            throw LocalStorageError.contextNotSet
        }
        
        context.insert(list)
        try context.save()
    }
    
    func fetchShoppingListsLocally(userId: UUID) throws -> [ShoppingList] {
        guard let context = modelContext else {
            throw LocalStorageError.contextNotSet
        }
        
        let descriptor = FetchDescriptor<ShoppingList>(
            predicate: #Predicate { $0.userId == userId }
        )
        
        return try context.fetch(descriptor)
    }
    
    func deleteShoppingListLocally(_ list: ShoppingList) throws {
        guard let context = modelContext else {
            throw LocalStorageError.contextNotSet
        }
        
        context.delete(list)
        try context.save()
    }
    
    // MARK: - Sync Helpers
    
    func getUnsyncedRecipes(userId: UUID) throws -> [Recipe] {
        guard let context = modelContext else {
            throw LocalStorageError.contextNotSet
        }
        
        let descriptor = FetchDescriptor<Recipe>(
            predicate: #Predicate { recipe in
                recipe.userId == userId && !recipe.isSynced
            }
        )
        
        return try context.fetch(descriptor)
    }
    
    func getUnsyncedFridgeItems(userId: UUID) throws -> [FridgeItem] {
        guard let context = modelContext else {
            throw LocalStorageError.contextNotSet
        }
        
        let descriptor = FetchDescriptor<FridgeItem>(
            predicate: #Predicate { item in
                item.userId == userId && !item.isSynced
            }
        )
        
        return try context.fetch(descriptor)
    }
    
    func getUnsyncedShoppingLists(userId: UUID) throws -> [ShoppingList] {
        guard let context = modelContext else {
            throw LocalStorageError.contextNotSet
        }
        
        let descriptor = FetchDescriptor<ShoppingList>(
            predicate: #Predicate { list in
                list.userId == userId && !list.isSynced
            }
        )
        
        return try context.fetch(descriptor)
    }
    
    func markRecipeAsSynced(_ recipe: Recipe) throws {
        guard let context = modelContext else {
            throw LocalStorageError.contextNotSet
        }
        
        recipe.isSynced = true
        try context.save()
    }
    
    func markFridgeItemAsSynced(_ item: FridgeItem) throws {
        guard let context = modelContext else {
            throw LocalStorageError.contextNotSet
        }
        
        item.isSynced = true
        try context.save()
    }
    
    func markShoppingListAsSynced(_ list: ShoppingList) throws {
        guard let context = modelContext else {
            throw LocalStorageError.contextNotSet
        }
        
        list.isSynced = true
        try context.save()
    }
}

enum LocalStorageError: Error {
    case contextNotSet
    case fetchFailed
    case saveFailed
}
