# Plan de développement du projet TcTurtle

## 📋 Initialisation du projet

- [x] Initialiser le projet Elm (elm init)
- [x] Installer les packages de dépendances (elm/parser, elm/svg)
- [x] Créer la structure de répertoires du projet
- [x] Créer le fichier de configuration `elm.json`

## 📦 Module 1 : TurtleParser.elm (Module de parsing) ✅ Terminé

### Définitions de types
- [x] Définir le type `Instruction` (Forward, Left, Right, Repeat)
- [x] Définir l'alias de type `TurtleProgram` (List Instruction)
- [x] Définir le type `ParseError` (SyntaxError, UnexpectedEnd, InvalidNumber, UnknownInstruction)

### Fonctions exportées
- [x] `read : String -> Result ParseError TurtleProgram` - Fonction principale de parsing

### Fonctions internes
- [x] `parseProgram : Parser TurtleProgram` - Parser un programme complet
- [x] `parseInstructionList : Parser (List Instruction)` - Parser une liste d'instructions
- [x] `parseInstructionListNonEmpty : Parser (List Instruction)` - Parser une liste d'instructions non vide
- [x] `parseInstruction : Parser Instruction` - Parser une instruction unique
- [x] `parseForward : Parser Instruction` - Parser l'instruction Forward
- [x] `parseLeft : Parser Instruction` - Parser l'instruction Left
- [x] `parseRight : Parser Instruction` - Parser l'instruction Right
- [x] `parseRepeat : Parser Instruction` - Parser l'instruction Repeat
- [x] `convertParserError : List DeadEnd -> ParseError` - Convertir les erreurs de parsing

## 🎨 Module 2 : Draw.elm (Module de dessin) ✅ Terminé

### Définitions de types
- [x] Définir l'alias de type `TurtleState` (x, y, angle)
- [x] Définir l'alias de type `Line` (x1, y1, x2, y2)
- [x] Définir l'alias de type `Bounds` (minX, minY, maxX, maxY)

### Fonctions exportées
- [x] `display : TurtleProgram -> Svg msg` - Fonction principale de dessin
- [x] `displayPartial : Int -> TurtleProgram -> Svg msg` - Fonction d'affichage partiel (pour l'animation)

### Fonctions internes
- [x] `executeProgram : TurtleProgram -> TurtleState -> ( List Line, TurtleState )` - Exécuter un programme
- [x] `executeInstruction : Instruction -> TurtleState -> ( List Line, TurtleState )` - Exécuter une instruction unique
- [x] `executeRepeat : Int -> List Instruction -> TurtleState -> ( List Line, TurtleState )` - Exécuter l'instruction Repeat
- [x] `flattenProgram : TurtleProgram -> List Instruction` - Déplier le programme en séquence d'étapes (pour l'animation)
- [x] `flattenInstruction : Instruction -> List Instruction` - Déplier une instruction unique
- [x] `executeSteps : List Instruction -> TurtleState -> ( List Line, TurtleState )` - Exécuter une séquence d'étapes
- [x] `calculateNewPosition : Float -> Float -> Float -> Float -> ( Float, Float )` - Calculer la nouvelle position
- [x] `calculateBounds : List Line -> Bounds` - Calculer les limites
- [x] `lineToSvg : Line -> Svg msg` - Convertir un segment en élément SVG

## 🏠 Module 3 : Main.elm (Module principal) ✅ Terminé

### Définitions de types
- [x] Définir l'alias de type `Model` (input, result, animationState, animationCounter)
- [x] Définir le type `ParseResult` (NotParsed, ParsedOk, ParsedError)
- [x] Définir le type `AnimationState` (NotAnimating, Animating, AnimationComplete)
- [x] Définir le type `Msg` (InputChanged, ExecuteButtonClicked, ClearButtonClicked, LoadExample, AnimateButtonClicked, AnimationTick, ResetAnimation)

### Fonctions
- [x] `main : Program () Model Msg` - Fonction d'entrée (modifiée en Browser.element)
- [x] `init : Model` - Fonction d'initialisation (inclut l'état d'animation)
- [x] `subscriptions : Model -> Sub Msg` - Fonction d'abonnement (pour l'animation)
- [x] `update : Msg -> Model -> ( Model, Cmd Msg )` - Fonction de mise à jour (type de retour mis à jour)
- [x] `view : Model -> Html Msg` - Fonction de vue (inclut les boutons d'animation et l'affichage)
- [x] `errorToString : ParseError -> String` - Conversion d'erreur en chaîne (version française)
- [x] `countSteps : TurtleProgram -> Int` - Calculer le nombre d'étapes du programme (pour l'animation)
- [x] `countInstructionSteps : Instruction -> Int` - Calculer le nombre d'étapes d'une instruction unique

## 📄 Autres fichiers

- [x] `index.html` - Fichier d'entrée HTML
- [x] `style.css` - Fichier de style CSS
- [x] `Main.js` - Fichier JavaScript compilé (généré par compilation)

## 🧪 Tests unitaires

### tests/TurtleParserTests.elm ✅ Terminé
- [x] `testParseForward` - Tester le parsing de l'instruction Forward : `"[Forward 100]"` → `Ok [Forward 100]`
- [x] `testParseLeft` - Tester le parsing de l'instruction Left : `"[Left 90]"` → `Ok [Left 90]`
- [x] `testParseRight` - Tester le parsing de l'instruction Right : `"[Right 45]"` → `Ok [Right 45]`
- [x] `testParseRepeat` - Tester le parsing de l'instruction Repeat : `"[Repeat 4 [Forward 50]]"` → `Ok [Repeat 4 [Forward 50]]`
- [x] `testParseMultipleInstructions` - Tester le parsing de plusieurs instructions : `"[Forward 100, Left 90]"` → `Ok [Forward 100, Left 90]`
- [x] `testParseNestedRepeat` - Tester le parsing de Repeat imbriqué : `"[Repeat 2 [Repeat 2 [Forward 10]]]"` → Résultat correct
- [x] `testParseEmpty` - Tester un programme vide : `"[]"` → `Ok []`
- [x] `testParseComplex` - Tester un programme complexe : `"[Forward 100, Repeat 4 [Forward 50, Left 90], Forward 100]"`
- [x] `testParseSyntaxError` - Tester le parsing d'erreur de syntaxe : `"[Forward"` → `Err ...`
- [x] `testParseMissingBracket` - Tester le parsing de crochet manquant : `"[Forward 100"` → `Err ...`
- [x] `testParseInvalidNumber` - Tester le parsing de nombre invalide : `"[Forward abc]"` → `Err ...`
- [x] `testParseUnknownInstruction` - Tester le parsing d'instruction inconnue : `"[Jump 100]"` → `Err ...`
- [x] `suite : Test` - Fonction d'agrégation de la suite de tests

### tests/DrawTests.elm ✅ Terminé
- [x] `testDisplayEmpty` - Tester le dessin d'un programme vide : `display []` retourne un SVG vide
- [x] `testDisplaySingleLine` - Tester le dessin d'une seule ligne : `display [Forward 100]` génère un segment
- [x] `testDisplaySquare` - Tester le dessin d'un carré : `display [Repeat 4 [Forward 50, Left 90]]` génère 4 segments
- [x] `testDisplayCircle` - Tester le dessin d'un cercle : `display [Repeat 360 [Right 1, Forward 1]]` génère 360 segments
- [x] `testExecuteForward` - Tester l'exécution de l'instruction Forward : `executeInstruction (Forward 100) initialState` génère un segment correct
- [x] `testExecuteLeft` - Tester l'exécution de l'instruction Left : l'angle est correctement mis à jour
- [x] `testExecuteRight` - Tester l'exécution de l'instruction Right : l'angle est correctement mis à jour
- [x] `testExecuteRepeat` - Tester l'exécution de l'instruction Repeat : la répétition est correcte
- [x] `testDisplayPartial` - Tester la fonction d'affichage partiel (pour l'animation) : `displayPartial n program`
- [x] `testFlattenProgram` - Tester la fonction de dépliage du programme : l'instruction Repeat est correctement dépliée
- [x] `initialState : TurtleState` - Constante d'état initial
- [x] `suite : Test` - Fonction d'agrégation de la suite de tests (10 cas de test)

### tests/MainTests.elm ✅ Terminé
- [x] `testInit` - Tester la fonction init : retourne le modèle initial correct (inclut l'état d'animation)
- [x] `testUpdateInputChanged` - Tester update InputChanged : met à jour le champ input, réinitialise result et l'état d'animation
- [x] `testUpdateExecuteButtonClickedSuccess` - Tester update ExecuteButtonClicked succès : parsing correct, définit result à ParsedOk
- [x] `testUpdateExecuteButtonClickedFailure` - Tester update ExecuteButtonClicked échec : parsing incorrect, définit result à ParsedError
- [x] `testAnimateButtonClicked` - Tester le clic sur le bouton d'animation : démarre l'animation
- [x] `testAnimationTick` - Tester l'incrémentation de l'animation : met à jour le compteur d'animation
- [x] `testResetAnimation` - Tester la réinitialisation de l'animation : réinitialise l'état d'animation
- [x] `testLoadExample` - Tester le chargement d'exemple : charge le code prédéfini
- [x] `testClearButtonClicked` - Tester le bouton d'effacement : efface tous les champs
- [x] `testErrorToStringSyntaxError` - Tester errorToString SyntaxError (version française)
- [x] `testErrorToStringUnexpectedEnd` - Tester errorToString UnexpectedEnd (version française)
- [x] `testErrorToStringInvalidNumber` - Tester errorToString InvalidNumber (version française)
- [x] `testErrorToStringUnknownInstruction` - Tester errorToString UnknownInstruction (version française)
- [x] `suite : Test` - Fonction d'agrégation de la suite de tests (13 cas de test)

### tests/TestMain.elm ✅ Terminé
- [x] `allTests : Test` - Fonction d'agrégation de tous les tests
- [x] Importer `TurtleParserTests`
- [x] Importer `DrawTests`
- [x] Importer `MainTests`
- [x] Agrégation de toutes les suites de tests (inclut MainTests)

## 🎬 Module 4 : Fonctionnalité d'animation ✅ Terminé

### Définitions de types
- [x] Ajouter le type `AnimationState` (NotAnimating, Animating, AnimationComplete)
- [x] Mettre à jour le type `Model`, ajouter `animationState : AnimationState`
- [x] Mettre à jour le type `Model`, ajouter `animationCounter : Int`

### Types de messages
- [x] Ajouter le message `AnimateButtonClicked`
- [x] Ajouter le message `AnimationTick`
- [x] Ajouter le message `ResetAnimation`
- [x] Ajouter le message `ClearButtonClicked`
- [x] Ajouter le message `LoadExample String`

### Fonctions Main.elm
- [x] Mettre à jour la fonction `main` : modifier en `Browser.element` pour supporter les abonnements
- [x] Ajouter `subscriptions : Model -> Sub Msg` - S'abonner aux événements de frame d'animation
- [x] Mettre à jour la fonction `init` : ajouter l'initialisation des champs liés à l'animation
- [x] Mettre à jour la fonction `update` : modifier le type de retour en `( Model, Cmd Msg )`
- [x] Mettre à jour la fonction `update` : traiter tous les nouveaux types de messages
- [x] Ajouter `countSteps : TurtleProgram -> Int` - Calculer le nombre d'étapes du programme
- [x] Ajouter `countInstructionSteps : Instruction -> Int` - Calculer le nombre d'étapes d'une instruction unique
- [x] Mettre à jour la fonction `view` : ajouter les boutons d'animation et la logique d'affichage de l'animation
- [x] Toutes les fonctions ont des commentaires complets avec entrée/sortie, description de fonction et logique d'exécution

### Fonctions Draw.elm
- [x] Exporter `displayPartial : Int -> TurtleProgram -> Svg msg` - Fonction d'affichage partiel (pour l'animation)
- [x] Ajouter `flattenProgram : TurtleProgram -> List Instruction` - Déplier le programme en séquence d'étapes
- [x] Ajouter `flattenInstruction : Instruction -> List Instruction` - Déplier une instruction unique
- [x] Ajouter `executeSteps : List Instruction -> TurtleState -> ( List Line, TurtleState )` - Exécuter une séquence d'étapes
- [x] Toutes les fonctions ont des commentaires complets avec entrée/sortie, description de fonction et logique d'exécution

### Mises à jour des tests
- [x] Corriger les tests existants de MainTests.elm, adapter à la nouvelle structure Model
- [x] Mettre à jour MainTests.elm, corriger le type de retour de la fonction update
- [x] Mettre à jour MainTests.elm, adapter aux messages d'erreur en français
- [x] Ajouter le test `testAnimateButtonClicked`
- [x] Ajouter le test `testAnimationTick`
- [x] Ajouter le test `testResetAnimation`
- [x] Ajouter le test `testLoadExample`
- [x] Ajouter le test `testClearButtonClicked`
- [x] Ajouter la suite de tests `testDisplayPartial` dans DrawTests.elm
- [x] Ajouter le test `testFlattenProgram` dans DrawTests.elm

### Améliorations de l'interface
- [x] Tous les textes de l'interface en français
- [x] Améliorer les styles CSS (dégradés modernes, effets d'animation)
- [x] Ajouter des boutons d'exemples prédéfinis (Carré, Cercle, Triangle, Fleur, Étoile, Ligne)
- [x] Ajouter un bouton d'effacement
- [x] Ajouter des boutons de lecture/pause/réinitialisation de l'animation
- [x] Améliorer le style des messages d'erreur

## ✅ Vérification finale

- [x] Toutes les fonctionnalités principales implémentées
- [x] Fonctionnalité d'animation implémentée
- [x] Code conforme aux spécifications
- [x] Toutes les fonctions ont des commentaires détaillés (en français)
- [x] Toutes les fonctions incluent des descriptions d'entrée/sortie, description de fonction et logique d'exécution
- [x] Peut compiler et exécuter (`elm make src/Main.elm --output=Main.js`)
- [x] Fonctionnalités complètes
- [x] Fichiers de test complets (TurtleParserTests.elm, DrawTests.elm, MainTests.elm)
- [x] Dépendances de test ajoutées (elm-explorations/test 1.2.2)
- [x] Tous les textes de l'interface en français
- [x] Tous les documents mis à jour (spécification technique, plan de développement, guide complet)
- [x] Fonctionnalité d'animation complètement implémentée
- [ ] Tous les tests passent (nécessite d'exécuter `elm-test` pour vérifier, peut nécessiter une version compatible d'elm-test)
- [ ] Tester les fonctionnalités de l'application dans le navigateur

## 📊 Statistiques des fichiers

### Fichiers source (src/)
- `TurtleParser.elm` - Module de parsing (environ 340 lignes)
- `Draw.elm` - Module de dessin (environ 578 lignes, nouvelles fonctions liées à l'animation)
- `Main.elm` - Module principal (environ 683 lignes, nouvelle fonctionnalité d'animation)

### Fichiers de test (tests/)
- `TurtleParserTests.elm` - Tests du parser (environ 209 lignes, 12 cas de test)
- `DrawTests.elm` - Tests du module de dessin (environ 210 lignes, 10 cas de test, nouveaux tests liés à l'animation)
- `TestMain.elm` - Point d'entrée principal des tests (environ 27 lignes)
- `MainTests.elm` - Tests du programme principal (environ 222 lignes, 13 cas de test, inclut les tests de fonctionnalité d'animation)

### Fichiers de configuration
- `elm.json` - Configuration du projet Elm
- `index.html` - Point d'entrée HTML
- `style.css` - Styles CSS

### Fichiers de documentation
- `README.md` - Description du projet (original)
- `Guide-Utilisateur.md` - Document d'instructions convivial pour les utilisateurs
- `Specification-Technique.md` - Document de spécification technique
- `Plan-Developpement.md` - Ce fichier

---

**Dernière mise à jour** : 2026-01-XX
**Statut** : Toutes les fonctionnalités sont terminées, y compris la fonctionnalité d'animation. Code, tests et documentation sont synchronisés. Les dépendances de test sont configurées, vous pouvez exécuter `elm-test` pour vérifier tous les tests.
