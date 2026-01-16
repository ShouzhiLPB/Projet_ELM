# Guide du projet TcTurtle - Pour les utilisateurs

> Ceci est un document d'instructions détaillé pour les utilisateurs, expliquant en langage simple ce que fait le projet et comment procéder étape par étape.

---

## 🎯 Qu'est-ce que le projet ?

Imaginez que vous avez une **"tortue" virtuelle** (comme une vraie tortue), qui :
- Peut se déplacer sur un plan
- Traîne un stylo derrière elle, peut dessiner une trajectoire
- Peut tourner (à gauche, à droite)
- Peut répéter certaines actions

**Le projet TcTurtle** consiste à créer une application Web qui permet aux utilisateurs de :
1. **Saisir des instructions** : Utiliser un langage spécial (le langage TcTurtle) pour dire à la "tortue" comment se déplacer
2. **Parser les instructions** : Le programme comprend ces instructions
3. **Dessiner** : Afficher sur la page web les graphiques dessinés par la "tortue"

---

## 📝 Qu'est-ce que le langage TcTurtle ?

TcTurtle est un langage de dessin simple, avec seulement 4 types d'instructions :

### Instruction 1 : Forward (Avancer)

**`Forward x`** - Fait avancer la tortue de `x` unités

**Exemples** :
- `Forward 100` - Avancer de 100 unités (en dessinant une ligne)

### Instruction 2 : Left (Tourner à gauche)

**`Left x`** - Fait tourner la tortue de `x` degrés vers la gauche

**Exemples** :
- `Left 90` - Tourner de 90 degrés vers la gauche (angle droit)

### Instruction 3 : Right (Tourner à droite)

**`Right x`** - Fait tourner la tortue de `x` degrés vers la droite

**Exemples** :
- `Right 90` - Tourner de 90 degrés vers la droite

### Instruction 4 : Repeat (Répéter)

**`Repeat x [liste d'instructions]`** - Répète l'exécution de la liste d'instructions `x` fois

**Exemples** :
- `Repeat 4 [Forward 50, Left 90]` - Répéter 4 fois : avancer de 50, tourner à gauche de 90 degrés (dessiner un carré)

### Format de programme complet

Le programme doit être enveloppé dans des crochets `[]`, toutes les instructions séparées par des virgules, écrites sur une ligne :

**Exemple 1 : Dessiner un cercle**
```
[Repeat 360 [ Right 1, Forward 1]]
```
Explication : Répéter 360 fois (un cercle complet), chaque fois tourner à droite de 1 degré, avancer de 1 unité.

**Exemple 2 : Dessiner un carré et une ligne**
```
[Forward 100, Repeat 4 [Forward 50, Left 90], Forward 100]
```
Explication :
1. Avancer de 100
2. Répéter 4 fois (dessiner un carré) : avancer de 50, tourner à gauche de 90 degrés
3. Avancer à nouveau de 100

**Exemple 3 : Dessiner une fleur**
```
[Repeat 36 [Right 10, Repeat 8 [Forward 25, Left 45]]]
```
Explication : Répéter 36 fois (dessiner 36 pétales), chaque fois tourner à droite de 10 degrés, chaque pétale répète 8 petits segments.

---

## 🏗️ Que fait le projet ? (3 parties principales)

### Partie 1 : Parser (Analyseur)

**Tâche** : Convertir la chaîne saisie par l'utilisateur (par exemple `"[Forward 100, Left 90]"`) en structure de données que le programme peut comprendre.

**Analogie** : Comme un traducteur, traduire le langage humain (chaîne) en langage informatique (structure de données).

**Entrée** : Chaîne
```
"[Forward 100, Repeat 4 [Left 90, Forward 50]]"
```

**Sortie** : Structure de données (type Elm)
```elm
Program [Forward 100, Repeat 4 [Left 90, Forward 50]]
```

**Processus de traitement** :
1. Identifier le `[` de début
2. Identifier le type d'instruction (Forward, Left, Right, Repeat)
3. Extraire les paramètres (nombres)
4. Si c'est Repeat, parser également la liste d'instructions interne
5. Identifier le séparateur (virgule)
6. Identifier le `]` de fin

**Que faire si l'entrée est incorrecte ?**
- Retourner des informations d'erreur, indiquer à l'utilisateur où est l'erreur
- Par exemple : crochets manquants, erreur d'orthographe dans l'instruction, paramètre n'est pas un nombre, etc.

---

### Partie 2 : Module de dessin (Draw)

**Tâche** : Convertir la structure de données parsée en graphique SVG (image affichable sur une page web).

**Analogie** : Comme un peintre, selon la liste d'instructions, dessiner des graphiques sur la toile.

**Entrée** : Structure de données (programme parsé)
```elm
Program [Forward 100, Left 90, Forward 100]
```

**Sortie** : Élément SVG (graphique affichable sur une page web)
```svg
<svg>...</svg>
```

**Processus de traitement** :
1. Initialiser l'état de la tortue :
   - Position : (0, 0) ou (point central)
   - Direction : 0 degré (vers le haut)
   - Stylo : abaissé (dessiner des lignes)
2. Exécuter chaque instruction :
   - **Forward x** :
     - Calculer la nouvelle position (avancer de x unités dans la direction actuelle)
     - Dessiner une ligne de l'ancienne position à la nouvelle position
     - Mettre à jour la position
   - **Left x** : Mettre à jour la direction (direction actuelle + x degrés)
   - **Right x** : Mettre à jour la direction (direction actuelle - x degrés)
   - **Repeat x [liste d'instructions]** :
     - Répéter x fois, chaque fois exécuter la liste d'instructions
3. Générer le SVG :
   - Combiner tous les segments en un graphique SVG
   - Définir un système de coordonnées et des dimensions appropriés

**Système de coordonnées** :
- Le centre de l'écran est l'origine (0, 0)
- Vers le haut est 0 degré, vers la droite est 90 degrés, vers le bas est 180 degrés, vers la gauche est 270 degrés
- Ou : vers le haut est 90 degrés, vers la droite est 0 degré (selon votre conception)

---

### Partie 3 : Programme principal (Main)

**Tâche** : Combiner les deux premières parties pour créer une application Web complète.

**Analogie** : Comme un réalisateur, coordonner les différents modules, créer une expérience utilisateur complète.

**Fonctionnalités** :
1. **Interface** :
   - Une zone de saisie pour que l'utilisateur entre le code TcTurtle
   - Un bouton "Exécuter" ou "Dessiner"
   - Une zone d'affichage des graphiques
2. **Flux d'interaction** :
   - L'utilisateur saisit le code
   - Clique sur le bouton
   - Le programme parse le code (Partie 1)
   - Le programme dessine le graphique (Partie 2)
   - Affiche le graphique sur l'interface
3. **Gestion des erreurs** :
   - Si le parsing échoue, afficher les informations d'erreur
   - Si le parsing réussit, afficher le graphique

**Utilisation de l'architecture Elm** :
- **Model** : Stocker le code saisi actuellement, le résultat du parsing, les informations d'erreur, etc.
- **Update** : Traiter les actions de l'utilisateur (saisir le code, cliquer sur le bouton)
- **View** : Afficher l'interface (zone de saisie, bouton, zone de graphique)

---

## 📋 Étapes de développement (étape par étape)

### Étape 1 : Concevoir la structure de données

**Objectif** : Concevoir comment représenter un programme TcTurtle

**Réflexion** :
- Qu'est-ce qu'un programme ? (C'est une liste d'instructions)
- Qu'est-ce qu'une instruction ? (L'une de Forward, Left, Right, Repeat)
- De quoi a besoin l'instruction Forward ? (Un nombre)
- De quoi a besoin l'instruction Repeat ? (Un nombre + une liste d'instructions)

**Résultat** : Définir les types Elm
```elm
type Instruction = Forward Int | Left Int | Right Int | Repeat Int (List Instruction)
type alias Program = List Instruction
```

---

### Étape 2 : Implémenter le parser

**Objectif** : Pouvoir parser les chaînes de code TcTurtle

**Étapes** :
1. Apprendre le package Parser d'Elm
2. Écrire une fonction pour parser un nombre unique
3. Écrire une fonction pour parser Forward
4. Écrire une fonction pour parser Left
5. Écrire une fonction pour parser Right
6. Écrire une fonction pour parser Repeat (la plus complexe, car nécessite un parsing récursif)
7. Écrire une fonction pour parser une liste d'instructions
8. Écrire une fonction pour parser un programme complet

**Tests** :
- Parser une instruction simple : `"Forward 100"` ✓
- Parser plusieurs instructions : `"[Forward 100, Left 90]"` ✓
- Parser Repeat : `"[Repeat 4 [Forward 50, Left 90]]"` ✓
- Parser Repeat imbriqué : `"[Repeat 2 [Repeat 2 [Forward 10]]]"` ✓
- Parser une entrée incorrecte : Afficher les informations d'erreur ✓

---

### Étape 3 : Implémenter le module de dessin

**Objectif** : Pouvoir convertir le résultat du parsing en SVG

**Étapes** :
1. Définir l'état de la tortue (position, direction)
2. Implémenter la logique de dessin de Forward :
   - Calculer le point de départ et le point d'arrivée
   - Générer un segment SVG
3. Implémenter la logique de rotation Left/Right :
   - Mettre à jour l'angle de direction
4. Implémenter la logique de Repeat :
   - Répéter l'exécution de la liste d'instructions
5. Implémenter le dessin du programme complet :
   - Exécuter toutes les instructions dans l'ordre
   - Collecter tous les segments
   - Les combiner en SVG

**Tests** :
- Dessiner une ligne : `[Forward 100]` ✓
- Dessiner un carré : `[Repeat 4 [Forward 50, Left 90]]` ✓
- Dessiner un cercle : `[Repeat 360 [Right 1, Forward 1]]` ✓
- Dessiner des graphiques complexes : Repeat imbriqués à plusieurs niveaux ✓

---

### Étape 4 : Implémenter le programme principal

**Objectif** : Créer une application Web complète

**Étapes** :
1. Concevoir le type Model :
   - Code saisi par l'utilisateur
   - Résultat du parsing (succès ou échec)
   - Graphique (SVG)
2. Implémenter la fonction init : Initialiser le Model
3. Définir le type Msg :
   - L'utilisateur saisit le code
   - Clique sur le bouton "Exécuter"
4. Implémenter la fonction update :
   - Traiter la saisie : Mettre à jour le code
   - Traiter l'exécution : Appeler le parser, si succès appeler le module de dessin
5. Implémenter la fonction view :
   - Afficher la zone de saisie
   - Afficher le bouton
   - Afficher le graphique ou les informations d'erreur

**Tests** :
- Saisir le code, cliquer sur le bouton, voir le graphique ✓
- Saisir un code incorrect, voir les informations d'erreur ✓
- Interface belle et facile à utiliser ✓

---

### Étape 5 : Optimisation et amélioration

**Objectif** : Rendre l'application plus facile à utiliser et plus belle

**Améliorations possibles** :
1. Meilleurs messages d'erreur (indiquer la position de l'erreur)
2. Exemples prédéfinis (cliquer sur un bouton pour charger un exemple de code)
3. Ajuster la taille et la position du graphique (adaptatif)
4. Ajouter des options de couleur et d'épaisseur de ligne
5. Ajouter une animation (afficher progressivement le processus de dessin)

---

## 🎓 Points d'apprentissage

### 1. Pensée récursive

**L'instruction Repeat est récursive** :
- Repeat peut contenir d'autres Repeat à l'intérieur
- Le parsing et le dessin nécessitent tous deux un traitement récursif

**Analogie** : Comme des poupées russes, une dans l'autre.

### 2. Gestion d'état

**Le dessin nécessite de suivre l'état** :
- Coordonnées actuelles
- Direction actuelle
- Chaque instruction change l'état

**Analogie** : Comme une vraie tortue, chaque pas change sa position et son orientation.

### 3. Gestion des erreurs

**Le parsing peut échouer** :
- Erreur de syntaxe
- Erreur d'orthographe
- Crochets manquants

**Il faut gérer les erreurs élégamment**, donner des messages conviviaux à l'utilisateur.

### 4. Conception modulaire

**Diviser en 3 modules** :
- Parser : Seulement responsable du parsing
- Draw : Seulement responsable du dessin
- Main : Seulement responsable de la coordination

**Avantages** :
- Chaque module a des responsabilités claires
- Peut être testé séparément
- Peut être modifié indépendamment

---

## 🚀 Commencer le développement

Maintenant vous comprenez l'ensemble du projet. Ensuite, consultez `Specification-Technique.md`, qui contient les spécifications techniques détaillées, y compris :
- Le contenu spécifique de chaque fichier
- La définition détaillée de chaque fonction
- Les exigences des tests unitaires

**Rappelez-vous** : Comprendre d'abord, puis agir. Si une partie n'est pas comprise, revenez ici pour relire !

---

**Bonne chance dans votre développement !** 🎉
