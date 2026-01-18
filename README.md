# KitchenAid - Application iOS de Recettes avec IA

Application iOS moderne de gestion de recettes avec intelligence artificielle, gestion de frigo/pantry, et synchronisation cloud.

## Fonctionnalités

- 🤖 **Génération de recettes avec IA** : Utilise Gemini et Sonar Pro pour créer et affiner des recettes
- 💬 **Chat intelligent** : Interface de chat pour demander et modifier des recettes
- 🧊 **Gestion de frigo** : Suivez ce que vous avez dans votre frigo/pantry
- 🛒 **Listes de courses** : Génération automatique de listes basées sur vos recettes
- ⭐ **Notes et commentaires** : Notez et commentez vos recettes
- 📸 **Photos personnelles** : Ajoutez vos propres photos aux recettes
- 🔄 **Synchronisation cloud** : Sauvegarde automatique avec Supabase
- 🌐 **Fonctionnement offline** : Cache local avec SwiftData

## Configuration

### Prérequis

- Xcode 15.0+
- iOS 17.0+
- Swift 5.9+

### Installation

1. Clonez le repository
2. Ouvrez le projet dans Xcode
3. Installez les dépendances via Swift Package Manager :
   - Supabase Swift SDK

### Configuration des API

1. **Google Gemini API**
   - Obtenez une clé API depuis [Google AI Studio](https://makersuite.google.com/app/apikey)
   - Ajoutez-la dans `Utils/Constants.swift` : `geminiAPIKey`

2. **Sonar Pro Search API**
   - Obtenez une clé API depuis Sonar Pro
   - Ajoutez-la dans `Utils/Constants.swift` : `sonarAPIKey`

3. **Unsplash API** (pour les images par défaut)
   - Créez un compte sur [Unsplash Developers](https://unsplash.com/developers)
   - Ajoutez la clé dans `Utils/Constants.swift` : `unsplashAccessKey`

### Configuration Supabase

1. Créez un projet sur [Supabase](https://supabase.com)

2. Configurez les tables dans l'éditeur SQL :

```sql
-- Table des recettes
CREATE TABLE recipes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  description TEXT,
  ingredients JSONB NOT NULL,
  steps JSONB NOT NULL,
  prep_time INTEGER,
  cook_time INTEGER,
  servings INTEGER,
  difficulty TEXT,
  image_url TEXT,
  custom_images JSONB DEFAULT '[]',
  rating DOUBLE PRECISION,
  comments JSONB DEFAULT '[]',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  user_id UUID NOT NULL REFERENCES auth.users(id)
);

-- Table des ingrédients du frigo
CREATE TABLE fridge_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  quantity TEXT NOT NULL,
  expiry_date TIMESTAMPTZ,
  category TEXT NOT NULL,
  added_at TIMESTAMPTZ DEFAULT NOW(),
  user_id UUID NOT NULL REFERENCES auth.users(id)
);

-- Table des listes de courses
CREATE TABLE shopping_lists (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  items JSONB NOT NULL DEFAULT '[]',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  user_id UUID NOT NULL REFERENCES auth.users(id)
);

-- Politiques RLS (Row Level Security)
ALTER TABLE recipes ENABLE ROW LEVEL SECURITY;
ALTER TABLE fridge_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE shopping_lists ENABLE ROW LEVEL SECURITY;

-- Les utilisateurs ne peuvent voir que leurs propres données
CREATE POLICY "Users can view own recipes" ON recipes
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own recipes" ON recipes
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own recipes" ON recipes
  FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own recipes" ON recipes
  FOR DELETE USING (auth.uid() = user_id);

-- Mêmes politiques pour fridge_items
CREATE POLICY "Users can manage own fridge items" ON fridge_items
  FOR ALL USING (auth.uid() = user_id);

-- Mêmes politiques pour shopping_lists
CREATE POLICY "Users can manage own shopping lists" ON shopping_lists
  FOR ALL USING (auth.uid() = user_id);
```

3. Créez un bucket de stockage pour les images :

```sql
-- Dans l'interface Supabase Storage
-- Créez un bucket nommé "recipe-images"
-- Activez les politiques publiques pour la lecture
```

4. Ajoutez les credentials Supabase dans `Utils/Constants.swift` :
   - `supabaseURL` : URL de votre projet
   - `supabaseAnonKey` : Clé anonyme publique

## Structure du Projet

```
KitchenAid/
├── KitchenAidApp.swift          # Point d'entrée
├── Models/                       # Modèles de données
├── Views/                        # Vues SwiftUI
│   ├── Chat/
│   ├── Recipe/
│   ├── Fridge/
│   ├── Shopping/
│   └── Auth/
├── ViewModels/                   # ViewModels MVVM
├── Services/                     # Services métier
├── Repositories/                 # Pattern Repository
└── Utils/                        # Utilitaires
```

## Architecture

- **MVVM** : Séparation claire entre la vue et la logique métier
- **Repository Pattern** : Abstraction de la couche de données
- **SwiftData** : Cache local pour le fonctionnement offline
- **Supabase** : Backend as a Service pour l'authentification et la synchronisation

## Localisation

L'application est entièrement localisée en français. Les chaînes de caractères sont définies dans `fr.lproj/Localizable.strings`.

## Sécurité

- Les clés API doivent être stockées de manière sécurisée (Keychain) en production
- L'authentification est gérée par Supabase avec Row Level Security
- Les données utilisateur sont isolées via les politiques RLS

## Développement

### Ajouter une nouvelle fonctionnalité

1. Créez le modèle dans `Models/`
2. Ajoutez le repository dans `Repositories/`
3. Créez le ViewModel dans `ViewModels/`
4. Implémentez la vue dans `Views/`

### Tests

Les tests unitaires et d'intégration peuvent être ajoutés dans le dossier `Tests/`.

## Licence

Ce projet est sous licence MIT.
