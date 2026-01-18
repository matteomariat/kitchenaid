import Foundation
import SwiftUI

@MainActor
class ShoppingListViewModel: ObservableObject {
    @Published var shoppingLists: [ShoppingList] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let shoppingListRepository = ShoppingListRepository()
    private(set) var currentUserId: UUID?
    
    func setUserId(_ userId: UUID) {
        self.currentUserId = userId
    }
    
    func loadShoppingLists() async {
        guard let userId = currentUserId else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            shoppingLists = try await shoppingListRepository.fetchShoppingLists(userId: userId)
        } catch {
            errorMessage = "Erreur lors du chargement des listes: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func createShoppingList(name: String, items: [ShoppingListItem] = []) async {
        guard let userId = currentUserId else { return }
        
        let list = ShoppingList(
            name: name,
            items: items,
            userId: userId
        )
        
        do {
            try await shoppingListRepository.saveShoppingList(list)
            shoppingLists.append(list)
        } catch {
            errorMessage = "Erreur lors de la création de la liste: \(error.localizedDescription)"
        }
    }
    
    func createShoppingList(from recipe: Recipe, items: [ShoppingListItem]) async {
        await createShoppingList(name: "Liste pour \(recipe.title)", items: items)
    }
    
    func updateShoppingList(_ list: ShoppingList) async {
        guard let index = shoppingLists.firstIndex(where: { $0.id == list.id }) else { return }
        
        shoppingLists[index] = list
        shoppingLists[index].updatedAt = Date()
        
        do {
            try await shoppingListRepository.saveShoppingList(shoppingLists[index])
        } catch {
            errorMessage = "Erreur lors de la mise à jour: \(error.localizedDescription)"
        }
    }
    
    func deleteShoppingList(_ list: ShoppingList) async {
        do {
            try await shoppingListRepository.deleteShoppingList(list)
            shoppingLists.removeAll { $0.id == list.id }
        } catch {
            errorMessage = "Erreur lors de la suppression: \(error.localizedDescription)"
        }
    }
    
    func syncShoppingLists() async {
        guard let userId = currentUserId else { return }
        
        do {
            try await shoppingListRepository.syncShoppingLists(userId: userId)
            await loadShoppingLists()
        } catch {
            errorMessage = "Erreur lors de la synchronisation: \(error.localizedDescription)"
        }
    }
}
