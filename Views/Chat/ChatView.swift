import SwiftUI

struct ChatView: View {
    @EnvironmentObject var viewModel: ChatViewModel
    @State private var messageText = ""
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Messages list
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.messages) { message in
                                ChatMessageView(message: message)
                                    .id(message.id)
                            }
                            
                            if viewModel.isLoading {
                                HStack {
                                    ProgressView()
                                    Text("Génération en cours...")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding()
                                .transition(.opacity)
                            }
                        }
                        .padding()
                    }
                    .onChange(of: viewModel.messages.count) { _ in
                        if let lastMessage = viewModel.messages.last {
                            withAnimation {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                }
                
                // Detected ingredients banner
                if !viewModel.detectedIngredients.isEmpty {
                    DetectedIngredientsBanner()
                        .environmentObject(viewModel)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                
                // Input area
                HStack(spacing: 12) {
                    TextField("Demandez une recette...", text: $messageText, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .focused($isTextFieldFocused)
                        .lineLimit(1...4)
                    
                    Button(action: {
                        sendMessage()
                    }) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(messageText.isEmpty ? .gray : .blue)
                    }
                    .disabled(messageText.isEmpty || viewModel.isLoading)
                }
                .padding()
                .background(Color(.systemBackground))
            }
            .navigationTitle("Chat")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if viewModel.currentRecipe != nil {
                        NavigationLink(destination: RecipeDetailView(recipe: viewModel.currentRecipe!)
                            .environmentObject(viewModel)) {
                            Text("Voir recette")
                        }
                    }
                }
            }
        }
    }
    
    private func sendMessage() {
        let text = messageText
        messageText = ""
        isTextFieldFocused = false
        
        Task {
            await viewModel.sendMessage(text)
        }
    }
}

struct DetectedIngredientsBanner: View {
    @EnvironmentObject var viewModel: ChatViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Ingrédients détectés:")
                .font(.caption)
                .fontWeight(.semibold)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(viewModel.detectedIngredients) { ingredient in
                        IngredientChip(ingredient: ingredient)
                    }
                }
            }
            
            Button(action: {
                Task {
                    try? await viewModel.addDetectedIngredientsToFridge()
                }
            }) {
                Text("Ajouter au frigo")
                    .font(.caption)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
        }
        .padding()
        .background(Color(.systemGray6))
    }
}

struct IngredientChip: View {
    let ingredient: Ingredient
    
    var body: some View {
        HStack(spacing: 4) {
            Text(ingredient.name)
                .font(.caption)
            if let unit = ingredient.unit {
                Text("(\(ingredient.quantity) \(unit))")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.blue.opacity(0.1))
        .foregroundColor(.blue)
        .cornerRadius(12)
    }
}
