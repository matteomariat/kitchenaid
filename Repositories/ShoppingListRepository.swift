import Foundation

protocol ShoppingListRepositoryProtocol {
    func saveShoppingList(_ list: ShoppingList) async throws
    func fetchShoppingLists(userId: UUID) async throws -> [ShoppingList]
    func deleteShoppingList(_ list: ShoppingList) async throws
    func syncShoppingLists(userId: UUID) async throws
}

class ShoppingListRepository: ShoppingListRepositoryProtocol {
    private let supabaseService = SupabaseService.shared
    private let localStorageService = LocalStorageService.shared
    
    func saveShoppingList(_ list: ShoppingList) async throws {
        // Save locally first
        try localStorageService.saveShoppingListLocally(list)
        
        // Try to sync to cloud
        do {
            try await supabaseService.saveShoppingList(list)
            try localStorageService.markShoppingListAsSynced(list)
        } catch {
            // List saved locally, will sync later
            print("⚠️ Failed to sync shopping list to cloud: \(error)")
        }
    }
    
    func fetchShoppingLists(userId: UUID) async throws -> [ShoppingList] {
        // Try to fetch from cloud first
        do {
            let cloudLists = try await supabaseService.fetchShoppingLists(userId: userId)
            
            // Save to local storage
            for list in cloudLists {
                try? localStorageService.saveShoppingListLocally(list)
            }
            
            return cloudLists
        } catch {
            // Fallback to local storage
            print("⚠️ Failed to fetch from cloud, using local: \(error)")
            return try localStorageService.fetchShoppingListsLocally(userId: userId)
        }
    }
    
    func deleteShoppingList(_ list: ShoppingList) async throws {
        // Delete locally
        try localStorageService.deleteShoppingListLocally(list)
        
        // Try to delete from cloud
        do {
            try await supabaseService.deleteShoppingList(list)
        } catch {
            print("⚠️ Failed to delete shopping list from cloud: \(error)")
        }
    }
    
    func syncShoppingLists(userId: UUID) async throws {
        let unsyncedLists = try localStorageService.getUnsyncedShoppingLists(userId: userId)
        
        for list in unsyncedLists {
            do {
                try await supabaseService.saveShoppingList(list)
                try localStorageService.markShoppingListAsSynced(list)
            } catch {
                print("⚠️ Failed to sync shopping list \(list.id): \(error)")
            }
        }
    }
}
