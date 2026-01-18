import Foundation
import SwiftUI

@MainActor
class FridgeViewModel: ObservableObject {
    @Published var fridgeItems: [FridgeItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var shoppingSuggestions: [ShoppingListItem] = []
    @Published var substitutionSuggestions: [String] = []
    
    private let fridgeRepository = FridgeRepository()
    private let aiService = AIService.shared
    private(set) var currentUserId: UUID?
    
    func setUserId(_ userId: UUID) {
        self.currentUserId = userId
    }
    
    func loadFridgeItems() async {
        guard let userId = currentUserId else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            fridgeItems = try await fridgeRepository.fetchFridgeItems(userId: userId)
        } catch {
            errorMessage = "Erreur lors du chargement du frigo: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func addFridgeItem(_ item: FridgeItem) async {
        do {
            try await fridgeRepository.saveFridgeItem(item)
            fridgeItems.append(item)
        } catch {
            errorMessage = "Erreur lors de l'ajout: \(error.localizedDescription)"
        }
    }
    
    func deleteFridgeItem(_ item: FridgeItem) async {
        do {
            try await fridgeRepository.deleteFridgeItem(item)
            fridgeItems.removeAll { $0.id == item.id }
        } catch {
            errorMessage = "Erreur lors de la suppression: \(error.localizedDescription)"
        }
    }
    
    func generateShoppingSuggestions(for recipe: Recipe) async {
        isLoading = true
        
        do {
            shoppingSuggestions = try await aiService.suggestShoppingItems(
                for: recipe,
                currentFridge: fridgeItems
            )
        } catch {
            errorMessage = "Erreur lors de la génération des suggestions: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func getSubstitutionSuggestions(for ingredient: Ingredient) async {
        isLoading = true
        
        do {
            substitutionSuggestions = try await aiService.suggestSubstitutions(
                for: ingredient,
                availableItems: fridgeItems
            )
        } catch {
            errorMessage = "Erreur lors de la génération des suggestions: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func syncFridgeItems() async {
        guard let userId = currentUserId else { return }
        
        do {
            try await fridgeRepository.syncFridgeItems(userId: userId)
            await loadFridgeItems()
        } catch {
            errorMessage = "Erreur lors de la synchronisation: \(error.localizedDescription)"
        }
    }
}
