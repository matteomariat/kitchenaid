import Foundation
import SwiftUI

@MainActor
class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var isLoading = false
    @Published var currentRecipe: Recipe?
    @Published var detectedIngredients: [Ingredient] = []
    
    private let aiService = AIService.shared
    private let recipeRepository = RecipeRepository()
    private let fridgeRepository = FridgeRepository()
    private var currentUserId: UUID?
    
    func setUserId(_ userId: UUID) {
        self.currentUserId = userId
    }
    
    func sendMessage(_ text: String) async {
        guard let userId = currentUserId else { return }
        
        let userMessage = ChatMessage(content: text, isUser: true)
        messages.append(userMessage)
        
        // Detect ingredients in user message
        do {
            let ingredients = try await aiService.detectIngredients(in: text)
            if !ingredients.isEmpty {
                detectedIngredients.append(contentsOf: ingredients)
            }
        } catch {
            print("Failed to detect ingredients: \(error)")
        }
        
        isLoading = true
        
        do {
            // Check if this is a recipe request or refinement
            if currentRecipe == nil {
                // Generate new recipe
                let recipe = try await aiService.generateRecipe(prompt: text, userId: userId)
                
                // Search for recipe image
                if let imageURL = try? await ImageService.shared.searchRecipeImage(query: recipe.title) {
                    recipe.imageURL = imageURL
                }
                
                currentRecipe = recipe
                
                let aiMessage = ChatMessage(
                    content: "Voici votre recette: \(recipe.title)",
                    isUser: false,
                    recipe: recipe
                )
                messages.append(aiMessage)
            } else {
                // Refine existing recipe
                let refinedRecipe = try await aiService.refineRecipe(
                    originalRecipe: currentRecipe!,
                    refinementPrompt: text
                )
                
                currentRecipe = refinedRecipe
                
                let aiMessage = ChatMessage(
                    content: "J'ai modifié votre recette selon vos demandes.",
                    isUser: false,
                    recipe: refinedRecipe
                )
                messages.append(aiMessage)
            }
        } catch {
            let errorMessage = ChatMessage(
                content: "Désolé, une erreur s'est produite. Veuillez réessayer.",
                isUser: false
            )
            messages.append(errorMessage)
        }
        
        isLoading = false
    }
    
    func saveRecipe() async throws {
        guard let recipe = currentRecipe, let userId = currentUserId else {
            throw ChatError.noRecipeToSave
        }
        
        recipe.updatedAt = Date()
        try await recipeRepository.saveRecipe(recipe)
    }
    
    func addDetectedIngredientsToFridge() async throws {
        guard let userId = currentUserId else { return }
        
        for ingredient in detectedIngredients {
            let fridgeItem = FridgeItem(
                name: ingredient.name,
                quantity: ingredient.quantity,
                category: ingredient.category ?? .other,
                userId: userId
            )
            try await fridgeRepository.saveFridgeItem(fridgeItem)
        }
        
        detectedIngredients.removeAll()
    }
    
    func clearChat() {
        messages.removeAll()
        currentRecipe = nil
        detectedIngredients.removeAll()
    }
}

struct ChatMessage: Identifiable {
    let id = UUID()
    let content: String
    let isUser: Bool
    var recipe: Recipe?
    let timestamp = Date()
}

enum ChatError: Error {
    case noRecipeToSave
}
