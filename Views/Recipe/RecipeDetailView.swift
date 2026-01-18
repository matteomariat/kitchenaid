import SwiftUI
import PhotosUI

struct RecipeDetailView: View {
    let recipe: Recipe
    @EnvironmentObject var viewModel: RecipeViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var showingRatingSheet = false
    @State private var showingCommentSheet = false
    @State private var showingImagePicker = false
    @State private var selectedImage: UIImage?
    @State private var showingTwistSheet = false
    @State private var twistPrompt = ""
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Image
                if let imageURL = recipe.imageURL {
                    AsyncImage(url: URL(string: imageURL)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                    }
                    .frame(height: 300)
                    .clipped()
                }
                
                VStack(alignment: .leading, spacing: 16) {
                    // Title and metadata
                    VStack(alignment: .leading, spacing: 8) {
                        Text(recipe.title)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        if let description = recipe.description {
                            Text(description)
                                .font(.body)
                                .foregroundColor(.secondary)
                        }
                        
                        HStack(spacing: 16) {
                            if let prepTime = recipe.prepTime {
                                Label("\(prepTime) min", systemImage: "clock")
                            }
                            if let cookTime = recipe.cookTime {
                                Label("\(cookTime) min", systemImage: "flame")
                            }
                            if let servings = recipe.servings {
                                Label("\(servings) portions", systemImage: "person.2")
                            }
                            if let difficulty = recipe.difficultyEnum {
                                Label(difficulty.rawValue.capitalized, systemImage: "chart.bar")
                            }
                        }
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    }
                    
                    Divider()
                    
                    // Rating
                    if let rating = recipe.rating {
                        HStack {
                            Text("Note:")
                            ForEach(1...5, id: \.self) { star in
                                Image(systemName: star <= Int(rating) ? "star.fill" : "star")
                                    .foregroundColor(.yellow)
                            }
                            Text(String(format: "%.1f", rating))
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    // Ingredients
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Ingrédients")
                            .font(.headline)
                        
                        ForEach(recipe.ingredients) { ingredient in
                            HStack {
                                Text("•")
                                Text("\(ingredient.quantity) \(ingredient.unit ?? "") \(ingredient.name)")
                                    .font(.body)
                            }
                        }
                    }
                    
                    Divider()
                    
                    // Steps
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Étapes")
                            .font(.headline)
                        
                        ForEach(recipe.steps.sorted(by: { $0.stepNumber < $1.stepNumber })) { step in
                            HStack(alignment: .top, spacing: 12) {
                                Text("\(step.stepNumber)")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(width: 30, height: 30)
                                    .background(Color.blue)
                                    .clipShape(Circle())
                                
                                Text(step.instruction)
                                    .font(.body)
                            }
                        }
                    }
                    
                    Divider()
                    
                    // Comments
                    if !recipe.comments.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Commentaires")
                                .font(.headline)
                            
                            ForEach(recipe.comments) { comment in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(comment.text)
                                    Text(comment.createdAt, style: .relative)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(8)
                            }
                        }
                    }
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: {
                        showingRatingSheet = true
                    }) {
                        Label("Noter", systemImage: "star")
                    }
                    
                    Button(action: {
                        showingCommentSheet = true
                    }) {
                        Label("Commenter", systemImage: "text.bubble")
                    }
                    
                    Button(action: {
                        showingImagePicker = true
                    }) {
                        Label("Ajouter photo", systemImage: "photo")
                    }
                    
                    Button(action: {
                        showingTwistSheet = true
                    }) {
                        Label("Modifier (Twist)", systemImage: "wand.and.stars")
                    }
                    
                    Button(action: {
                        shareRecipe()
                    }) {
                        Label("Partager", systemImage: "square.and.arrow.up")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingRatingSheet) {
            RatingSheet(recipe: recipe)
                .environmentObject(viewModel)
        }
        .sheet(isPresented: $showingCommentSheet) {
            CommentSheet(recipe: recipe)
                .environmentObject(viewModel)
        }
        .sheet(isPresented: $showingImagePicker) {
            ImagePicker(selectedImage: $selectedImage)
        }
        .sheet(isPresented: $showingTwistSheet) {
            TwistSheet(recipe: recipe, prompt: $twistPrompt)
                .environmentObject(viewModel)
        }
        .onChange(of: selectedImage) { newImage in
            if let image = newImage {
                Task {
                    await viewModel.addImage(to: recipe, image: image)
                }
            }
        }
    }
    
    private func shareRecipe() {
        let text = """
        \(recipe.title)
        
        \(recipe.description ?? "")
        
        Ingrédients:
        \(recipe.ingredients.map { "• \($0.quantity) \($0.unit ?? "") \($0.name)" }.joined(separator: "\n"))
        
        Étapes:
        \(recipe.steps.sorted(by: { $0.stepNumber < $1.stepNumber }).map { "\($0.stepNumber). \($0.instruction)" }.joined(separator: "\n"))
        """
        
        let activityVC = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootViewController = windowScene.windows.first?.rootViewController {
            rootViewController.present(activityVC, animated: true)
        }
    }
}

struct RatingSheet: View {
    let recipe: Recipe
    @EnvironmentObject var viewModel: RecipeViewModel
    @Environment(\.dismiss) var dismiss
    @State private var rating: Double = 0
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Text("Notez cette recette")
                    .font(.headline)
                
                HStack(spacing: 8) {
                    ForEach(1...5, id: \.self) { star in
                        Button(action: {
                            rating = Double(star)
                        }) {
                            Image(systemName: star <= Int(rating) ? "star.fill" : "star")
                                .font(.system(size: 40))
                                .foregroundColor(.yellow)
                        }
                    }
                }
                
                Button(action: {
                    Task {
                        await viewModel.rateRecipe(recipe, rating: rating)
                        dismiss()
                    }
                }) {
                    Text("Enregistrer")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
            }
            .padding()
            .navigationTitle("Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fermer") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct CommentSheet: View {
    let recipe: Recipe
    @EnvironmentObject var viewModel: RecipeViewModel
    @Environment(\.dismiss) var dismiss
    @State private var commentText = ""
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Ajouter un commentaire")
                    .font(.headline)
                
                TextEditor(text: $commentText)
                    .frame(height: 200)
                    .padding(8)
                    .overlay {
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color(.systemGray4), lineWidth: 1)
                    }
                
                Button(action: {
                    Task {
                        await viewModel.addComment(to: recipe, text: commentText)
                        dismiss()
                    }
                }) {
                    Text("Enregistrer")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(commentText.isEmpty ? Color.gray : Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .disabled(commentText.isEmpty)
            }
            .padding()
            .navigationTitle("Commentaire")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fermer") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct TwistSheet: View {
    let recipe: Recipe
    @Binding var prompt: String
    @EnvironmentObject var viewModel: RecipeViewModel
    @Environment(\.dismiss) var dismiss
    @StateObject private var chatViewModel = ChatViewModel()
    @State private var isLoading = false
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Comment voulez-vous modifier cette recette ?")
                    .font(.headline)
                
                TextEditor(text: $prompt)
                    .frame(height: 150)
                    .padding(8)
                    .overlay {
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color(.systemGray4), lineWidth: 1)
                    }
                
                if isLoading {
                    ProgressView("Modification en cours...")
                }
                
                Button(action: {
                    Task {
                        isLoading = true
                        chatViewModel.setUserId(recipe.userId)
                        await chatViewModel.sendMessage("Modifie cette recette: \(prompt)")
                        isLoading = false
                        dismiss()
                    }
                }) {
                    Text("Modifier")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(prompt.isEmpty ? Color.gray : Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .disabled(prompt.isEmpty || isLoading)
            }
            .padding()
            .navigationTitle("Modifier la recette")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fermer") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.dismiss) var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.selectedImage = image
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
