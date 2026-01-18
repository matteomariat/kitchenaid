# Guide de Configuration Supabase

Ce document détaille la configuration complète de Supabase pour l'application KitchenAid.

## 1. Création du Projet

1. Allez sur [supabase.com](https://supabase.com)
2. Créez un nouveau projet
3. Notez l'URL du projet et la clé anonyme (anon key)

## 2. Configuration de la Base de Données

Exécutez le script SQL suivant dans l'éditeur SQL de Supabase :

```sql
-- Extension pour générer des UUIDs
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Table des recettes
CREATE TABLE IF NOT EXISTS recipes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  description TEXT,
  ingredients JSONB NOT NULL DEFAULT '[]',
  steps JSONB NOT NULL DEFAULT '[]',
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
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE
);

-- Table des ingrédients du frigo
CREATE TABLE IF NOT EXISTS fridge_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  quantity TEXT NOT NULL,
  expiry_date TIMESTAMPTZ,
  category TEXT NOT NULL,
  added_at TIMESTAMPTZ DEFAULT NOW(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE
);

-- Table des listes de courses
CREATE TABLE IF NOT EXISTS shopping_lists (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  items JSONB NOT NULL DEFAULT '[]',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE
);

-- Index pour améliorer les performances
CREATE INDEX IF NOT EXISTS idx_recipes_user_id ON recipes(user_id);
CREATE INDEX IF NOT EXISTS idx_fridge_items_user_id ON fridge_items(user_id);
CREATE INDEX IF NOT EXISTS idx_shopping_lists_user_id ON shopping_lists(user_id);
CREATE INDEX IF NOT EXISTS idx_recipes_created_at ON recipes(created_at DESC);
```

## 3. Configuration Row Level Security (RLS)

```sql
-- Activer RLS sur toutes les tables
ALTER TABLE recipes ENABLE ROW LEVEL SECURITY;
ALTER TABLE fridge_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE shopping_lists ENABLE ROW LEVEL SECURITY;

-- Politiques pour recipes
CREATE POLICY "Users can view own recipes"
  ON recipes FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own recipes"
  ON recipes FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own recipes"
  ON recipes FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own recipes"
  ON recipes FOR DELETE
  USING (auth.uid() = user_id);

-- Politiques pour fridge_items
CREATE POLICY "Users can view own fridge items"
  ON fridge_items FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own fridge items"
  ON fridge_items FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own fridge items"
  ON fridge_items FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own fridge items"
  ON fridge_items FOR DELETE
  USING (auth.uid() = user_id);

-- Politiques pour shopping_lists
CREATE POLICY "Users can view own shopping lists"
  ON shopping_lists FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own shopping lists"
  ON shopping_lists FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own shopping lists"
  ON shopping_lists FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own shopping lists"
  ON shopping_lists FOR DELETE
  USING (auth.uid() = user_id);
```

## 4. Configuration du Storage

1. Allez dans **Storage** dans le menu Supabase
2. Créez un nouveau bucket nommé `recipe-images`
3. Configurez les politiques :

```sql
-- Politique pour l'upload (utilisateurs authentifiés uniquement)
CREATE POLICY "Users can upload own images"
ON storage.objects FOR INSERT
WITH CHECK (
  bucket_id = 'recipe-images' AND
  auth.uid()::text = (storage.foldername(name))[1]
);

-- Politique pour la lecture (publique)
CREATE POLICY "Public can view recipe images"
ON storage.objects FOR SELECT
USING (bucket_id = 'recipe-images');
```

## 5. Configuration de l'Authentification

1. Allez dans **Authentication** > **Settings**
2. Activez **Email** comme méthode d'authentification
3. (Optionnel) Configurez OAuth providers si souhaité

## 6. Variables d'Environnement

Ajoutez dans `Utils/Constants.swift` :

```swift
static let supabaseURL = "https://votre-projet.supabase.co"
static let supabaseAnonKey = "votre-clé-anonyme"
```

## 7. Test de la Configuration

1. Testez l'authentification dans l'app
2. Créez une recette et vérifiez qu'elle apparaît dans Supabase
3. Vérifiez que les politiques RLS fonctionnent (un utilisateur ne voit que ses données)

## Dépannage

### Erreur "relation does not exist"
- Vérifiez que toutes les tables ont été créées
- Vérifiez que vous êtes dans le bon schéma (public)

### Erreur "permission denied"
- Vérifiez que RLS est activé
- Vérifiez que les politiques sont correctement configurées
- Vérifiez que l'utilisateur est authentifié

### Erreur lors de l'upload d'images
- Vérifiez que le bucket existe
- Vérifiez les politiques de storage
- Vérifiez que le chemin correspond au format attendu
