module MainTests exposing (..)

{-|
  Tests unitaires du module Main

  Les tests couvrent les fonctionnalités de l'architecture Elm du module Main, y compris la fonction update, etc.
-}

import Expect
import Test exposing (..)
import Main exposing (Model, Msg(..), ParseResult(..), AnimationState(..), update, init, errorToString)
import TurtleParser exposing (ParseError(..), read)

-- ============================================================================
-- Fonctions auxiliaires et données de test
-- ============================================================================

{-|
  Constante de modèle initial
  
  État initial utilisé pour les tests
-}
initialModel : Model
initialModel =
    init

{-|
  Exemple de chaîne de programme valide
-}
validProgramString : String
validProgramString =
    "[Forward 100, Left 90]"

{-|
  Exemple de chaîne de programme invalide
-}
invalidProgramString : String
invalidProgramString =
    "[Forward"

-- ============================================================================
-- Cas de test
-- ============================================================================

{-|
  Tester la fonction init
  
  Objectif du test: Vérifier que la fonction init retourne le modèle initial correct
  Résultat attendu: { input = "", result = NotParsed }
-}
testInit : Test
testInit =
    test "init retourne le modèle initial correct" <|
        \_ ->
            init
                |> Expect.equal { input = "", result = NotParsed, animationState = NotAnimating, animationCounter = 0 }

{-|
  Tester le message update InputChanged
  
  Objectif du test: Vérifier que lorsque l'entrée utilisateur change, le modèle est correctement mis à jour
  Résultat attendu:
    - Le champ input est mis à jour avec la nouvelle entrée
    - result est réinitialisé à NotParsed
-}
testUpdateInputChanged : Test
testUpdateInputChanged =
    test "update InputChanged met à jour input et réinitialise result" <|
        \_ ->
            let
                newInput = "test input"
                updatedModel = update (InputChanged newInput) initialModel
            in
            case updatedModel of
                ( newModel, _ ) ->
                    newModel
                        |> Expect.equal
                            { input = newInput
                            , result = NotParsed
                            , animationState = NotAnimating
                            , animationCounter = 0
                            }

{-|
  Tester le message update ExecuteButtonClicked (cas de succès)
  
  Objectif du test: Vérifier que lorsque le parsing réussit, le modèle est correctement mis à jour
  Résultat attendu:
    - input reste inchangé
    - result est défini à ParsedOk program
-}
testUpdateExecuteButtonClickedSuccess : Test
testUpdateExecuteButtonClickedSuccess =
    test "update ExecuteButtonClicked parsing réussi" <|
        \_ ->
            let
                model = { input = validProgramString, result = NotParsed, animationState = NotAnimating, animationCounter = 0 }
                updatedModel = update ExecuteButtonClicked model
                
                expectedResult = read validProgramString
            in
            case expectedResult of
                Ok program ->
                    Tuple.first updatedModel
                        |> Expect.equal
                            { input = validProgramString
                            , result = ParsedOk program
                            , animationState = NotAnimating
                            , animationCounter = 0
                            }
                
                Err _ ->
                    Expect.fail "Les données de test devraient être parsées avec succès"

{-|
  Tester le message update ExecuteButtonClicked (cas d'échec)
  
  Objectif du test: Vérifier que lorsque le parsing échoue, le modèle est correctement mis à jour
  Résultat attendu:
    - input reste inchangé
    - result est défini à ParsedError error
-}
testUpdateExecuteButtonClickedFailure : Test
testUpdateExecuteButtonClickedFailure =
    test "update ExecuteButtonClicked parsing échoué" <|
        \_ ->
            let
                model = { input = invalidProgramString, result = NotParsed, animationState = NotAnimating, animationCounter = 0 }
                updatedModel = update ExecuteButtonClicked model
                
                expectedResult = read invalidProgramString
            in
            case expectedResult of
                Err error ->
                    Tuple.first updatedModel
                        |> Expect.equal
                            { input = invalidProgramString
                            , result = ParsedError error
                            , animationState = NotAnimating
                            , animationCounter = 0
                            }
                
                Ok _ ->
                    Expect.fail "Les données de test devraient échouer au parsing"

{-|
  Tester la fonction errorToString - SyntaxError
  
  Objectif du test: Vérifier que SyntaxError est correctement converti en chaîne
  Résultat attendu: "Erreur de syntaxe : " + message d'erreur
-}
testErrorToStringSyntaxError : Test
testErrorToStringSyntaxError =
    test "errorToString SyntaxError" <|
        \_ ->
            errorToString (SyntaxError "test error")
                |> Expect.equal "Erreur de syntaxe : test error"

{-|
  Tester la fonction errorToString - UnexpectedEnd
  
  Objectif du test: Vérifier que UnexpectedEnd est correctement converti en chaîne
  Résultat attendu: "Programme incomplet, il manque probablement des crochets"
-}
testErrorToStringUnexpectedEnd : Test
testErrorToStringUnexpectedEnd =
    test "errorToString UnexpectedEnd" <|
        \_ ->
            errorToString UnexpectedEnd
                |> Expect.equal "Programme incomplet, il manque probablement des crochets"

{-|
  Tester la fonction errorToString - InvalidNumber
  
  Objectif du test: Vérifier que InvalidNumber est correctement converti en chaîne
  Résultat attendu: "Nombre invalide : " + chaîne de nombre
-}
testErrorToStringInvalidNumber : Test
testErrorToStringInvalidNumber =
    test "errorToString InvalidNumber" <|
        \_ ->
            errorToString (InvalidNumber "abc")
                |> Expect.equal "Nombre invalide : abc"

{-|
  Tester la fonction errorToString - UnknownInstruction
  
  Objectif du test: Vérifier que UnknownInstruction est correctement converti en chaîne
  Résultat attendu: "Instruction inconnue : " + nom de l'instruction
-}
testErrorToStringUnknownInstruction : Test
testErrorToStringUnknownInstruction =
    test "errorToString UnknownInstruction" <|
        \_ ->
            errorToString (UnknownInstruction "Jump")
                |> Expect.equal "Instruction inconnue : Jump"

{-|
  Tester le clic sur le bouton d'animation
-}
testAnimateButtonClicked : Test
testAnimateButtonClicked =
    test "Test de clic sur le bouton d'animation" <|
        \_ ->
            let
                model = { input = validProgramString, result = ParsedOk (read validProgramString |> Result.withDefault []), animationState = NotAnimating, animationCounter = 0 }
                updatedModel = update AnimateButtonClicked model
            in
            case updatedModel of
                ( newModel, _ ) ->
                    case newModel.result of
                        ParsedOk _ ->
                            case newModel.animationState of
                                Animating _ _ ->
                                    Expect.pass
                                _ ->
                                    Expect.fail "L'état d'animation devrait être Animating"
                        _ ->
                            Expect.fail "Devrait avoir un programme parsé avec succès"

{-|
  Tester l'incrémentation de l'animation
-}
testAnimationTick : Test
testAnimationTick =
    test "Test d'incrémentation de l'animation" <|
        \_ ->
            let
                program = read validProgramString |> Result.withDefault []
                model = { input = validProgramString, result = ParsedOk program, animationState = Animating 0 program, animationCounter = 0 }
                updatedModel = update AnimationTick model
            in
            case updatedModel of
                ( newModel, _ ) ->
                    case newModel.animationState of
                        Animating _ _ ->
                            -- animationCounter应该递增（从0变成1）
                            newModel.animationCounter
                                |> Expect.equal 1
                        _ ->
                            Expect.fail "L'animation devrait continuer"

{-|
  Tester la réinitialisation de l'animation
-}
testResetAnimation : Test
testResetAnimation =
    test "Test de réinitialisation de l'animation" <|
        \_ ->
            let
                program = read validProgramString |> Result.withDefault []
                model = { input = validProgramString, result = ParsedOk program, animationState = AnimationComplete, animationCounter = 10 }
                updatedModel = update ResetAnimation model
            in
            case updatedModel of
                ( newModel, _ ) ->
                    newModel.animationState
                        |> Expect.equal NotAnimating

{-|
  Tester le chargement d'exemple
-}
testLoadExample : Test
testLoadExample =
    test "Test de chargement d'exemple" <|
        \_ ->
            let
                exampleCode = "[Forward 100]"
                model = initialModel
                updatedModel = update (LoadExample exampleCode) model
            in
            case updatedModel of
                ( newModel, _ ) ->
                    newModel.input
                        |> Expect.equal exampleCode

{-|
  Tester le bouton d'effacement
-}
testClearButtonClicked : Test
testClearButtonClicked =
    test "Test du bouton d'effacement" <|
        \_ ->
            let
                model = { input = "test code", result = ParsedOk [], animationState = Animating 0 [], animationCounter = 5 }
                updatedModel = update ClearButtonClicked model
            in
            case updatedModel of
                ( newModel, _ ) ->
                    newModel.input
                        |> Expect.equal ""

-- ============================================================================
-- Suite de tests
-- ============================================================================

{-|
  Suite de tous les tests
  
  Agrège tous les tests du module Main
-}
suite : Test
suite =
    describe "Suite de tests Main"
        [ testInit
        , testUpdateInputChanged
        , testUpdateExecuteButtonClickedSuccess
        , testUpdateExecuteButtonClickedFailure
        , testErrorToStringSyntaxError
        , testErrorToStringUnexpectedEnd
        , testErrorToStringInvalidNumber
        , testErrorToStringUnknownInstruction
        , testAnimateButtonClicked
        , testAnimationTick
        , testResetAnimation
        , testLoadExample
        , testClearButtonClicked
        ]
