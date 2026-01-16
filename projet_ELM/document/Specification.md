# Spécification technique du projet TcTurtle - Document principal

> **Important** : Ceci est le document technique principal du projet. Tout le code doit strictement suivre cette spécification. Si des modifications sont nécessaires, cette spécification et le code doivent être mis à jour simultanément.

---

## 📁 Structure du projet

```
projet/projetA/
├── elm.json                 # Fichier de configuration du projet Elm
├── index.html              # Fichier d'entrée HTML
├── style.css               # Fichier de style CSS (optionnel)
├── Main.js                 # Fichier JavaScript compilé (généré par compilation)
├── src/
│   ├── Main.elm            # Module du programme principal (architecture Elm)
│   ├── TurtleParser.elm    # Module de parsing (renommé pour éviter les conflits avec le package Parser)
│   └── Draw.elm            # Module de dessin
└── tests/
    ├── ParserTests.elm     # Tests unitaires du parser
    ├── DrawTests.elm       # Tests unitaires du module de dessin
    └── MainTests.elm       # Tests unitaires du programme principal (optionnel)
```

---

## 📦 Module 1 : TurtleParser.elm (Module de parsing)

### Déclaration du module
```elm
module TurtleParser exposing (read, Instruction(..), Program, ParseError)
```

**Note** : Le nom du module utilise `TurtleParser` pour éviter les conflits avec le nom du module `Parser` du package `elm/parser`.

### Types exportés

#### Instruction (Type d'instruction)
```elm
type Instruction
    = Forward Int      -- Instruction d'avancement, paramètre est la distance (entier)
    | Left Int        -- Instruction de rotation à gauche, paramètre est l'angle (entier, degrés)
    | Right Int       -- Instruction de rotation à droite, paramètre est l'angle (entier, degrés)
    | Repeat Int (List Instruction)  -- Instruction de répétition, paramètres sont le nombre de fois et la liste d'instructions
```

**Explication** :
- `Forward Int` : Représente "avancer de x unités"
- `Left Int` : Représente "tourner à gauche de x degrés"
- `Right Int` : Représente "tourner à droite de x degrés"
- `Repeat Int (List Instruction)` : Représente "répéter x fois, exécuter la liste d'instructions"

#### TurtleProgram (Type de programme)
```elm
type alias TurtleProgram = List Instruction
```

**Explication** : Un programme est une liste d'instructions. Renommé en `TurtleProgram` pour éviter les conflits avec le type `Browser.Program`.

#### ParseError (Type d'erreur de parsing)
```elm
type ParseError
    = SyntaxError String      -- Erreur de syntaxe, contient la description de l'erreur
    | UnexpectedEnd           -- Fin inattendue (par exemple crochet manquant)
    | InvalidNumber String    -- Nombre invalide, contient la chaîne invalide
    | UnknownInstruction String  -- Instruction inconnue, contient le nom de l'instruction
```

**Explication** : Représente les diverses erreurs qui peuvent survenir pendant le parsing.

### Fonctions exportées

#### read (Fonction de parsing principale)
```elm
read : String -> Result ParseError TurtleProgram
```

**Entrée** : `String` - Chaîne de code TcTurtle

**Sortie** : `Result ParseError Program`
- `Ok TurtleProgram` : Parsing réussi, retourne le programme
- `Err ParseError` : Parsing échoué, retourne les informations d'erreur

**Fonction** : Parser un programme TcTurtle complet

**Logique d'exécution** :
1. Appeler le parser `parseProgram`
2. Utiliser `Parser.run` pour exécuter le parsing
3. Traiter le résultat :
   - Succès : Retourner `Ok program`
   - Échec : Convertir les informations d'erreur en type `ParseError`

**Exigences des tests unitaires** :
- ✅ Tester le parsing correct d'une instruction simple : `"[Forward 100]"` → `Ok [Forward 100]`
- ✅ Tester le parsing correct de plusieurs instructions : `"[Forward 100, Left 90]"` → `Ok [Forward 100, Left 90]`
- ✅ Tester le parsing correct de Repeat : `"[Repeat 4 [Forward 50, Left 90]]"` → `Ok [Repeat 4 [Forward 50, Left 90]]`
- ✅ Tester le parsing correct de Repeat imbriqué : `"[Repeat 2 [Repeat 2 [Forward 10]]]"` → `Ok [Repeat 2 [Repeat 2 [Forward 10]]]`
- ✅ Tester l'erreur de syntaxe : `"[Forward"` → `Err SyntaxError ...`
- ✅ Tester le crochet manquant : `"[Forward 100"` → `Err UnexpectedEnd`
- ✅ Tester le nombre invalide : `"[Forward abc]"` → `Err InvalidNumber "abc"`
- ✅ Tester l'instruction inconnue : `"[Jump 100]"` → `Err UnknownInstruction "Jump"`
- ✅ Tester le programme vide : `"[]"` → `Ok []`
- ✅ Tester le programme complexe : `"[Forward 100, Repeat 4 [Forward 50, Left 90], Forward 100]"`

### Fonctions internes (non exportées, mais doivent être implémentées)

#### parseProgram (Parser un programme complet)
```elm
parseProgram : Parser TurtleProgram
```

**Type** : `Parser Program` - Type Parser d'Elm

**Fonction** : Parser une liste d'instructions enveloppée dans des crochets

**Logique d'exécution** :
1. Parser `[` (token "[")
2. Parser la liste d'instructions (parseInstructionList)
3. Parser `]` (token "]")
4. Retourner la liste d'instructions

#### parseInstructionList (Parser une liste d'instructions)
```elm
parseInstructionList : Parser (List Instruction)
```

**Type** : `Parser (List Instruction)`

**Fonction** : Parser une liste d'instructions séparées par des virgules

**Logique d'exécution** :
1. Utiliser `Parser.sequence` ou une boucle de parsing
2. Parser la première instruction (parseInstruction)
3. Parser la virgule et les espaces
4. Parser récursivement les instructions restantes (s'il y en a)
5. Retourner la liste d'instructions

#### parseInstruction (Parser une instruction unique)
```elm
parseInstruction : Parser Instruction
```

**Type** : `Parser Instruction`

**Fonction** : Parser une instruction unique (l'une de Forward, Left, Right, Repeat)

**Logique d'exécution** :
1. Essayer de parser Forward :
   - token "Forward"
   - spaces
   - int (parser un entier)
   - Retourner `Forward n`
2. Si échec, essayer de parser Left :
   - token "Left"
   - spaces
   - int
   - Retourner `Left n`
3. Si échec, essayer de parser Right :
   - token "Right"
   - spaces
   - int
   - Retourner `Right n`
4. Si échec, essayer de parser Repeat :
   - token "Repeat"
   - spaces
   - int (nombre de fois)
   - spaces
   - `[` (token "[")
   - parseInstructionList (parser récursivement les instructions internes)
   - `]` (token "]")
   - Retourner `Repeat n instructions`
5. Si tout échoue, retourner une erreur

#### parseInt (Parser un entier)
```elm
parseInt : Parser Int
```

**Type** : `Parser Int`

**Fonction** : Parser un entier (peut avoir un signe négatif)

**Logique d'exécution** :
1. Utiliser `Parser.int` pour parser un entier
2. Traiter le signe négatif possible

---

## 🎨 Module 2 : Draw.elm (Module de dessin)

### Déclaration du module
```elm
module Draw exposing (display, displayPartial, TurtleState, Line)
```

### Types exportés

#### TurtleState (État de la tortue)
```elm
type alias TurtleState =
    { x : Float        -- Coordonnée X actuelle
    , y : Float        -- Coordonnée Y actuelle
    , angle : Float    -- Angle actuel (degrés, 0 degré vers le haut, sens antihoraire positif)
    }
```

**Explication** : Enregistre la position actuelle et l'orientation de la tortue.

#### Line (Segment de ligne)
```elm
type alias Line =
    { x1 : Float    -- Coordonnée X du point de départ
    , y1 : Float    -- Coordonnée Y du point de départ
    , x2 : Float    -- Coordonnée X du point d'arrivée
    , y2 : Float    -- Coordonnée Y du point d'arrivée
    }
```

**Explication** : Représente un segment de ligne, utilisé pour le dessin SVG.

### Fonctions exportées

#### display (Fonction de dessin principale)
```elm
display : TurtleProgram -> Svg.Svg msg
```

**Entrée** : `Program` - Programme parsé

**Sortie** : `Svg.Svg msg` - Élément graphique SVG

**Fonction** : Convertir le programme en graphique SVG

**Logique d'exécution** :
1. Initialiser l'état de la tortue : `{ x = 0, y = 0, angle = 90 }` (origine, vers le haut)
2. Exécuter le programme, collecter tous les segments : `executeProgram program initialState`
3. Calculer la boîte de vue SVG (viewBox) :
   - Trouver les limites de tous les segments (x et y min/max)
   - Ajouter des marges
   - Calculer une taille de viewBox appropriée
4. Créer l'élément SVG :
   - Définir l'attribut viewBox
   - Définir width et height
   - Convertir tous les segments en éléments SVG line
5. Retourner l'élément SVG

**Exigences des tests unitaires** :
- ✅ Tester le programme vide : `[]` → SVG vide
- ✅ Tester une seule ligne : `[Forward 100]` → Un segment vers le haut
- ✅ Tester un carré : `[Repeat 4 [Forward 50, Left 90]]` → 4 segments formant un carré
- ✅ Tester un cercle : `[Repeat 360 [Right 1, Forward 1]]` → 360 petits segments formant un cercle

### Fonctions internes (non exportées, mais doivent être implémentées)

#### executeProgram (Exécuter un programme)
```elm
executeProgram : TurtleProgram -> TurtleState -> ( List Line, TurtleState )
```

**Entrée** :
- `Program` - Programme à exécuter
- `TurtleState` - État initial

**Sortie** : `( List Line, TurtleState )`
- `List Line` - Tous les segments générés pendant l'exécution
- `TurtleState` - État final

**Fonction** : Exécuter le programme, collecter tous les segments dessinés

**Logique d'exécution** :
1. Parcourir chaque instruction
2. Appeler `executeInstruction` pour chaque instruction
3. Collecter les segments retournés
4. Mettre à jour l'état
5. Retourner tous les segments et l'état final

#### executeInstruction (Exécuter une instruction unique)
```elm
executeInstruction : Instruction -> TurtleState -> ( List Line, TurtleState )
```

**Entrée** :
- `Instruction` - Instruction à exécuter
- `TurtleState` - État actuel

**Sortie** : `( List Line, TurtleState )` - Segments générés et nouvel état

**Fonction** : Exécuter une instruction unique

**Logique d'exécution** :
1. Faire correspondre le type d'instruction :
   - **Forward n** :
     - Calculer la nouvelle position (selon l'angle actuel et la distance)
     - Créer un segment (de la position actuelle à la nouvelle position)
     - Mettre à jour l'état (se déplacer à la nouvelle position)
     - Retourner `([line], newState)`
   - **Left n** :
     - Mettre à jour l'angle : `angle + n` (degrés)
     - Retourner `([], newState)`
   - **Right n** :
     - Mettre à jour l'angle : `angle - n` (degrés)
     - Retourner `([], newState)`
   - **Repeat n instructions** :
     - Répéter n fois :
       - Appeler `executeProgram` sur la liste d'instructions
       - Collecter les segments et mettre à jour l'état
     - Retourner tous les segments et l'état final

#### calculateNewPosition (Calculer la nouvelle position)
```elm
calculateNewPosition : Float -> Float -> Float -> ( Float, Float )
```

**Entrée** :
- `Float` - Coordonnée X actuelle
- `Float` - Coordonnée Y actuelle
- `Float` - Angle (degrés) et distance

**Sortie** : `( Float, Float )` - (x, y) de la nouvelle position

**Fonction** : Calculer la nouvelle position selon la position actuelle, l'angle et la distance

**Logique d'exécution** :
1. Convertir l'angle en radians : `angle * pi / 180`
2. Calculer les nouvelles coordonnées :
   - `newX = x + distance * cos(angleRad)`
   - `newY = y - distance * sin(angleRad)` (l'axe Y va vers le bas, donc soustraire)
3. Retourner `(newX, newY)`

**Note** :
- 0 degré vers le haut (direction négative de l'axe Y)
- 90 degrés vers la droite (direction positive de l'axe X)
- 180 degrés vers le bas (direction positive de l'axe Y)
- 270 degrés vers la gauche (direction négative de l'axe X)

#### calculateBounds (Calculer les limites)
```elm
calculateBounds : List Line -> ( Float, Float, Float, Float )
```

**Entrée** : `List Line` - Liste de segments

**Sortie** : `( Float, Float, Float, Float )` - (minX, minY, maxX, maxY)

**Fonction** : Calculer le rectangle de délimitation minimal de tous les segments

**Logique d'exécution** :
1. Parcourir tous les segments, collecter les coordonnées de tous les points
2. Trouver minX, minY, maxX, maxY
3. Retourner les limites

#### createSVG (Créer un élément SVG)
```elm
createSVG : List Line -> ( Float, Float, Float, Float ) -> Svg.Svg msg
```

**Entrée** :
- `List Line` - Liste de segments
- `( Float, Float, Float, Float )` - viewBox (minX, minY, width, height)

**Sortie** : `Svg.Svg msg` - Élément SVG

**Fonction** : Convertir une liste de segments en élément SVG

**Logique d'exécution** :
1. Convertir chaque segment en élément `Svg.line`
2. Créer l'élément SVG racine :
   - Définir l'attribut viewBox
   - Définir width et height (optionnel, ou contrôlé par CSS)
3. Placer tous les éléments line comme éléments enfants
4. Retourner l'élément SVG

---

## 🏠 Module 3 : Main.elm (Module du programme principal)

### Déclaration du module
```elm
module Main exposing (main, Model, Msg(..), ParseResult(..), AnimationState(..), update, init, errorToString)
```

### Définitions de types

#### Model (Modèle)
```elm
type alias Model =
    { input : String           -- Code saisi par l'utilisateur
    , result : ParseResult     -- Résultat du parsing
    , animationState : AnimationState  -- État de l'animation
    , animationCounter : Int   -- Compteur d'animation (pour contrôler la vitesse)
    }
```

#### ParseResult (Résultat du parsing)
```elm
type ParseResult
    = NotParsed                    -- Pas encore parsé
    | ParsedOk TurtleProgram       -- Parsing réussi, contient le programme
    | ParsedError ParseError       -- Parsing échoué, contient l'erreur
```

**Explication** : Représente les trois états du parsing.

#### AnimationState (Type d'état d'animation)
```elm
type AnimationState
    = NotAnimating                         -- Animation non lancée
    | Animating Int TurtleProgram          -- En cours de lecture : index de l'étape actuelle, programme complet
    | AnimationComplete                    -- Lecture de l'animation terminée
```

**Explication** : Représente les trois états de l'animation.

#### Msg (Type de message)
```elm
type Msg
    = InputChanged String              -- Saisie utilisateur modifiée
    | ExecuteButtonClicked             -- Clic sur le bouton "Exécuter"
    | ClearButtonClicked               -- Clic sur le bouton "Effacer"
    | LoadExample String               -- Charger un exemple prédéfini
    | AnimateButtonClicked             -- Clic sur le bouton "Lire l'animation"
    | AnimationTick                    -- Incrémentation temporelle de l'animation
    | ResetAnimation                   -- Réinitialiser l'animation
```

**Explication** : Représente les actions possibles de l'utilisateur et les événements système.

### Fonctions

#### main (Fonction d'entrée)
```elm
main : Program () Model Msg
```

**Type** : `Program () Model Msg`

**Fonction** : Point d'entrée du programme

**Implémentation** :
```elm
main = Browser.element
    { init = \_ -> ( init, Cmd.none )
    , update = update
    , view = view
    , subscriptions = subscriptions
    }
```

**Explication** : Utilise `Browser.element` au lieu de `Browser.sandbox` pour supporter les abonnements temporels (fonctionnalité d'animation).

#### init (Fonction d'initialisation)
```elm
init : Model
```

**Entrée** : Aucune

**Sortie** : `Model` - Modèle initial

**Fonction** : Initialiser l'état de l'application

**Implémentation** :
```elm
init = 
    { input = ""
    , result = NotParsed
    , animationState = NotAnimating
    , animationCounter = 0
    }
```

#### subscriptions (Fonction d'abonnement)
```elm
subscriptions : Model -> Sub Msg
```

**Entrée** : `Model` - Modèle actuel

**Sortie** : `Sub Msg` - Abonnement

**Fonction** : Lorsque l'animation est en cours, s'abonner aux événements de frame d'animation du navigateur

**Logique d'exécution** :
1. Vérifier model.animationState :
   - Si c'est `Animating _ _`, s'abonner à `Browser.Events.onAnimationFrame`
   - Sinon retourner `Sub.none`
2. Chaque frame déclenche le message `AnimationTick`

#### update (Fonction de mise à jour)
```elm
update : Msg -> Model -> ( Model, Cmd Msg )
```

**Entrée** :
- `Msg` - Message
- `Model` - Modèle actuel

**Sortie** : `( Model, Cmd Msg )` - Nouveau modèle et commande

**Fonction** : Traiter le message, mettre à jour le modèle

**Logique d'exécution** :
1. Faire correspondre le message :
   - **InputChanged newInput** :
     - Retourner `( { model | input = newInput, result = NotParsed, animationState = NotAnimating, animationCounter = 0 }, Cmd.none )`
   - **ExecuteButtonClicked** :
     - Appeler `Parser.read model.input`
     - Traiter le résultat :
       - `Ok program` → `( { model | result = ParsedOk program, animationState = NotAnimating, animationCounter = 0 }, Cmd.none )`
       - `Err error` → `( { model | result = ParsedError error, animationState = NotAnimating, animationCounter = 0 }, Cmd.none )`
   - **ClearButtonClicked** :
     - Retourner `( { input = "", result = NotParsed, animationState = NotAnimating, animationCounter = 0 }, Cmd.none )`
   - **LoadExample exampleCode** :
     - Retourner `( { model | input = exampleCode, result = NotParsed, animationState = NotAnimating, animationCounter = 0 }, Cmd.none )`
   - **AnimateButtonClicked** :
     - Si `model.result` est `ParsedOk program` et le nombre d'étapes > 0 :
       - Retourner `( { model | animationState = Animating 0 program, animationCounter = 0 }, Cmd.none )`
     - Sinon retourner `( model, Cmd.none )`
   - **AnimationTick** :
     - Si `animationState` est `Animating step program` :
       - Calculer le nombre total d'étapes : `countSteps program`
       - Incrémenter `animationCounter`
       - Si `step >= totalSteps`, retourner `( { model | animationState = AnimationComplete, animationCounter = 0 }, Cmd.none )`
       - Sinon si `animationCounter >= framesPerStep` (3), retourner `( { model | animationState = Animating (step + 1) program, animationCounter = 0 }, Cmd.none )`
       - Sinon retourner `( { model | animationCounter = animationCounter + 1 }, Cmd.none )`
     - Sinon retourner `( model, Cmd.none )`
   - **ResetAnimation** :
     - Retourner `( { model | animationState = NotAnimating, animationCounter = 0 }, Cmd.none )`

**Exigences des tests unitaires** :
- ✅ Tester InputChanged : Mettre à jour le champ input, réinitialiser result et l'état d'animation
- ✅ Tester ExecuteButtonClicked (succès) : Parsing correct, définir result à ParsedOk
- ✅ Tester ExecuteButtonClicked (échec) : Parsing incorrect, définir result à ParsedError
- ✅ Tester ClearButtonClicked : Effacer tous les champs
- ✅ Tester LoadExample : Charger le code d'exemple
- ✅ Tester AnimateButtonClicked : Démarrer l'animation
- ✅ Tester AnimationTick : Incrémenter l'animation
- ✅ Tester ResetAnimation : Réinitialiser l'animation

#### countSteps (Calculer le nombre d'étapes du programme)
```elm
countSteps : TurtleProgram -> Int
```

**Entrée** : `TurtleProgram` - Programme dont on veut calculer le nombre d'étapes

**Sortie** : `Int` - Nombre total d'étapes après dépliage du programme

**Fonction** : Calculer le nombre total d'étapes après dépliage du programme, utilisé pour l'affichage de la progression de l'animation

**Logique d'exécution** :
1. Parcourir chaque instruction du programme
2. Appeler countInstructionSteps pour chaque instruction pour calculer son nombre d'étapes
3. Utiliser List.sum pour additionner le nombre d'étapes de toutes les instructions

#### countInstructionSteps (Calculer le nombre d'étapes d'une instruction unique)
```elm
countInstructionSteps : Instruction -> Int
```

**Entrée** : `Instruction` - Instruction dont on veut calculer le nombre d'étapes

**Sortie** : `Int` - Nombre d'étapes de l'instruction (après dépliage de Repeat)

**Fonction** : Calculer le nombre d'étapes d'une instruction unique après dépliage

**Logique d'exécution** :
1. Faire correspondre le type d'instruction :
   - Forward/Left/Right : Retourner 1 (chaque instruction occupe 1 étape)
   - Repeat n innerInstructions : Calculer récursivement le nombre d'étapes des instructions internes, multiplier par le nombre de répétitions n, retourner le nombre total d'étapes

#### view (Fonction de vue)
```elm
view : Model -> Html.Html Msg
```

**Entrée** : `Model` - Modèle actuel

**Sortie** : `Html.Html Msg` - Élément HTML

**Fonction** : Rendre l'interface utilisateur

**Logique d'exécution** :
1. Créer le conteneur div principal
2. Ajouter le titre : `Html.h1 [] [ Html.text "TcTurtle" ]`
3. Ajouter la zone de saisie :
   - Étiquette : `Html.label [] [ Html.text "Saisir le code TcTurtle:" ]`
   - Zone de saisie : `Html.input [ Html.Attributes.type_ "text", Html.Events.onInput InputChanged, Html.Attributes.value model.input ] []`
   - Bouton : `Html.button [ Html.Events.onClick ExecuteButtonClicked ] [ Html.text "Exécuter" ]`
4. Ajouter la zone d'affichage des résultats :
   - Faire correspondre `model.result` :
     - `NotParsed` → Afficher le texte d'invite
     - `ParsedOk program` → Appeler `Draw.display program` pour afficher le SVG
     - `ParsedError error` → Afficher les informations d'erreur (utiliser `errorToString`)

#### errorToString (Convertir l'erreur en chaîne)
```elm
errorToString : ParseError -> String
```

**Entrée** : `ParseError` - Erreur de parsing

**Sortie** : `String` - Description de l'erreur

**Fonction** : Convertir l'erreur en chaîne conviviale pour l'utilisateur

**Implémentation** :
```elm
errorToString error = case error of
    SyntaxError msg -> "Erreur de syntaxe : " ++ msg
    UnexpectedEnd -> "Programme incomplet, crochets manquants possibles"
    InvalidNumber str -> "Nombre invalide : " ++ str
    UnknownInstruction str -> "Instruction inconnue : " ++ str
```

---

## 📋 Packages de dépendances

### Dépendances dans elm.json

```json
{
  "dependencies": {
    "direct": {
      "elm/browser": "1.0.2",
      "elm/core": "1.0.5",
      "elm/html": "1.0.0",
      "elm/svg": "1.0.0",
      "elm/parser": "1.1.0"
    }
  }
}
```

### Packages à installer

Exécuter dans le répertoire racine du projet :
```bash
elm install elm/parser
elm install elm/svg
```

---

## 🧪 Spécification des tests unitaires

### Framework de test

Utiliser le package `elm-test` pour les tests unitaires.

### Installation du framework de test

```bash
npm install -g elm-test
elm-test init
```

### Structure des fichiers de test

#### tests/ParserTests.elm

**Tests à inclure** :
1. ✅ `test "Parser l'instruction Forward"` - Tester `"[Forward 100]"` → `Ok [Forward 100]`
2. ✅ `test "Parser l'instruction Left"` - Tester `"[Left 90]"` → `Ok [Left 90]`
3. ✅ `test "Parser l'instruction Right"` - Tester `"[Right 45]"` → `Ok [Right 45]`
4. ✅ `test "Parser l'instruction Repeat"` - Tester `"[Repeat 4 [Forward 50]]"` → `Ok [Repeat 4 [Forward 50]]`
5. ✅ `test "Parser plusieurs instructions"` - Tester `"[Forward 100, Left 90]"` → `Ok [Forward 100, Left 90]`
6. ✅ `test "Parser Repeat imbriqué"` - Tester `"[Repeat 2 [Repeat 2 [Forward 10]]]"` → Résultat correct
7. ✅ `test "Parser erreur de syntaxe"` - Tester `"[Forward"` → `Err ...`
8. ✅ `test "Parser crochet manquant"` - Tester `"[Forward 100"` → `Err UnexpectedEnd`
9. ✅ `test "Parser nombre invalide"` - Tester `"[Forward abc]"` → `Err InvalidNumber ...`
10. ✅ `test "Parser instruction inconnue"` - Tester `"[Jump 100]"` → `Err UnknownInstruction ...`

#### tests/DrawTests.elm

**Tests à inclure** :
1. ✅ `test "Dessiner un programme vide"` - Tester `display []` retourne un SVG vide
2. ✅ `test "Dessiner une seule ligne"` - Tester `display [Forward 100]` génère un segment
3. ✅ `test "Dessiner un carré"` - Tester `display [Repeat 4 [Forward 50, Left 90]]` génère 4 segments
4. ✅ `test "Calculer la nouvelle position"` - Tester la justesse de la fonction `calculateNewPosition`
5. ✅ `test "Exécuter l'instruction Forward"` - Tester `executeInstruction (Forward 100) initialState` génère un segment correct
6. ✅ `test "Exécuter l'instruction Left"` - Tester que la mise à jour de l'angle est correcte
7. ✅ `test "Exécuter l'instruction Right"` - Tester que la mise à jour de l'angle est correcte
8. ✅ `test "Exécuter l'instruction Repeat"` - Tester que la répétition est correcte

#### tests/MainTests.elm (Optionnel)

**Tests à inclure** :
1. ✅ `test "update InputChanged"` - Tester la mise à jour du modèle lors du changement de saisie
2. ✅ `test "update ExecuteButtonClicked succès"` - Tester l'exécution réussie
3. ✅ `test "update ExecuteButtonClicked échec"` - Tester l'exécution échouée

### Commande d'exécution des tests

```bash
elm-test
```

### Exigences de couverture de test

- **Module Parser** : Doit couvrir 100% de toutes les fonctions de parsing
- **Module Draw** : Doit couvrir 100% de toutes les fonctions de dessin
- **Module Main** : Au moins couvrir la logique update principale

---

## 📄 Fichier HTML (index.html)

### Structure de base

```html
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>TcTurtle</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <div id="elm-app"></div>
    <script src="Main.js"></script>
    <script>
        var app = Elm.Main.init({
            node: document.getElementById('elm-app')
        });
    </script>
</body>
</html>
```

---

## 🔧 Compilation et exécution

### Commande de compilation

```bash
elm make src/Main.elm --output=Main.js
```

### Exécution

1. Ouvrir `index.html` dans le navigateur
2. Ou utiliser le serveur de développement `elm reactor`

---

## ✅ Critères d'achèvement

### Fonctionnalités principales à terminer

- [ ] Le module Parser peut correctement parser toute la syntaxe TcTurtle
- [ ] Le module Draw peut correctement dessiner tous les graphiques
- [ ] Le module Main fournit une interface utilisateur complète
- [ ] Tous les tests unitaires passent
- [ ] La gestion des erreurs est complète

### Exigences de qualité du code

- [ ] Toutes les fonctions ont des signatures de type claires
- [ ] Les commentaires de code sont suffisants
- [ ] Les responsabilités des modules sont claires
- [ ] Aucune fonction ne dépasse 25 lignes (si dépassée, décomposer)
- [ ] Suit le style de code Elm

---

## 📝 Historique des modifications

Toute modification de cette spécification doit être enregistrée ici :

| Date | Contenu de la modification | Raison de la modification |
|------|---------------------------|---------------------------|
| 2026-01-XX | Version initiale | - |

---

**Rappelez-vous : Le code non vérifié par les tests unitaires est du code erroné !** 🧪
