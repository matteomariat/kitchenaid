import SwiftUI

struct ShoppingListView: View {
    @EnvironmentObject var viewModel: ShoppingListViewModel
    @State private var showingCreateList = false
    
    var body: some View {
        NavigationView {
            Group {
                if viewModel.isLoading {
                    ProgressView("Chargement...")
                } else if viewModel.shoppingLists.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "cart")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("Aucune liste de courses")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Créez votre première liste")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                } else {
                    List {
                        ForEach(viewModel.shoppingLists) { list in
                            NavigationLink(destination: ShoppingListDetailView(list: list)
                                .environmentObject(viewModel)) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(list.name)
                                        .font(.headline)
                                    Text("\(list.items.count) articles")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                let list = viewModel.shoppingLists[index]
                                Task {
                                    await viewModel.deleteShoppingList(list)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Listes de Courses")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingCreateList = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreateList) {
                CreateShoppingListView()
                    .environmentObject(viewModel)
            }
            .refreshable {
                await viewModel.loadShoppingLists()
            }
        }
    }
}

struct ShoppingListDetailView: View {
    let list: ShoppingList
    @EnvironmentObject var viewModel: ShoppingListViewModel
    @State private var updatedList: ShoppingList
    
    init(list: ShoppingList) {
        self.list = list
        _updatedList = State(initialValue: list)
    }
    
    var body: some View {
        List {
            ForEach(updatedList.items) { item in
                HStack {
                    Button(action: {
                        toggleItem(item)
                    }) {
                        Image(systemName: item.isChecked ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(item.isChecked ? .green : .gray)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.name)
                            .strikethrough(item.isChecked)
                        if let unit = item.unit {
                            Text("\(item.quantity) \(unit)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle(updatedList.name)
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: updatedList.items) { _ in
            Task {
                await viewModel.updateShoppingList(updatedList)
            }
        }
    }
    
    private func toggleItem(_ item: ShoppingListItem) {
        if let index = updatedList.items.firstIndex(where: { $0.id == item.id }) {
            updatedList.items[index].isChecked.toggle()
        }
    }
}

struct CreateShoppingListView: View {
    @EnvironmentObject var viewModel: ShoppingListViewModel
    @Environment(\.dismiss) var dismiss
    @State private var listName = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    TextField("Nom de la liste", text: $listName)
                }
            }
            .navigationTitle("Nouvelle liste")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Annuler") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Créer") {
                        createList()
                    }
                    .disabled(listName.isEmpty)
                }
            }
        }
    }
    
    private func createList() {
        Task {
            await viewModel.createShoppingList(name: listName)
            dismiss()
        }
    }
}
