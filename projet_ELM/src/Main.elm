module Main exposing (main, Model, Msg(..), ParseResult(..), AnimationState(..), update, init, errorToString)

{-|
  Module principal TcTurtle

  Ce module implémente l'architecture Elm, coordonne les modules de parsing et de dessin, et fournit l'interface utilisateur.
  
  Types exportés :
  - Model: Modèle d'état de l'application
  - Msg: Type de message
  
  Fonctions exportées :
  - main: Point d'entrée du programme
-}

import Browser
import Browser.Events
import Html exposing (Html, div, h1, h2, label, input, button, text, textarea, p, span, hr)
import Html.Attributes exposing (type_, value, placeholder, rows, cols, style, class, id)
import Html.Events exposing (onClick, onInput)
import TurtleParser exposing (read, ParseError(..), TurtleProgram, Instruction(..))
import Draw exposing (display, displayPartial)
import Svg

-- ============================================================================
-- Définitions de types
-- ============================================================================

{-|
  Type de modèle
  
  Représente l'état actuel de l'application :
  - input: Chaîne de code TcTurtle saisie par l'utilisateur
  - result: Résultat du parsing (non parsé, parsing réussi, parsing échoué)
-}
type alias Model =
    { input : String           -- Code saisi par l'utilisateur
    , result : ParseResult     -- Résultat du parsing
    , animationState : AnimationState  -- État de l'animation
    , animationCounter : Int   -- Compteur d'animation (pour contrôler la vitesse)
    }

{-| Type d'état d'animation -}
type AnimationState
    = NotAnimating                         -- Animation non lancée
    | Animating Int TurtleProgram          -- En cours de lecture : index de l'étape actuelle, programme complet
    | AnimationComplete                    -- Animation terminée

{-|
  Type de résultat de parsing
  
  Représente les trois états possibles du parsing :
  - NotParsed: Non parsé (l'utilisateur a saisi mais n'a pas encore cliqué sur le bouton d'exécution)
  - ParsedOk Program: Parsing réussi, contient le programme parsé
  - ParsedError ParseError: Parsing échoué, contient les informations d'erreur
-}
type ParseResult
    = NotParsed                    -- Non parsé
    | ParsedOk TurtleProgram       -- Parsing réussi, contient le programme
    | ParsedError ParseError       -- Parsing échoué, contient l'erreur

{-|
  Type de message
  
  Représente les actions possibles de l'utilisateur :
  - InputChanged String: L'utilisateur a modifié l'entrée, le paramètre est la nouvelle chaîne d'entrée
  - ExecuteButtonClicked: L'utilisateur a cliqué sur le bouton "Exécuter"
-}
type Msg
    = InputChanged String              -- Entrée utilisateur modifiée
    | ExecuteButtonClicked             -- Clic sur le bouton "Exécuter"
    | ClearButtonClicked               -- Clic sur le bouton "Effacer"
    | LoadExample String               -- Charger un exemple prédéfini
    | AnimateButtonClicked             -- Clic sur le bouton "Animation"
    | AnimationTick                    -- Pas de temps d'animation
    | ResetAnimation                   -- Réinitialiser l'animation

-- ============================================================================
-- Fonctions
-- ============================================================================

{-|
  Fonction d'entrée du programme
  
  Type: Program () Model Msg
  
  Fonction: Point d'entrée du programme, combine les trois fonctions principales de l'architecture Elm
  
  Implémentation: Utilise Browser.element pour créer une application Web simple
-}
main : Program () Model Msg
main =
    Browser.element
        { init = \_ -> ( init, Cmd.none )
        , update = update
        , view = view
        , subscriptions = subscriptions
        }

{-| Fonction d'abonnement : lorsque l'animation est en cours, s'abonner aux événements temporels -}
subscriptions : Model -> Sub Msg
subscriptions model =
    case model.animationState of
        Animating _ _ ->
            Browser.Events.onAnimationFrame (\_ -> AnimationTick)  -- Mise à jour à chaque frame

        _ ->
            Sub.none

{-|
  Fonction d'initialisation
  
  Entrée: Aucune
  
  Sortie: Model - Modèle initial
  
  Fonction: Initialise l'état de l'application, définit les valeurs par défaut
  
  Implémentation: Retourne une entrée vide et l'état NotParsed
-}
init : Model
init =
    { input = ""
    , result = NotParsed
    , animationState = NotAnimating
    , animationCounter = 0
    }

{-|
  Fonction de mise à jour
  
  Entrée:
    - Msg - Message (action de l'utilisateur)
    - Model - Modèle actuel
  
  Sortie: Model - Nouveau modèle
  
  Fonction: Traite les messages, met à jour l'état du modèle
  
  Logique d'exécution:
  1. Faire correspondre le type de message:
     - InputChanged newInput:
       a. Mettre à jour le champ input avec newInput
       b. Réinitialiser result à NotParsed (car l'entrée a changé, le résultat précédent n'est plus valide)
       c. Retourner le nouveau modèle
     - ExecuteButtonClicked:
       a. Appeler Parser.read pour parser model.input
       b. Traiter le résultat du parsing:
          - Ok program: Définir result à ParsedOk program
          - Err error: Définir result à ParsedError error
       c. Retourner le nouveau modèle
-}
update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        InputChanged newInput ->
            ( { model | input = newInput, result = NotParsed, animationState = NotAnimating, animationCounter = 0 }
            , Cmd.none
            )

        ExecuteButtonClicked ->
            case read model.input of
                Ok program ->
                    ( { model | result = ParsedOk program, animationState = NotAnimating, animationCounter = 0 }
                    , Cmd.none
                    )

                Err error ->
                    ( { model | result = ParsedError error, animationState = NotAnimating, animationCounter = 0 }
                    , Cmd.none
                    )

        ClearButtonClicked ->
            ( { input = ""
              , result = NotParsed
              , animationState = NotAnimating
              , animationCounter = 0
              }
            , Cmd.none
            )

        LoadExample exampleCode ->
            ( { model
                | input = exampleCode
                , result = NotParsed
                , animationState = NotAnimating
                , animationCounter = 0
              }
            , Cmd.none
            )

        AnimateButtonClicked ->
            case model.result of
                ParsedOk program ->
                    let
                        stepCount = countSteps program
                    in
                    if stepCount > 0 then
                        ( { model | animationState = Animating 0 program, animationCounter = 0 }
                        , Cmd.none
                        )
                    else
                        ( model, Cmd.none )

                _ ->
                    ( model, Cmd.none )

        AnimationTick ->
            case model.animationState of
                Animating step program ->
                    let
                        totalSteps = countSteps program
                        newCounter = model.animationCounter + 1
                        framesPerStep = 3  -- Mettre à jour l'étape toutes les 3 frames (contrôle de la vitesse)
                    in
                    if step >= totalSteps then
                        ( { model | animationState = AnimationComplete, animationCounter = 0 }
                        , Cmd.none
                        )
                    else if newCounter >= framesPerStep then
                        ( { model | animationState = Animating (step + 1) program, animationCounter = 0 }
                        , Cmd.none
                        )
                    else
                        ( { model | animationCounter = newCounter }
                        , Cmd.none
                        )

                _ ->
                    ( model, Cmd.none )

        ResetAnimation ->
            case model.result of
                ParsedOk program ->
                    ( { model | animationState = NotAnimating, animationCounter = 0 }
                    , Cmd.none
                    )

                _ ->
                    ( { model | animationState = NotAnimating, animationCounter = 0 }
                    , Cmd.none
                    )

{-|
  Calculer le nombre d'étapes du programme (après dépliage de Repeat)
  
  Entrée: TurtleProgram - Programme pour lequel calculer le nombre d'étapes
  
  Sortie: Int - Nombre total d'étapes après dépliage du programme
  
  Fonction: Calcule le nombre total d'étapes après dépliage du programme, utilisé pour l'affichage de la progression de l'animation
  
  Logique d'exécution:
  1. Parcourir chaque instruction du programme
  2. Appeler countInstructionSteps sur chaque instruction pour calculer son nombre d'étapes
  3. Utiliser List.sum pour additionner le nombre d'étapes de toutes les instructions
-}
countSteps : TurtleProgram -> Int
countSteps program =
    List.sum (List.map countInstructionSteps program)

{-|
  Calculer le nombre d'étapes d'une instruction unique
  
  Entrée: Instruction - Instruction pour laquelle calculer le nombre d'étapes
  
  Sortie: Int - Nombre d'étapes de l'instruction (après dépliage de Repeat)
  
  Fonction: Calcule le nombre d'étapes d'une instruction unique après dépliage
  
  Logique d'exécution:
  1. Faire correspondre le type d'instruction:
     - Forward/Left/Right: Retourner 1 (chaque instruction compte pour 1 étape)
     - Repeat n innerInstructions:
       a. Calculer récursivement le nombre d'étapes des instructions internes
       b. Multiplier par le nombre de répétitions n
       c. Retourner le nombre total d'étapes
-}
countInstructionSteps : Instruction -> Int
countInstructionSteps instruction =
    case instruction of
        Forward _ -> 1
        Left _ -> 1
        Right _ -> 1
        Repeat n innerInstructions ->
            n * List.sum (List.map countInstructionSteps innerInstructions)

{-|
  Fonction de vue
  
  Entrée: Model - Modèle actuel
  
  Sortie: Html.Html Msg - Élément HTML
  
  Fonction: Rend l'interface utilisateur, affiche le contenu correspondant selon l'état du modèle
  
  Logique d'exécution:
  1. Créer le conteneur principal div (mise en page globale de l'application)
  2. Ajouter le titre: h1 "TcTurtle"
  3. Ajouter la zone de saisie:
     a. Étiquette: "Votre code TcTurtle :"
     b. Zone de texte (textarea): 
        - Liée à model.input
        - Écoute l'événement onInput
        - Définit le placeholder
        - Définit le nombre de lignes et de colonnes
     c. Bouton: "Exécuter"
        - Écoute l'événement onClick
  4. Ajouter la zone d'affichage des résultats:
     a. Faire correspondre model.result:
        - NotParsed: Afficher le texte d'invite ("Cliquez sur 'Exécuter' pour dessiner votre création")
        - ParsedOk program: 
          Appeler Draw.display program pour afficher le graphique SVG
        - ParsedError error: 
          Afficher les informations d'erreur (utiliser errorToString pour convertir en chaîne)
  5. Retourner la structure HTML complète
-}
view : Model -> Html Msg
view model =
    div
        [ style "padding" "0"
        , style "font-family" "'Segoe UI', 'Roboto', 'Helvetica Neue', Arial, sans-serif"
        , style "background" "linear-gradient(135deg, #667eea 0%, #764ba2 100%)"
        , style "min-height" "100vh"
        ]
        [ div
            [ style "max-width" "1200px"
            , style "margin" "0 auto"
            , style "background-color" "white"
            , style "box-shadow" "0 10px 40px rgba(0,0,0,0.2)"
            , style "min-height" "100vh"
            ]
            [ -- En-tête avec titre
              div
                [ style "background" "linear-gradient(135deg, #667eea 0%, #764ba2 100%)"
                , style "padding" "30px 40px"
                , style "color" "white"
                , style "box-shadow" "0 2px 10px rgba(0,0,0,0.1)"
                ]
                [ h1
                    [ style "margin" "0"
                    , style "font-size" "2.5em"
                    , style "font-weight" "300"
                    , style "letter-spacing" "2px"
                    ]
                    [ text "🐢 TcTurtle" ]
                , p
                    [ style "margin" "10px 0 0 0"
                    , style "opacity" "0.9"
                    , style "font-size" "1.1em"
                    ]
                    [ text "Dessinez avec des commandes simples" ]
                ]

            -- Zone principale
            , div [ style "padding" "40px" ]
                [ -- Section des exemples
                  div
                    [ style "margin-bottom" "30px"
                    , style "padding" "20px"
                    , style "background" "linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%)"
                    , style "border-radius" "10px"
                    , style "box-shadow" "0 2px 5px rgba(0,0,0,0.1)"
                    ]
                    [ h2
                        [ style "margin" "0 0 15px 0"
                        , style "color" "#333"
                        , style "font-size" "1.3em"
                        , style "font-weight" "400"
                        ]
                        [ text "📚 Exemples rapides" ]
                    , div
                        [ style "display" "flex"
                        , style "flex-wrap" "wrap"
                        , style "gap" "10px"
                        ]
                        [ exampleButton "Carré" "[Repeat 4 [Forward 50, Left 90]]"
                        , exampleButton "Cercle" "[Repeat 360 [Right 1, Forward 1]]"
                        , exampleButton "Triangle" "[Repeat 3 [Forward 60, Left 120]]"
                        , exampleButton "Fleur" "[Repeat 36 [Right 10, Repeat 8 [Forward 25, Left 45]]]"
                        , exampleButton "Étoile" "[Repeat 5 [Forward 80, Right 144]]"
                        , exampleButton "Ligne" "[Forward 100]"
                        ]

                    -- Note: La spirale nécessite une syntaxe spéciale, utilisons une version simplifiée
                    ]

                -- Zone de saisie
                , div
                    [ style "margin-bottom" "30px"
                    , style "padding" "25px"
                    , style "background" "#fafbfc"
                    , style "border-radius" "10px"
                    , style "box-shadow" "0 2px 8px rgba(0,0,0,0.08)"
                    ]
                    [ label
                        [ style "display" "block"
                        , style "margin-bottom" "10px"
                        , style "color" "#333"
                        , style "font-weight" "500"
                        , style "font-size" "1.1em"
                        ]
                        [ text "✏️ Votre code TcTurtle :" ]
                    , textarea
                        [ onInput InputChanged
                        , value model.input
                        , placeholder "[Forward 100, Repeat 4 [Forward 50, Left 90]]"
                        , rows 6
                        , style "width" "100%"
                        , style "font-family" "'Courier New', monospace"
                        , style "font-size" "14px"
                        , style "padding" "15px"
                        , style "border" "2px solid #e1e8ed"
                        , style "border-radius" "8px"
                        , style "box-sizing" "border-box"
                        , style "resize" "vertical"
                        , style "transition" "all 0.3s ease"
                        ]
                        []
                    , div
                        [ style "display" "flex"
                        , style "gap" "10px"
                        , style "margin-top" "15px"
                        ]
                        [ button
                            [ onClick ExecuteButtonClicked
                            , style "padding" "12px 30px"
                            , style "font-size" "16px"
                            , style "font-weight" "500"
                            , style "cursor" "pointer"
                            , style "background" "linear-gradient(135deg, #667eea 0%, #764ba2 100%)"
                            , style "color" "white"
                            , style "border" "none"
                            , style "border-radius" "8px"
                            , style "box-shadow" "0 4px 15px rgba(102, 126, 234, 0.4)"
                            , style "transition" "all 0.3s ease"
                            , style "flex" "1"
                            ]
                            [ text "▶️ Exécuter" ]
                        , button
                            [ onClick ClearButtonClicked
                            , style "padding" "12px 30px"
                            , style "font-size" "16px"
                            , style "font-weight" "500"
                            , style "cursor" "pointer"
                            , style "background" "#f5f7fa"
                            , style "color" "#667eea"
                            , style "border" "2px solid #667eea"
                            , style "border-radius" "8px"
                            , style "transition" "all 0.3s ease"
                            ]
                            [ text "🗑️ Effacer" ]
                        ]
                    -- Bouton d'animation (seulement si le programme est valide)
                    , case model.result of
                        ParsedOk program ->
                            let
                                isAnimating = 
                                    case model.animationState of
                                        Animating _ _ -> True
                                        _ -> False
                                
                                buttonText = 
                                    case model.animationState of
                                        Animating _ _ -> "⏸️ Pause"
                                        AnimationComplete -> "🔄 Rejouer"
                                        _ -> "▶️ Animation"
                            in
                            div
                                [ style "margin-top" "10px"
                                , style "display" "flex"
                                , style "gap" "10px"
                                ]
                                [ button
                                    [ onClick AnimateButtonClicked
                                    , style "padding" "12px 30px"
                                    , style "font-size" "16px"
                                    , style "font-weight" "500"
                                    , style "cursor" "pointer"
                                    , style "background" 
                                        (if isAnimating then
                                            "linear-gradient(135deg, #f093fb 0%, #f5576c 100%)"
                                         else
                                            "linear-gradient(135deg, #4facfe 0%, #00f2fe 100%)")
                                    , style "color" "white"
                                    , style "border" "none"
                                    , style "border-radius" "8px"
                                    , style "box-shadow" "0 4px 15px rgba(79, 172, 254, 0.4)"
                                    , style "transition" "all 0.3s ease"
                                    , style "flex" "1"
                                    ]
                                    [ text buttonText ]
                                , if isAnimating || model.animationState == AnimationComplete then
                                    button
                                        [ onClick ResetAnimation
                                        , style "padding" "12px 20px"
                                        , style "font-size" "16px"
                                        , style "font-weight" "500"
                                        , style "cursor" "pointer"
                                        , style "background" "#f5f7fa"
                                        , style "color" "#667eea"
                                        , style "border" "2px solid #667eea"
                                        , style "border-radius" "8px"
                                        , style "transition" "all 0.3s ease"
                                        ]
                                        [ text "⏹️ Arrêter" ]
                                  else
                                    text ""
                                ]
                        
                        _ ->
                            text ""
                    ]

                -- Zone de résultat
                , div
                    [ style "padding" "25px"
                    , style "background" "#ffffff"
                    , style "border-radius" "10px"
                    , style "box-shadow" "0 2px 8px rgba(0,0,0,0.08)"
                    , style "min-height" "500px"
                    , style "border" "2px dashed #e1e8ed"
                    ]
                    [ case model.result of
                        NotParsed ->
                            div
                                [ style "text-align" "center"
                                , style "padding" "100px 20px"
                                , style "color" "#95a5a6"
                                ]
                                [ div
                                    [ style "font-size" "4em"
                                    , style "margin-bottom" "20px"
                                    ]
                                    [ text "🎨" ]
                                , p
                                    [ style "font-size" "1.2em"
                                    , style "margin" "0"
                                    , style "font-style" "italic"
                                    ]
                                    [ text "Cliquez sur 'Exécuter' pour dessiner votre création" ]
                                ]

                        ParsedOk program ->
                            let
                                ( displayText, svgContent ) =
                                    case model.animationState of
                                        Animating step _ ->
                                            let
                                                totalSteps = countSteps program
                                                percentage = 
                                                    if totalSteps > 0 then
                                                        String.fromInt ((step * 100) // totalSteps)
                                                    else
                                                        "0"
                                            in
                                            ( "🎬 Animation en cours... " ++ percentage ++ "%"
                                            , displayPartial step program
                                            )
                                        
                                        AnimationComplete ->
                                            ( "✅ Animation terminée"
                                            , display program
                                            )
                                        
                                        _ ->
                                            ( "✅ Votre dessin :"
                                            , display program
                                            )
                            in
                            div []
                                [ div
                                    [ style "margin-bottom" "20px"
                                    , style "padding" "15px"
                                    , style "background" "linear-gradient(135deg, #a8edea 0%, #fed6e3 100%)"
                                    , style "border-radius" "8px"
                                    , style "color" "#2c3e50"
                                    , style "font-weight" "500"
                                    ]
                                    [ text displayText ]
                                , svgContent
                                ]

                        ParsedError error ->
                            div
                                [ style "padding" "20px"
                                , style "background" "linear-gradient(135deg, #ffecd2 0%, #fcb69f 100%)"
                                , style "border-radius" "8px"
                                , style "border-left" "5px solid #e74c3c"
                                , style "box-shadow" "0 2px 10px rgba(231, 76, 60, 0.2)"
                                ]
                                [ div
                                    [ style "display" "flex"
                                    , style "align-items" "center"
                                    , style "gap" "10px"
                                    , style "margin-bottom" "10px"
                                    ]
                                    [ span [ style "font-size" "1.5em" ] [ text "⚠️" ]
                                    , span
                                        [ style "font-size" "1.2em"
                                        , style "font-weight" "600"
                                        , style "color" "#c0392b"
                                        ]
                                        [ text "Erreur de syntaxe" ]
                                    ]
                                , div
                                    [ style "color" "#2c3e50"
                                    , style "font-size" "1em"
                                    , style "line-height" "1.6"
                                    ]
                                    [ text (errorToStringFr error) ]
                                ]
                    ]
                ]
            ]
        ]


{-| Fonction auxiliaire pour créer un bouton d'exemple -}
exampleButton : String -> String -> Html Msg
exampleButton label exampleCode =
    button
        [ onClick (LoadExample exampleCode)
        , style "padding" "10px 20px"
        , style "font-size" "14px"
        , style "cursor" "pointer"
        , style "background" "white"
        , style "color" "#667eea"
        , style "border" "2px solid #667eea"
        , style "border-radius" "6px"
        , style "transition" "all 0.3s ease"
        , style "font-weight" "500"
        ]
        [ text label ]

{-|
  Fonction de conversion d'erreur en chaîne
  
  Entrée: ParseError - Erreur de parsing
  
  Sortie: String - Chaîne de description de l'erreur
  
  Fonction: Convertit le type d'erreur en description d'erreur conviviale pour l'utilisateur
  
  Logique d'exécution:
  1. Faire correspondre le type d'erreur:
     - SyntaxError msg: Retourner "Erreur de syntaxe : " ++ msg
     - UnexpectedEnd: Retourner "Programme incomplet, il manque probablement des crochets"
     - InvalidNumber str: Retourner "Nombre invalide : " ++ str
     - UnknownInstruction str: Retourner "Instruction inconnue : " ++ str
-}
errorToString : ParseError -> String
errorToString error =
    case error of
        SyntaxError msg ->
            "Erreur de syntaxe : " ++ msg

        UnexpectedEnd ->
            "Programme incomplet, il manque probablement des crochets"

        InvalidNumber str ->
            "Nombre invalide : " ++ str

        UnknownInstruction str ->
            "Instruction inconnue : " ++ str


{-| Version française de la fonction errorToString -}
errorToStringFr : ParseError -> String
errorToStringFr error =
    case error of
        SyntaxError msg ->
            "Erreur de syntaxe : " ++ msg

        UnexpectedEnd ->
            "Programme incomplet, il manque probablement des crochets"

        InvalidNumber str ->
            "Nombre invalide : " ++ str

        UnknownInstruction str ->
            "Instruction inconnue : " ++ str
