import Foundation

// MARK: - Configuration Example
// Copy this file to Constants.swift and fill in your API keys

enum Constants {
    // API Keys - Should be stored in Keychain in production
    // Get your Gemini API key from: https://makersuite.google.com/app/apikey
    static let geminiAPIKey = "YOUR_GEMINI_API_KEY"
    
    // Get your Sonar Pro API key from: https://sonar.pro
    static let sonarAPIKey = "YOUR_SONAR_API_KEY"
    
    // Get your Unsplash access key from: https://unsplash.com/developers
    static let unsplashAccessKey = "YOUR_UNSPLASH_ACCESS_KEY"
    
    // Supabase Configuration
    // Get these from your Supabase project settings
    static let supabaseURL = "https://your-project.supabase.co"
    static let supabaseAnonKey = "your-anon-key"
    
    // API Endpoints
    static let geminiAPIEndpoint = "https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent"
    static let sonarAPIEndpoint = "https://api.sonar.pro/v1/search"
    static let unsplashAPIEndpoint = "https://api.unsplash.com/search/photos"
}
