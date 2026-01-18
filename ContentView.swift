import SwiftUI
import SwiftData

struct ContentView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        Group {
            if authManager.isAuthenticated {
                MainTabView()
                    .onAppear {
                        LocalStorageService.shared.setModelContext(modelContext)
                    }
            } else {
                LoginView()
            }
        }
        .task {
            await authManager.checkAuthStatus()
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @StateObject private var chatViewModel = ChatViewModel()
    @StateObject private var recipeViewModel = RecipeViewModel()
    @StateObject private var fridgeViewModel = FridgeViewModel()
    @StateObject private var shoppingListViewModel = ShoppingListViewModel()
    
    var body: some View {
        TabView {
            ChatView()
                .environmentObject(chatViewModel)
                .tabItem {
                    Label("Chat", systemImage: "message.fill")
                }
            
            RecipeListView()
                .environmentObject(recipeViewModel)
                .tabItem {
                    Label("Recettes", systemImage: "book.fill")
                }
            
            FridgeView()
                .environmentObject(fridgeViewModel)
                .tabItem {
                    Label("Frigo", systemImage: "refrigerator.fill")
                }
            
            ShoppingListView()
                .environmentObject(shoppingListViewModel)
                .tabItem {
                    Label("Courses", systemImage: "cart.fill")
                }
        }
        .onAppear {
            setupViewModels()
        }
    }
    
    private func setupViewModels() {
        guard let userId = authManager.currentUser?.id else { return }
        
        chatViewModel.setUserId(userId)
        recipeViewModel.setUserId(userId)
        fridgeViewModel.setUserId(userId)
        shoppingListViewModel.setUserId(userId)
        
        Task {
            await recipeViewModel.loadRecipes()
            await fridgeViewModel.loadFridgeItems()
            await shoppingListViewModel.loadShoppingLists()
        }
    }
}
