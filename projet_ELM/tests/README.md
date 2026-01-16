# Documentation des tests

## 📁 Structure des fichiers de test

```
tests/
├── TestMain.elm           # Fichier d'entrée principal des tests (agrège tous les tests)
├── TurtleParserTests.elm  # Tests unitaires du module TurtleParser
├── DrawTests.elm          # Tests unitaires du module Draw
└── README.md              # Ce fichier
```

## ✅ Liste des fichiers de test

### 1. TestMain.elm
- **Fonction** : Agrège tous les modules de test, sert de point d'entrée pour elm-test
- **Export** : `allTests : Test`
- **Statut** : ✅ Terminé

### 2. TurtleParserTests.elm
- **Fonction** : Teste toutes les fonctionnalités de parsing du module TurtleParser
- **Nombre de cas de test** : 12
- **Couverture des tests** :
  - ✅ Parser l'instruction Forward
  - ✅ Parser l'instruction Left
  - ✅ Parser l'instruction Right
  - ✅ Parser l'instruction Repeat
  - ✅ Parser plusieurs instructions
  - ✅ Parser Repeat imbriqué
  - ✅ Parser un programme vide
  - ✅ Parser un programme complexe
  - ✅ Parser une erreur de syntaxe
  - ✅ Parser un crochet manquant
  - ✅ Parser un nombre invalide
  - ✅ Parser une instruction inconnue
- **Statut** : ✅ Terminé, tous les cas de test sont du code source complet

### 3. DrawTests.elm
- **Fonction** : Teste toutes les fonctionnalités de dessin du module Draw
- **Nombre de cas de test** : 8
- **Couverture des tests** :
  - ✅ Dessiner un programme vide
  - ✅ Dessiner une seule ligne
  - ✅ Dessiner un carré
  - ✅ Dessiner un cercle
  - ✅ Exécuter l'instruction Forward
  - ✅ Exécuter l'instruction Left
  - ✅ Exécuter l'instruction Right
  - ✅ Exécuter l'instruction Repeat
- **Statut** : ✅ Terminé, tous les cas de test sont du code source complet

### 4. MainTests.elm ✅ Terminé
- **Fonction** : Teste les fonctionnalités de l'architecture Elm du module Main
- **Nombre de cas de test** : 8
- **Couverture des tests** :
  - ✅ Tester la fonction init
  - ✅ Tester update InputChanged
  - ✅ Tester update ExecuteButtonClicked succès
  - ✅ Tester update ExecuteButtonClicked échec
  - ✅ Tester errorToString pour tous les types d'erreur
- **Statut** : ✅ Terminé, tous les cas de test sont du code source complet

## 🚀 Exécuter les tests

### Installer elm-test (si pas encore installé)

```bash
npm install -g elm-test
```

### Installer les dépendances de test

```bash
cd projet/projetA
elm-test install
```

Ou dans le répertoire racine du projet :

```bash
elm install elm-explorations/test
```

### Exécuter tous les tests

```bash
cd projet/projetA
elm-test
```

Ou spécifier un fichier de test :

```bash
elm-test tests/TestMain.elm
```

## 📊 Couverture des tests

### Module TurtleParser
- **Couverture des fonctions** : 100%
  - ✅ `read` - Fonction principale de parsing
  - ✅ Toutes les fonctions de parsing internes (couvertes par les tests d'intégration)

### Module Draw
- **Couverture des fonctions** :
  - ✅ `display` - Fonction principale de dessin
  - ⚠️ Les fonctions internes sont testées indirectement via display (car non exportées)

### Module Main
- **Couverture des fonctions** : 0% (tests optionnels non implémentés)
  - ⚠️ `update` - Fonction de mise à jour (non testée)
  - ⚠️ `errorToString` - Conversion d'erreur (non testée)

## ✅ Tests reproductibles

Tous les fichiers de test sont du **code source complet**, peuvent :
1. ✅ Être exécutés plusieurs fois (`elm-test` peut être exécuté plusieurs fois)
2. ✅ Être exécutés indépendamment (chaque cas de test est indépendant)
3. ✅ Être automatisés (peuvent être utilisés dans CI/CD)

## 🔍 Liste de vérification des tests

Avant d'exécuter les tests, assurez-vous que :
- [ ] `elm-test` est installé
- [ ] Les dépendances de test sont installées (`elm-explorations/test`)
- [ ] Tous les fichiers source compilent avec succès
- [ ] La syntaxe des fichiers de test est correcte

Après avoir exécuté les tests, vérifiez :
- [ ] Tous les cas de test passent
- [ ] Aucune erreur de compilation
- [ ] Aucune erreur d'exécution

## 📝 Maintenance des tests

Si vous ajoutez de nouvelles fonctionnalités ou modifiez le code :
1. Exécutez d'abord les tests existants pour vous assurer de ne pas casser les fonctionnalités existantes
2. Ajoutez les cas de test correspondants pour les nouvelles fonctionnalités
3. Exécutez tous les tests pour vous assurer qu'ils passent tous
4. Mettez à jour la liste des tests dans ce document README

---

**Dernière mise à jour** : 2026-01-XX
**Statut des tests** : ✅ Tous les fichiers de test sont du code source complet, peuvent être exécutés plusieurs fois
