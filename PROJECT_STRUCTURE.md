# Structure du Projet KitchenAid

## Vue d'ensemble

L'application KitchenAid est organisée selon une architecture MVVM avec pattern Repository pour une séparation claire des responsabilités.

## Organisation des Fichiers

```
KitchenAid/
│
├── KitchenAidApp.swift              # Point d'entrée de l'application
├── ContentView.swift                # Vue principale avec navigation
│
├── Models/                          # Modèles de données
│   ├── Recipe.swift                 # Modèle de recette (SwiftData)
│   ├── Ingredient.swift             # Modèle d'ingrédient
│   ├── FridgeItem.swift             # Modèle d'item du frigo (SwiftData)
│   ├── ShoppingList.swift           # Modèle de liste de courses (SwiftData)
│   └── User.swift                   # Modèle utilisateur
│
├── Views/                           # Vues SwiftUI
│   ├── Chat/
│   │   ├── ChatView.swift           # Interface de chat principale
│   │   └── ChatMessageView.swift    # Composant de message de chat
│   │
│   ├── Recipe/
│   │   ├── RecipeListView.swift    # Liste des recettes
│   │   ├── RecipeCardView.swift     # Carte de recette
│   │   └── RecipeDetailView.swift   # Détail d'une recette
│   │
│   ├── Fridge/
│   │   ├── FridgeView.swift         # Vue principale du frigo
│   │   └── AddItemView.swift       # Formulaire d'ajout d'ingrédient
│   │
│   ├── Shopping/
│   │   └── ShoppingListView.swift  # Gestion des listes de courses
│   │
│   └── Auth/
│       └── LoginView.swift          # Écran de connexion/inscription
│
├── ViewModels/                      # ViewModels MVVM
│   ├── ChatViewModel.swift          # Logique du chat
│   ├── RecipeViewModel.swift       # Logique des recettes
│   ├── FridgeViewModel.swift       # Logique du frigo
│   └── ShoppingListViewModel.swift # Logique des listes de courses
│
├── Services/                        # Services métier
│   ├── AIService.swift             # Service IA (Gemini + Sonar)
│   ├── SupabaseService.swift       # Client Supabase
│   ├── ImageService.swift          # Gestion des images
│   ├── LocalStorageService.swift   # Cache local SwiftData
│   └── AuthenticationManager.swift # Gestion de l'authentification
│
├── Repositories/                    # Pattern Repository
│   ├── RecipeRepository.swift      # Repository des recettes
│   ├── FridgeRepository.swift      # Repository du frigo
│   └── ShoppingListRepository.swift # Repository des listes
│
├── Utils/                           # Utilitaires
│   ├── Constants.swift             # Constantes et configuration
│   ├── Constants.example.swift     # Exemple de configuration
│   └── Extensions/
│       ├── DateExtensions.swift    # Extensions pour Date
│       ├── StringExtensions.swift  # Extensions pour String
│       ├── ViewExtensions.swift    # Extensions pour View
│       └── AnimationExtensions.swift # Extensions d'animation
│
├── fr.lproj/                        # Localisation française
│   └── Localizable.strings         # Chaînes localisées
│
├── README.md                        # Documentation principale
├── SUPABASE_SETUP.md               # Guide de configuration Supabase
├── PROJECT_STRUCTURE.md             # Ce fichier
└── .gitignore                      # Fichiers ignorés par Git
```

## Flux de Données

### Architecture MVVM

```
View (SwiftUI)
    ↓
ViewModel (@Published properties)
    ↓
Repository (abstraction)
    ↓
Service (Supabase / Local Storage)
    ↓
Data Source (Supabase / SwiftData)
```

### Exemple: Création d'une Recette

1. **View** : `ChatView` - L'utilisateur envoie un message
2. **ViewModel** : `ChatViewModel.sendMessage()` - Traite la demande
3. **Service** : `AIService.generateRecipe()` - Génère la recette via IA
4. **Repository** : `RecipeRepository.saveRecipe()` - Sauvegarde
5. **Service** : `SupabaseService` + `LocalStorageService` - Persiste les données
6. **View** : Mise à jour automatique via `@Published` properties

## Gestion des Données

### Modèles SwiftData

- `Recipe` : Recettes utilisateur
- `FridgeItem` : Ingrédients dans le frigo
- `ShoppingList` : Listes de courses

Ces modèles sont persistés localement avec SwiftData et synchronisés avec Supabase.

### Synchronisation

1. **Écriture** : Toujours en local d'abord, puis sync vers Supabase
2. **Lecture** : Tentative Supabase, fallback sur local si échec
3. **Sync** : Méthode `sync*()` dans chaque repository pour synchroniser les données non synchronisées

## Services Clés

### AIService

- Support de Gemini et Sonar Pro
- Parsing intelligent des réponses en structures Recipe
- Détection d'ingrédients dans le chat
- Suggestions de substitutions

### SupabaseService

- Authentification (email/password)
- CRUD operations pour toutes les entités
- Upload d'images vers Storage
- Gestion des erreurs réseau

### ImageService

- Recherche d'images via Unsplash
- Upload vers Supabase Storage
- Cache local des images

## Navigation

L'application utilise une `TabView` avec 4 onglets principaux :

1. **Chat** : Génération et modification de recettes
2. **Recettes** : Liste et détails des recettes sauvegardées
3. **Frigo** : Gestion des ingrédients disponibles
4. **Courses** : Listes de courses

## Localisation

Toutes les chaînes sont localisées en français via `Localizable.strings`. L'application est configurée pour le français par défaut.

## Sécurité

- Authentification via Supabase
- Row Level Security (RLS) sur toutes les tables
- Clés API à configurer dans `Constants.swift` (devrait être dans Keychain en production)
- Validation côté client et serveur

## Prochaines Étapes

Pour démarrer le développement :

1. Configurer les clés API dans `Utils/Constants.swift`
2. Configurer Supabase (voir `SUPABASE_SETUP.md`)
3. Ouvrir le projet dans Xcode
4. Installer les dépendances Swift Package Manager
5. Compiler et tester
