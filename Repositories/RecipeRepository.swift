import Foundation

protocol RecipeRepositoryProtocol {
    func saveRecipe(_ recipe: Recipe) async throws
    func fetchRecipes(userId: UUID) async throws -> [Recipe]
    func deleteRecipe(_ recipe: Recipe) async throws
    func syncRecipes(userId: UUID) async throws
}

class RecipeRepository: RecipeRepositoryProtocol {
    private let supabaseService = SupabaseService.shared
    private let localStorageService = LocalStorageService.shared
    
    func saveRecipe(_ recipe: Recipe) async throws {
        // Save locally first
        try localStorageService.saveRecipeLocally(recipe)
        
        // Try to sync to cloud
        do {
            try await supabaseService.saveRecipe(recipe)
            try localStorageService.markRecipeAsSynced(recipe)
        } catch {
            // Recipe saved locally, will sync later
            print("⚠️ Failed to sync recipe to cloud: \(error)")
        }
    }
    
    func fetchRecipes(userId: UUID) async throws -> [Recipe] {
        // Try to fetch from cloud first
        do {
            let cloudRecipes = try await supabaseService.fetchRecipes(userId: userId)
            
            // Save to local storage
            for recipe in cloudRecipes {
                try? localStorageService.saveRecipeLocally(recipe)
            }
            
            return cloudRecipes
        } catch {
            // Fallback to local storage
            print("⚠️ Failed to fetch from cloud, using local: \(error)")
            return try localStorageService.fetchRecipesLocally(userId: userId)
        }
    }
    
    func deleteRecipe(_ recipe: Recipe) async throws {
        // Delete locally
        try localStorageService.deleteRecipeLocally(recipe)
        
        // Try to delete from cloud
        do {
            try await supabaseService.deleteRecipe(recipe)
        } catch {
            print("⚠️ Failed to delete recipe from cloud: \(error)")
        }
    }
    
    func syncRecipes(userId: UUID) async throws {
        let unsyncedRecipes = try localStorageService.getUnsyncedRecipes(userId: userId)
        
        for recipe in unsyncedRecipes {
            do {
                try await supabaseService.saveRecipe(recipe)
                try localStorageService.markRecipeAsSynced(recipe)
            } catch {
                print("⚠️ Failed to sync recipe \(recipe.id): \(error)")
            }
        }
    }
}
