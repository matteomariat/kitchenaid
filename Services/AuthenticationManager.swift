import Foundation
import SwiftUI

@MainActor
class AuthenticationManager: ObservableObject {
    @Published var currentUser: User?
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let supabaseService = SupabaseService.shared
    
    init() {
        Task {
            await checkAuthStatus()
        }
    }
    
    func checkAuthStatus() async {
        isLoading = true
        
        do {
            currentUser = try await supabaseService.getCurrentUser()
            isAuthenticated = currentUser != nil
        } catch {
            isAuthenticated = false
            currentUser = nil
        }
        
        isLoading = false
    }
    
    func signIn(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            currentUser = try await supabaseService.signIn(email: email, password: password)
            isAuthenticated = true
        } catch {
            errorMessage = "Erreur de connexion: \(error.localizedDescription)"
            isAuthenticated = false
        }
        
        isLoading = false
    }
    
    func signUp(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            currentUser = try await supabaseService.signUp(email: email, password: password)
            isAuthenticated = true
        } catch {
            errorMessage = "Erreur d'inscription: \(error.localizedDescription)"
            isAuthenticated = false
        }
        
        isLoading = false
    }
    
    func signOut() async {
        isLoading = true
        
        do {
            try await supabaseService.signOut()
            currentUser = nil
            isAuthenticated = false
        } catch {
            errorMessage = "Erreur de déconnexion: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
}
