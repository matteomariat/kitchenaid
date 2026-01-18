import SwiftUI

struct FridgeView: View {
    @EnvironmentObject var viewModel: FridgeViewModel
    @State private var showingAddItem = false
    @State private var searchText = ""
    
    var filteredItems: [FridgeItem] {
        if searchText.isEmpty {
            return viewModel.fridgeItems
        }
        return viewModel.fridgeItems.filter { item in
            item.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var groupedItems: [IngredientCategory: [FridgeItem]] {
        Dictionary(grouping: filteredItems) { $0.categoryEnum }
    }
    
    var body: some View {
        NavigationView {
            Group {
                if viewModel.isLoading {
                    ProgressView("Chargement...")
                } else if filteredItems.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "refrigerator")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("Votre frigo est vide")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Ajoutez des ingrédients pour commencer")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                } else {
                    List {
                        ForEach(IngredientCategory.allCases, id: \.self) { category in
                            if let items = groupedItems[category], !items.isEmpty {
                                Section(header: Text(category.rawValue.capitalized)) {
                                    ForEach(items) { item in
                                        FridgeItemRow(item: item)
                                            .environmentObject(viewModel)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Mon Frigo")
            .searchable(text: $searchText, prompt: "Rechercher un ingrédient")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddItem = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddItem) {
                AddFridgeItemView()
                    .environmentObject(viewModel)
            }
            .refreshable {
                await viewModel.loadFridgeItems()
            }
        }
    }
}

struct FridgeItemRow: View {
    let item: FridgeItem
    @EnvironmentObject var viewModel: FridgeViewModel
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.headline)
                Text("\(item.quantity)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if let expiryDate = item.expiryDate {
                    Text("Expire: \(expiryDate.formatted(style: .short))")
                        .font(.caption2)
                        .foregroundColor(expiryDate < Date() ? .red : .secondary)
                }
            }
            
            Spacer()
            
            Button(action: {
                Task {
                    await viewModel.deleteFridgeItem(item)
                }
            }) {
                Image(systemName: "trash")
                    .foregroundColor(.red)
            }
        }
    }
}
