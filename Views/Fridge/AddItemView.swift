import SwiftUI

struct AddFridgeItemView: View {
    @EnvironmentObject var viewModel: FridgeViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var name = ""
    @State private var quantity = "1"
    @State private var selectedCategory: IngredientCategory = .other
    @State private var expiryDate: Date?
    @State private var hasExpiryDate = false
    
    var body: some View {
        NavigationView {
            Form {
                Section("Informations") {
                    TextField("Nom de l'ingrédient", text: $name)
                    TextField("Quantité", text: $quantity)
                        .keyboardType(.decimalPad)
                    
                    Picker("Catégorie", selection: $selectedCategory) {
                        ForEach(IngredientCategory.allCases, id: \.self) { category in
                            Text(category.rawValue.capitalized).tag(category)
                        }
                    }
                }
                
                Section("Date d'expiration") {
                    Toggle("Ajouter une date d'expiration", isOn: $hasExpiryDate)
                    
                    if hasExpiryDate {
                        DatePicker("Date", selection: Binding(
                            get: { expiryDate ?? Date() },
                            set: { expiryDate = $0 }
                        ), displayedComponents: .date)
                    }
                }
            }
            .navigationTitle("Ajouter un ingrédient")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Annuler") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Ajouter") {
                        addItem()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
    
    private func addItem() {
        guard let userId = viewModel.currentUserId else { return }
        
        let item = FridgeItem(
            name: name,
            quantity: quantity,
            expiryDate: hasExpiryDate ? expiryDate : nil,
            category: selectedCategory,
            userId: userId
        )
        
        Task {
            await viewModel.addFridgeItem(item)
            dismiss()
        }
    }
}
