import SwiftUI
import SwiftData

@main
struct KitchenAidApp: App {
    @StateObject private var authManager = AuthenticationManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authManager)
                .modelContainer(for: [Recipe.self, FridgeItem.self, ShoppingList.self])
        }
    }
}
