import Foundation
import SwiftUI

@MainActor
class RecipeViewModel: ObservableObject {
    @Published var recipes: [Recipe] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let recipeRepository = RecipeRepository()
    private let imageService = ImageService.shared
    private var currentUserId: UUID?
    
    func setUserId(_ userId: UUID) {
        self.currentUserId = userId
    }
    
    func loadRecipes() async {
        guard let userId = currentUserId else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            recipes = try await recipeRepository.fetchRecipes(userId: userId)
        } catch {
            errorMessage = "Erreur lors du chargement des recettes: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func deleteRecipe(_ recipe: Recipe) async {
        do {
            try await recipeRepository.deleteRecipe(recipe)
            recipes.removeAll { $0.id == recipe.id }
        } catch {
            errorMessage = "Erreur lors de la suppression: \(error.localizedDescription)"
        }
    }
    
    func rateRecipe(_ recipe: Recipe, rating: Double) async {
        guard let index = recipes.firstIndex(where: { $0.id == recipe.id }) else { return }
        
        recipes[index].rating = rating
        recipes[index].updatedAt = Date()
        
        do {
            try await recipeRepository.saveRecipe(recipes[index])
        } catch {
            errorMessage = "Erreur lors de la sauvegarde de la note: \(error.localizedDescription)"
        }
    }
    
    func addComment(to recipe: Recipe, text: String) async {
        guard let userId = currentUserId,
              let index = recipes.firstIndex(where: { $0.id == recipe.id }) else { return }
        
        let comment = Comment(text: text, userId: userId)
        recipes[index].comments.append(comment)
        recipes[index].updatedAt = Date()
        
        do {
            try await recipeRepository.saveRecipe(recipes[index])
        } catch {
            errorMessage = "Erreur lors de l'ajout du commentaire: \(error.localizedDescription)"
        }
    }
    
    func addImage(to recipe: Recipe, image: UIImage) async {
        guard let userId = currentUserId,
              let index = recipes.firstIndex(where: { $0.id == recipe.id }) else { return }
        
        do {
            let imageURL = try await imageService.uploadImage(image, recipeId: recipe.id, userId: userId)
            recipes[index].customImages.append(imageURL)
            recipes[index].updatedAt = Date()
            
            try await recipeRepository.saveRecipe(recipes[index])
        } catch {
            errorMessage = "Erreur lors de l'ajout de l'image: \(error.localizedDescription)"
        }
    }
    
    func syncRecipes() async {
        guard let userId = currentUserId else { return }
        
        do {
            try await recipeRepository.syncRecipes(userId: userId)
            await loadRecipes()
        } catch {
            errorMessage = "Erreur lors de la synchronisation: \(error.localizedDescription)"
        }
    }
}
