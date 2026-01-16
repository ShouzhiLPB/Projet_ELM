module Draw exposing (display, displayPartial, TurtleState, Line)

{-|
  Module de dessin TcTurtle

  Ce module est responsable de la conversion des programmes parsés en graphiques SVG.
  
  Types exportés :
  - TurtleState: État de la tortue (position et angle)
  - Line: Type de segment de ligne
  
  Fonctions exportées :
  - display: Fonction principale de dessin, convertit le programme en SVG
-}

import Svg exposing (Svg, svg, line)
import Svg.Attributes exposing (viewBox, x1, y1, x2, y2, stroke, strokeWidth, width, height)
import TurtleParser exposing (Instruction(..), TurtleProgram)
import List
import Basics exposing (pi, cos, sin, max, min)

-- ============================================================================
-- Définitions de types
-- ============================================================================

{-|
  Type d'état de la tortue
  
  Enregistre la position et l'orientation actuelles de la tortue :
  - x: Coordonnée X actuelle (Float)
  - y: Coordonnée Y actuelle (Float)
  - angle: Angle actuel (degrés, Float)
     * 0° vers le haut (direction négative de l'axe Y)
     * 90° vers la droite (direction positive de l'axe X)
     * 180° vers le bas (direction positive de l'axe Y)
     * 270° vers la gauche (direction négative de l'axe X)
-}
type alias TurtleState =
    { x : Float        -- Coordonnée X actuelle
    , y : Float        -- Coordonnée Y actuelle
    , angle : Float    -- Angle actuel (degrés, 0° vers le haut, sens antihoraire positif)
    }

{-|
  Type de segment de ligne
  
  Représente un segment de ligne, utilisé pour le dessin SVG :
  - x1, y1: Coordonnées du point de départ
  - x2, y2: Coordonnées du point d'arrivée
-}
type alias Line =
    { x1 : Float    -- Coordonnée X du point de départ
    , y1 : Float    -- Coordonnée Y du point de départ
    , x2 : Float    -- Coordonnée X du point d'arrivée
    , y2 : Float    -- Coordonnée Y du point d'arrivée
    }

{-|
  Type d'enregistrement des limites
  
  Représente le rectangle de délimitation minimal :
  - minX: Coordonnée X minimale
  - minY: Coordonnée Y minimale
  - maxX: Coordonnée X maximale
  - maxY: Coordonnée Y maximale
-}
type alias Bounds =
    { minX : Float
    , minY : Float
    , maxX : Float
    , maxY : Float
    }

-- ============================================================================
-- Fonctions exportées
-- ============================================================================

{-|
  Fonction principale de dessin
  
  Entrée: Program - Programme parsé
  Sortie: Svg.Svg msg - Élément graphique SVG
  
  Fonction: Convertit le programme en graphique SVG, affichable sur une page web
  
  Logique d'exécution:
  1. Initialiser l'état de la tortue : position à l'origine (0, 0), angle 90° (vers le haut)
  2. Exécuter le programme, collecter tous les segments dessinés : appeler executeProgram
  3. Calculer la zone d'affichage SVG (viewBox) :
     - Si la liste de segments est vide, utiliser le viewBox par défaut
     - Sinon appeler calculateBounds pour trouver les limites de tous les segments
     - Ajouter une marge (par exemple 20 pixels)
  4. Créer l'élément SVG :
     - Définir l'attribut viewBox
     - Définir width et height (ou utiliser CSS pour contrôler la taille)
     - Convertir tous les segments en éléments SVG line
  5. Retourner l'élément SVG
-}
display : TurtleProgram -> Svg msg
display program =
    let
        initialState =
            { x = 0, y = 0, angle = 90 }  -- Origine, vers le haut

        ( lines, _ ) =
            executeProgram program initialState

        bounds =
            if List.isEmpty lines then
                { minX = -50, minY = -50, maxX = 50, maxY = 50 }  -- viewBox par défaut
            else
                calculateBounds lines

        margin =
            20  -- Marge

        widthVal =
            bounds.maxX - bounds.minX + 2 * margin

        heightVal =
            bounds.maxY - bounds.minY + 2 * margin

        viewBoxStr =
            String.fromFloat (bounds.minX - margin)
                ++ " "
                ++ String.fromFloat (bounds.minY - margin)
                ++ " "
                ++ String.fromFloat widthVal
                ++ " "
                ++ String.fromFloat heightVal

        widthStr =
            "800"

        heightStr =
            "600"
    in
    svg
        [ viewBox viewBoxStr
        , width widthStr
        , height heightStr
        ]
        (List.map lineToSvg lines)


{-|
  Fonction d'affichage partiel (pour l'animation)
  
  Entrée:
    - Int - Nombre d'étapes à exécuter (maxSteps)
    - TurtleProgram - Programme à exécuter
  
  Sortie: Svg.Svg msg - Élément graphique SVG (affiche uniquement les résultats des N premières étapes)
  
  Fonction: Exécute les N premières étapes du programme, utilisé pour afficher progressivement le processus de dessin lors de la lecture de l'animation
  
  Logique d'exécution:
  1. Initialiser l'état de la tortue : position à l'origine (0, 0), angle 90° (vers le haut)
  2. Déplier le programme en séquence d'étapes : appeler flattenProgram pour déplier Repeat
  3. Prendre uniquement les maxSteps premières étapes : utiliser List.take
  4. Exécuter ces étapes : appeler executeSteps
  5. Calculer la zone d'affichage SVG (viewBox) :
     - Si la liste de segments est vide, utiliser le viewBox par défaut
     - Sinon appeler calculateBounds pour trouver les limites de tous les segments
     - Ajouter une marge (20 pixels)
  6. Créer l'élément SVG :
     - Définir l'attribut viewBox
     - Définir width et height
     - Convertir tous les segments en éléments SVG line
  7. Retourner l'élément SVG
-}
displayPartial : Int -> TurtleProgram -> Svg msg
displayPartial maxSteps program =
    let
        initialState =
            { x = 0, y = 0, angle = 90 }

        -- Déplier le programme en séquence d'étapes
        allSteps = flattenProgram program
        
        -- Prendre uniquement les maxSteps premières étapes
        stepsToExecute = List.take maxSteps allSteps
        
        -- Exécuter ces étapes
        ( lines, _ ) = executeSteps stepsToExecute initialState

        bounds =
            if List.isEmpty lines then
                { minX = -50, minY = -50, maxX = 50, maxY = 50 }
            else
                calculateBounds lines

        margin = 20

        widthVal = bounds.maxX - bounds.minX + 2 * margin

        heightVal = bounds.maxY - bounds.minY + 2 * margin

        viewBoxStr =
            String.fromFloat (bounds.minX - margin)
                ++ " "
                ++ String.fromFloat (bounds.minY - margin)
                ++ " "
                ++ String.fromFloat widthVal
                ++ " "
                ++ String.fromFloat heightVal

        widthStr = "800"
        heightStr = "600"
    in
    svg
        [ viewBox viewBoxStr
        , width widthStr
        , height heightStr
        ]
        (List.map lineToSvg lines)


{-|
  Déplier le programme en séquence d'étapes (déplier Repeat)
  
  Entrée: TurtleProgram - Programme à déplier
  
  Sortie: List Instruction - Séquence d'instructions dépliée
  
  Fonction: Déplie toutes les instructions Repeat dans le programme, génère une séquence d'instructions plate pour l'exécution étape par étape
  
  Logique d'exécution:
  1. Parcourir chaque instruction du programme
  2. Appeler flattenInstruction sur chaque instruction pour la déplier
  3. Utiliser List.concatMap pour fusionner les résultats en une seule liste
-}
flattenProgram : TurtleProgram -> List Instruction
flattenProgram program =
    List.concatMap flattenInstruction program


{-|
  Déplier une instruction unique en séquence d'étapes
  
  Entrée: Instruction - Instruction à déplier
  
  Sortie: List Instruction - Séquence d'instructions dépliée
  
  Fonction: Déplie une instruction unique, si c'est Repeat, déplie récursivement ses instructions internes
  
  Logique d'exécution:
  1. Faire correspondre le type d'instruction:
     - Forward/Left/Right: Retourner directement une liste contenant cette instruction
     - Repeat n innerInstructions:
       a. Appeler récursivement flattenProgram pour déplier les instructions internes
       b. Utiliser List.repeat pour répéter n fois
       c. Utiliser List.concat pour fusionner en une seule liste
-}
flattenInstruction : Instruction -> List Instruction
flattenInstruction instruction =
    case instruction of
        Forward _ -> [ instruction ]
        Left _ -> [ instruction ]
        Right _ -> [ instruction ]
        Repeat n innerInstructions ->
            let
                flattenedInner = flattenProgram innerInstructions
            in
            List.concat (List.repeat n flattenedInner)


{-|
  Exécuter une séquence d'étapes
  
  Entrée:
    - List Instruction - Séquence d'étapes à exécuter
    - TurtleState - État initial
  
  Sortie: ( List Line, TurtleState )
    - List Line - Tous les segments générés pendant l'exécution
    - TurtleState - État final
  
  Fonction: Exécute la séquence d'étapes dans l'ordre, collecte tous les segments dessinés
  
  Logique d'exécution:
  1. Si la liste d'étapes est vide, retourner une liste de segments vide et l'état actuel
  2. Sinon:
     a. Prendre la première instruction
     b. Exécuter cette instruction (executeInstruction), obtenir les segments et le nouvel état
     c. Exécuter récursivement les étapes restantes (en utilisant le nouvel état)
     d. Fusionner tous les segments
     e. Retourner la liste de segments fusionnée et l'état final
-}
executeSteps : List Instruction -> TurtleState -> ( List Line, TurtleState )
executeSteps steps state =
    case steps of
        [] ->
            ( [], state )

        instruction :: rest ->
            let
                ( lines1, newState1 ) = executeInstruction instruction state
                ( lines2, newState2 ) = executeSteps rest newState1
            in
            ( lines1 ++ lines2, newState2 )


-- ============================================================================
-- Fonctions internes (non exportées)
-- ============================================================================

{-|
  Exécuter un programme
  
  Entrée:
    - Program - Programme à exécuter (liste d'instructions)
    - TurtleState - État initial
  
  Sortie: ( List Line, TurtleState )
    - List Line - Tous les segments générés pendant l'exécution
    - TurtleState - État final
  
  Fonction: Exécute le programme, collecte tous les segments dessinés et suit l'état final de la tortue
  
  Logique d'exécution:
  1. Faire correspondre le programme (liste d'instructions):
     - Si c'est une liste vide : retourner une liste de segments vide et l'état actuel
     - Si ce n'est pas vide :
       a. Prendre la première instruction
       b. Exécuter cette instruction (executeInstruction), obtenir les segments et le nouvel état
       c. Exécuter récursivement les instructions restantes (en utilisant le nouvel état)
       d. Fusionner tous les segments
       e. Retourner la liste de segments fusionnée et l'état final
-}
executeProgram : TurtleProgram -> TurtleState -> ( List Line, TurtleState )
executeProgram program state =
    case program of
        [] ->
            ( [], state )

        instruction :: rest ->
            let
                ( lines1, newState1 ) =
                    executeInstruction instruction state

                ( lines2, newState2 ) =
                    executeProgram rest newState1
            in
            ( lines1 ++ lines2, newState2 )


{-|
  Exécuter une instruction unique
  
  Entrée:
    - Instruction - Instruction à exécuter
    - TurtleState - État actuel
  
  Sortie: ( List Line, TurtleState ) - Segments générés et nouvel état
  
  Fonction: Exécute une instruction unique, effectue l'opération correspondante selon le type d'instruction
  
  Logique d'exécution:
  1. Faire correspondre le type d'instruction:
     - Forward n:
       a. Calculer la nouvelle position : appeler calculateNewPosition (position actuelle, angle, distance n)
       b. Créer un segment : de la position actuelle à la nouvelle position
       c. Mettre à jour l'état : se déplacer à la nouvelle position (l'angle reste inchangé)
       d. Retourner les segments et le nouvel état
     - Left n:
       a. Mettre à jour l'angle : angle actuel + n degrés
       b. La position reste inchangée
       c. Retourner une liste de segments vide et le nouvel état
     - Right n:
       a. Mettre à jour l'angle : angle actuel - n degrés
       b. La position reste inchangée
       c. Retourner une liste de segments vide et le nouvel état
     - Repeat n instructions:
       a. Initialiser : état actuel, liste de segments vide
       b. Répéter n fois :
          - Appeler executeProgram sur la liste d'instructions
          - Collecter les segments et mettre à jour l'état
       c. Retourner tous les segments et l'état final
-}
executeInstruction : Instruction -> TurtleState -> ( List Line, TurtleState )
executeInstruction instruction state =
    case instruction of
        Forward distance ->
            let
                ( newX, newY ) =
                    calculateNewPosition state.x state.y state.angle (toFloat distance)

                newLine =
                    { x1 = state.x
                    , y1 = state.y
                    , x2 = newX
                    , y2 = newY
                    }

                newState =
                    { x = newX, y = newY, angle = state.angle }
            in
            ( [ newLine ], newState )

        Left degrees ->
            let
                newState =
                    { state | angle = state.angle + toFloat degrees }
            in
            ( [], newState )

        Right degrees ->
            let
                newState =
                    { state | angle = state.angle - toFloat degrees }
            in
            ( [], newState )

        Repeat times instructions ->
            executeRepeat times instructions state


{-|
  Exécuter l'instruction Repeat (fonction auxiliaire)
  
  Entrée:
    - Int - Nombre de répétitions
    - List Instruction - Liste d'instructions à répéter
    - TurtleState - État initial
  
  Sortie: ( List Line, TurtleState ) - Tous les segments et l'état final
  
  Fonction: Répète l'exécution de la liste d'instructions un nombre de fois spécifié
  
  Logique d'exécution:
  1. Si le nombre de fois <= 0, retourner des segments vides et l'état actuel
  2. Sinon :
     a. Exécuter une fois la liste d'instructions (executeProgram)
     b. Exécuter récursivement le nombre restant de fois (fois-1), en utilisant le nouvel état
     c. Fusionner les segments
     d. Retourner les segments fusionnés et l'état final
-}
executeRepeat : Int -> List Instruction -> TurtleState -> ( List Line, TurtleState )
executeRepeat times instructions state =
    if times <= 0 then
        ( [], state )
    else
        let
            ( lines1, newState1 ) =
                executeProgram instructions state

            ( lines2, newState2 ) =
                executeRepeat (times - 1) instructions newState1
        in
        ( lines1 ++ lines2, newState2 )


{-|
  Calculer la nouvelle position
  
  Entrée:
    - Float - Coordonnée X actuelle
    - Float - Coordonnée Y actuelle
    - Float - Angle actuel (degrés)
    - Float - Distance
  
  Sortie: ( Float, Float ) - (x, y) de la nouvelle position
  
  Fonction: Calcule la nouvelle position en fonction de la position actuelle, de l'angle et de la distance
  
  Logique d'exécution:
  1. Convertir l'angle en radians : angle * pi / 180
  2. Calculer les nouvelles coordonnées:
     - newX = x + distance * cos(angleRad)
     - newY = y - distance * sin(angleRad)
     (Note : l'axe Y vers le bas est positif, donc on utilise le signe moins)
  3. Retourner (newX, newY)
  
  Convention d'angle:
   - 0° vers le haut (direction négative de l'axe Y)
   - 90° vers la droite (direction positive de l'axe X)
   - 180° vers le bas (direction positive de l'axe Y)
   - 270° vers la gauche (direction négative de l'axe X)
-}
calculateNewPosition : Float -> Float -> Float -> Float -> ( Float, Float )
calculateNewPosition x y angle degrees =
    let
        angleRad =
            angle * pi / 180

        newX =
            x + degrees * cos angleRad

        newY =
            y - degrees * sin angleRad
    in
    ( newX, newY )


{-|
  Calculer les limites
  
  Entrée: List Line - Liste de segments
  
  Sortie: ( Float, Float, Float, Float ) - (minX, minY, maxX, maxY)
  
  Fonction: Calcule le rectangle de délimitation minimal de tous les segments
  
  Logique d'exécution:
  1. Si la liste de segments est vide, retourner les limites par défaut (0, 0, 100, 100)
  2. Sinon :
     a. Collecter les coordonnées de départ et d'arrivée de tous les segments
     b. Trouver le X minimal, Y minimal, X maximal, Y maximal de tous les points
     c. Retourner (minX, minY, maxX, maxY)
-}
calculateBounds : List Line -> Bounds
calculateBounds lines =
    case lines of
        [] ->
            { minX = -50, minY = -50, maxX = 50, maxY = 50 }

        first :: rest ->
            let
                allPoints =
                    List.concatMap
                        (\line ->
                            [ ( line.x1, line.y1 )
                            , ( line.x2, line.y2 )
                            ]
                        )
                        lines

                xs =
                    List.map Tuple.first allPoints

                ys =
                    List.map Tuple.second allPoints

                minX =
                    List.minimum xs |> Maybe.withDefault 0

                maxX =
                    List.maximum xs |> Maybe.withDefault 0

                minY =
                    List.minimum ys |> Maybe.withDefault 0

                maxY =
                    List.maximum ys |> Maybe.withDefault 0
            in
            { minX = minX, minY = minY, maxX = maxX, maxY = maxY }


{-|
  Convertir un segment en élément SVG line
  
  Entrée: Line - Segment de ligne
  
  Sortie: Svg msg - Élément SVG line
  
  Fonction: Convertit la structure de données de segment en élément SVG line
  
  Logique d'exécution:
  1. Créer l'élément SVG line
  2. Définir les attributs de coordonnées du point de départ (x1, y1)
  3. Définir les attributs de coordonnées du point d'arrivée (x2, y2)
  4. Définir la couleur du trait (noir)
  5. Définir l'épaisseur du trait (2 pixels)
  6. Retourner l'élément SVG
-}
lineToSvg : Line -> Svg msg
lineToSvg lineData =
    line
        [ x1 (String.fromFloat lineData.x1)
        , y1 (String.fromFloat lineData.y1)
        , x2 (String.fromFloat lineData.x2)
        , y2 (String.fromFloat lineData.y2)
        , stroke "black"
        , strokeWidth "2"
        ]
        []
