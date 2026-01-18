import Foundation

protocol FridgeRepositoryProtocol {
    func saveFridgeItem(_ item: FridgeItem) async throws
    func fetchFridgeItems(userId: UUID) async throws -> [FridgeItem]
    func deleteFridgeItem(_ item: FridgeItem) async throws
    func syncFridgeItems(userId: UUID) async throws
}

class FridgeRepository: FridgeRepositoryProtocol {
    private let supabaseService = SupabaseService.shared
    private let localStorageService = LocalStorageService.shared
    
    func saveFridgeItem(_ item: FridgeItem) async throws {
        // Save locally first
        try localStorageService.saveFridgeItemLocally(item)
        
        // Try to sync to cloud
        do {
            try await supabaseService.saveFridgeItem(item)
            try localStorageService.markFridgeItemAsSynced(item)
        } catch {
            // Item saved locally, will sync later
            print("⚠️ Failed to sync fridge item to cloud: \(error)")
        }
    }
    
    func fetchFridgeItems(userId: UUID) async throws -> [FridgeItem] {
        // Try to fetch from cloud first
        do {
            let cloudItems = try await supabaseService.fetchFridgeItems(userId: userId)
            
            // Save to local storage
            for item in cloudItems {
                try? localStorageService.saveFridgeItemLocally(item)
            }
            
            return cloudItems
        } catch {
            // Fallback to local storage
            print("⚠️ Failed to fetch from cloud, using local: \(error)")
            return try localStorageService.fetchFridgeItemsLocally(userId: userId)
        }
    }
    
    func deleteFridgeItem(_ item: FridgeItem) async throws {
        // Delete locally
        try localStorageService.deleteFridgeItemLocally(item)
        
        // Try to delete from cloud
        do {
            try await supabaseService.deleteFridgeItem(item)
        } catch {
            print("⚠️ Failed to delete fridge item from cloud: \(error)")
        }
    }
    
    func syncFridgeItems(userId: UUID) async throws {
        let unsyncedItems = try localStorageService.getUnsyncedFridgeItems(userId: userId)
        
        for item in unsyncedItems {
            do {
                try await supabaseService.saveFridgeItem(item)
                try localStorageService.markFridgeItemAsSynced(item)
            } catch {
                print("⚠️ Failed to sync fridge item \(item.id): \(error)")
            }
        }
    }
}
