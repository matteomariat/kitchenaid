import Foundation

enum AIProvider {
    case gemini
    case sonar
}

struct AIResponse {
    let content: String
    let detectedIngredients: [Ingredient]?
    let recipe: Recipe?
}

class AIService {
    static let shared = AIService()
    
    private init() {}
    
    // MARK: - Recipe Generation
    
    func generateRecipe(prompt: String, provider: AIProvider = .gemini, userId: UUID) async throws -> Recipe {
        let response = try await sendRequest(prompt: prompt, provider: provider)
        return try parseRecipeResponse(response, userId: userId)
    }
    
    // MARK: - Recipe Refinement
    
    func refineRecipe(originalRecipe: Recipe, refinementPrompt: String, provider: AIProvider = .gemini) async throws -> Recipe {
        let prompt = """
        Voici une recette existante:
        Titre: \(originalRecipe.title)
        Ingrédients: \(originalRecipe.ingredients.map { "\($0.quantity) \($0.unit ?? "") \($0.name)" }.joined(separator: ", "))
        Étapes: \(originalRecipe.steps.map { "\($0.stepNumber). \($0.instruction)" }.joined(separator: "\n"))
        
        Demande de modification: \(refinementPrompt)
        
        Génère une nouvelle version de cette recette en JSON avec la même structure.
        """
        
        let response = try await sendRequest(prompt: prompt, provider: provider)
        return try parseRecipeResponse(response, userId: originalRecipe.userId)
    }
    
    // MARK: - Ingredient Detection
    
    func detectIngredients(in message: String) async throws -> [Ingredient] {
        let prompt = """
        Analyse ce message et identifie tous les ingrédients mentionnés.
        Message: "\(message)"
        
        Retourne uniquement une liste JSON d'ingrédients avec: name, quantity, unit (optionnel), category (optionnel).
        Si la quantité n'est pas mentionnée, utilise "1" comme valeur par défaut.
        """
        
        let response = try await sendRequest(prompt: prompt, provider: .gemini)
        return try parseIngredientsResponse(response)
    }
    
    // MARK: - Shopping Suggestions
    
    func suggestShoppingItems(for recipe: Recipe, currentFridge: [FridgeItem]) async throws -> [ShoppingListItem] {
        let fridgeItems = currentFridge.map { $0.name.lowercased() }
        let missingIngredients = recipe.ingredients.filter { ingredient in
            !fridgeItems.contains(where: { $0.contains(ingredient.name.lowercased()) })
        }
        
        let prompt = """
        Pour cette recette, génère une liste de courses optimisée.
        Recette: \(recipe.title)
        Ingrédients nécessaires: \(recipe.ingredients.map { "\($0.quantity) \($0.unit ?? "") \($0.name)" }.joined(separator: ", "))
        Déjà dans le frigo: \(fridgeItems.joined(separator: ", "))
        
        Retourne une liste JSON d'items à acheter avec: name, quantity, unit.
        """
        
        let response = try await sendRequest(prompt: prompt, provider: .gemini)
        return try parseShoppingListResponse(response)
    }
    
    // MARK: - Substitution Suggestions
    
    func suggestSubstitutions(for ingredient: Ingredient, availableItems: [FridgeItem]) async throws -> [String] {
        let availableNames = availableItems.map { $0.name }
        
        let prompt = """
        L'utilisateur a besoin de: \(ingredient.name)
        Il a disponible: \(availableNames.joined(separator: ", "))
        
        Suggère 3-5 substituts possibles. Retourne uniquement une liste JSON de noms d'ingrédients.
        """
        
        let response = try await sendRequest(prompt: prompt, provider: .gemini)
        return try parseSubstitutionsResponse(response)
    }
    
    // MARK: - Private Methods
    
    private func sendRequest(prompt: String, provider: AIProvider) async throws -> String {
        switch provider {
        case .gemini:
            return try await sendGeminiRequest(prompt: prompt)
        case .sonar:
            return try await sendSonarRequest(prompt: prompt)
        }
    }
    
    private func sendGeminiRequest(prompt: String) async throws -> String {
        guard let url = URL(string: "\(Constants.geminiAPIEndpoint)?key=\(Constants.geminiAPIKey)") else {
            throw AIError.invalidURL
        }
        
        let requestBody: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": prompt]
                    ]
                ]
            ]
        ]
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw AIError.requestFailed
        }
        
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let candidates = json["candidates"] as? [[String: Any]],
              let firstCandidate = candidates.first,
              let content = firstCandidate["content"] as? [String: Any],
              let parts = content["parts"] as? [[String: Any]],
              let firstPart = parts.first,
              let text = firstPart["text"] as? String else {
            throw AIError.invalidResponse
        }
        
        return text
    }
    
    private func sendSonarRequest(prompt: String) async throws -> String {
        guard let url = URL(string: Constants.sonarAPIEndpoint) else {
            throw AIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(Constants.sonarAPIKey)", forHTTPHeaderField: "Authorization")
        
        let requestBody: [String: Any] = [
            "query": prompt,
            "max_results": 5
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw AIError.requestFailed
        }
        
        // Parse Sonar response (adjust based on actual API format)
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let results = json["results"] as? [[String: Any]],
              let firstResult = results.first,
              let content = firstResult["content"] as? String else {
            throw AIError.invalidResponse
        }
        
        return content
    }
    
    private func parseRecipeResponse(_ response: String, userId: UUID) throws -> Recipe {
        // Extract JSON from response (may be wrapped in markdown code blocks)
        var jsonString = response
        if let jsonRange = jsonString.range(of: "```json") {
            jsonString = String(jsonString[jsonRange.upperBound...])
        }
        if let endRange = jsonString.range(of: "```") {
            jsonString = String(jsonString[..<endRange.lowerBound])
        }
        
        guard let data = jsonString.data(using: .utf8),
              let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            // Fallback: try to parse as plain text and extract structured data
            return try parseRecipeFromText(response, userId: userId)
        }
        
        return try parseRecipeFromJSON(json, userId: userId)
    }
    
    private func parseRecipeFromJSON(_ json: [String: Any], userId: UUID) throws -> Recipe {
        guard let title = json["title"] as? String else {
            throw AIError.invalidResponse
        }
        
        let description = json["description"] as? String
        let prepTime = json["prepTime"] as? Int
        let cookTime = json["cookTime"] as? Int
        let servings = json["servings"] as? Int
        let difficultyStr = json["difficulty"] as? String
        let difficulty = difficultyStr.flatMap { Difficulty(rawValue: $0) }
        
        var ingredients: [Ingredient] = []
        if let ingredientsArray = json["ingredients"] as? [[String: Any]] {
            ingredients = try ingredientsArray.map { dict in
                Ingredient(
                    name: dict["name"] as? String ?? "",
                    quantity: dict["quantity"] as? String ?? "1",
                    unit: dict["unit"] as? String,
                    category: (dict["category"] as? String).flatMap { IngredientCategory(rawValue: $0) }
                )
            }
        }
        
        var steps: [RecipeStep] = []
        if let stepsArray = json["steps"] as? [[String: Any]] {
            steps = try stepsArray.enumerated().map { index, dict in
                RecipeStep(
                    stepNumber: index + 1,
                    instruction: dict["instruction"] as? String ?? dict["text"] as? String ?? ""
                )
            }
        }
        
        return Recipe(
            title: title,
            description: description,
            ingredients: ingredients,
            steps: steps,
            prepTime: prepTime,
            cookTime: cookTime,
            servings: servings,
            difficulty: difficulty,
            userId: userId
        )
    }
    
    private func parseRecipeFromText(_ text: String, userId: UUID) throws -> Recipe {
        // Simple text parsing fallback
        let lines = text.components(separatedBy: .newlines).filter { !$0.isEmpty }
        guard !lines.isEmpty else {
            throw AIError.invalidResponse
        }
        
        let title = lines.first ?? "Nouvelle Recette"
        var ingredients: [Ingredient] = []
        var steps: [RecipeStep] = []
        var currentSection: String?
        
        for line in lines.dropFirst() {
            let lowercased = line.lowercased()
            if lowercased.contains("ingrédient") || lowercased.contains("ingredient") {
                currentSection = "ingredients"
            } else if lowercased.contains("étape") || lowercased.contains("step") || lowercased.contains("instruction") {
                currentSection = "steps"
            } else if currentSection == "ingredients" && !line.isEmpty {
                // Parse ingredient line
                let parts = line.components(separatedBy: CharacterSet(charactersIn: "-•"))
                if let ingredientText = parts.last?.trimmingCharacters(in: .whitespaces) {
                    ingredients.append(Ingredient(name: ingredientText, quantity: "1"))
                }
            } else if currentSection == "steps" && !line.isEmpty {
                // Parse step line
                let stepText = line.trimmingCharacters(in: .whitespaces)
                if !stepText.isEmpty {
                    steps.append(RecipeStep(stepNumber: steps.count + 1, instruction: stepText))
                }
            }
        }
        
        return Recipe(
            title: title,
            ingredients: ingredients,
            steps: steps,
            userId: userId
        )
    }
    
    private func parseIngredientsResponse(_ response: String) throws -> [Ingredient] {
        var jsonString = response
        if let jsonRange = jsonString.range(of: "```json") {
            jsonString = String(jsonString[jsonRange.upperBound...])
        }
        if let endRange = jsonString.range(of: "```") {
            jsonString = String(jsonString[..<endRange.lowerBound])
        }
        
        guard let data = jsonString.data(using: .utf8),
              let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let ingredientsArray = json["ingredients"] as? [[String: Any]] else {
            return []
        }
        
        return try ingredientsArray.map { dict in
            Ingredient(
                name: dict["name"] as? String ?? "",
                quantity: dict["quantity"] as? String ?? "1",
                unit: dict["unit"] as? String,
                category: (dict["category"] as? String).flatMap { IngredientCategory(rawValue: $0) }
            )
        }
    }
    
    private func parseShoppingListResponse(_ response: String) throws -> [ShoppingListItem] {
        var jsonString = response
        if let jsonRange = jsonString.range(of: "```json") {
            jsonString = String(jsonString[jsonRange.upperBound...])
        }
        if let endRange = jsonString.range(of: "```") {
            jsonString = String(jsonString[..<endRange.lowerBound])
        }
        
        guard let data = jsonString.data(using: .utf8),
              let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let itemsArray = json["items"] as? [[String: Any]] else {
            return []
        }
        
        return try itemsArray.map { dict in
            ShoppingListItem(
                name: dict["name"] as? String ?? "",
                quantity: dict["quantity"] as? String ?? "1",
                unit: dict["unit"] as? String
            )
        }
    }
    
    private func parseSubstitutionsResponse(_ response: String) throws -> [String] {
        var jsonString = response
        if let jsonRange = jsonString.range(of: "```json") {
            jsonString = String(jsonString[jsonRange.upperBound...])
        }
        if let endRange = jsonString.range(of: "```") {
            jsonString = String(jsonString[..<endRange.lowerBound])
        }
        
        guard let data = jsonString.data(using: .utf8),
              let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let substitutions = json["substitutions"] as? [String] else {
            return []
        }
        
        return substitutions
    }
}

enum AIError: Error {
    case invalidURL
    case requestFailed
    case invalidResponse
    case parsingError
}
