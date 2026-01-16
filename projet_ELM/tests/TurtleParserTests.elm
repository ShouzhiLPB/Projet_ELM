module TurtleParserTests exposing (..)

{-|
  Tests unitaires du module TurtleParser

  Les tests couvrent toutes les fonctionnalités de parsing, garantissant le parsing correct de divers codes TcTurtle.
-}

import Expect
import Test exposing (..)
import TurtleParser exposing (Instruction(..), read, TurtleProgram, ParseError(..))

-- ============================================================================
-- Cas de test
-- ============================================================================

{-|
  Test de parsing de l'instruction Forward
  
  Objectif du test: Vérifier que le code au format "[Forward 100]" peut être correctement parsé
  Résultat attendu: Ok [Forward 100]
-}
testParseForward : Test
testParseForward =
    test "Parser l'instruction Forward" <|
        \_ ->
            read "[Forward 100]"
                |> Expect.equal (Ok [Forward 100])

{-|
  Test de parsing de l'instruction Left
  
  Objectif du test: Vérifier que le code au format "[Left 90]" peut être correctement parsé
  Résultat attendu: Ok [Left 90]
-}
testParseLeft : Test
testParseLeft =
    test "Parser l'instruction Left" <|
        \_ ->
            read "[Left 90]"
                |> Expect.equal (Ok [Left 90])

{-|
  Test de parsing de l'instruction Right
  
  Objectif du test: Vérifier que le code au format "[Right 45]" peut être correctement parsé
  Résultat attendu: Ok [Right 45]
-}
testParseRight : Test
testParseRight =
    test "Parser l'instruction Right" <|
        \_ ->
            read "[Right 45]"
                |> Expect.equal (Ok [Right 45])

{-|
  Test de parsing de l'instruction Repeat
  
  Objectif du test: Vérifier que le code au format "[Repeat 4 [Forward 50]]" peut être correctement parsé
  Résultat attendu: Ok [Repeat 4 [Forward 50]]
-}
testParseRepeat : Test
testParseRepeat =
    test "Parser l'instruction Repeat" <|
        \_ ->
            read "[Repeat 4 [Forward 50]]"
                |> Expect.equal (Ok [Repeat 4 [Forward 50]])

{-|
  Test de parsing de plusieurs instructions
  
  Objectif du test: Vérifier que le code contenant plusieurs instructions peut être correctement parsé
  Résultat attendu: Ok [Forward 100, Left 90]
-}
testParseMultipleInstructions : Test
testParseMultipleInstructions =
    test "Parser plusieurs instructions" <|
        \_ ->
            read "[Forward 100, Left 90]"
                |> Expect.equal (Ok [Forward 100, Left 90])

{-|
  Test de parsing de Repeat imbriqué
  
  Objectif du test: Vérifier que les instructions Repeat imbriquées peuvent être correctement parsées
  Résultat attendu: Ok [Repeat 2 [Repeat 2 [Forward 10]]]
-}
testParseNestedRepeat : Test
testParseNestedRepeat =
    test "Parser Repeat imbriqué" <|
        \_ ->
            read "[Repeat 2 [Repeat 2 [Forward 10]]]"
                |> Expect.equal (Ok [Repeat 2 [Repeat 2 [Forward 10]]])

{-|
  Test de parsing d'un programme vide
  
  Objectif du test: Vérifier que le programme vide "[]" peut être correctement parsé
  Résultat attendu: Ok []
-}
testParseEmpty : Test
testParseEmpty =
    test "Parser un programme vide" <|
        \_ ->
            read "[]"
                |> Expect.equal (Ok [])

{-|
  Test de parsing d'un programme complexe
  
  Objectif du test: Vérifier qu'un programme complexe contenant plusieurs types d'instructions peut être correctement parsé
  Résultat attendu: Programme correctement parsé
-}
testParseComplex : Test
testParseComplex =
    test "Parser un programme complexe" <|
        \_ ->
            read "[Forward 100, Repeat 4 [Forward 50, Left 90], Forward 100]"
                |> Expect.equal
                    (Ok
                        [ Forward 100
                        , Repeat 4 [Forward 50, Left 90]
                        , Forward 100
                        ]
                    )

{-|
  Test de parsing d'erreur de syntaxe
  
  Objectif du test: Vérifier qu'une erreur est retournée lors du parsing d'un code avec erreur de syntaxe
  Résultat attendu: Err (SyntaxError ...) ou erreur similaire
-}
testParseSyntaxError : Test
testParseSyntaxError =
    test "Parser une erreur de syntaxe" <|
        \_ ->
            read "[Forward"
                |> Expect.err

{-|
  Test de parsing de crochet manquant
  
  Objectif du test: Vérifier qu'une erreur est retournée lors du parsing d'un code avec crochet droit manquant
  Résultat attendu: Err UnexpectedEnd ou erreur similaire
-}
testParseMissingBracket : Test
testParseMissingBracket =
    test "Parser un crochet manquant" <|
        \_ ->
            read "[Forward 100"
                |> Expect.err

{-|
  Test de parsing de nombre invalide
  
  Objectif du test: Vérifier qu'une erreur est retournée lors du parsing d'un code contenant un nombre invalide
  Résultat attendu: Err (InvalidNumber ...)
  
  Note: En raison du comportement du Parser, il peut ne pas être possible de tester directement InvalidNumber, car le Parser peut échouer directement lorsqu'il rencontre un non-nombre
-}
testParseInvalidNumber : Test
testParseInvalidNumber =
    test "Parser un nombre invalide" <|
        \_ ->
            read "[Forward abc]"
                |> Expect.err

{-|
  Test de parsing d'instruction inconnue
  
  Objectif du test: Vérifier qu'une erreur est retournée lors du parsing d'un code contenant une instruction inconnue
  Résultat attendu: Err (UnknownInstruction ...) ou SyntaxError
  
  Note: Selon le comportement réel du Parser, il peut retourner SyntaxError au lieu de UnknownInstruction
-}
testParseUnknownInstruction : Test
testParseUnknownInstruction =
    test "Parser une instruction inconnue" <|
        \_ ->
            read "[Jump 100]"
                |> Expect.err


-- ============================================================================
-- Suite de tests
-- ============================================================================

{-|
  Suite de tous les tests
  
  Combine tous les tests ensemble pour faciliter l'exécution
-}
suite : Test
suite =
    describe "Suite de tests TurtleParser"
        [ testParseForward
        , testParseLeft
        , testParseRight
        , testParseRepeat
        , testParseMultipleInstructions
        , testParseNestedRepeat
        , testParseEmpty
        , testParseComplex
        , testParseSyntaxError
        , testParseMissingBracket
        , testParseInvalidNumber
        , testParseUnknownInstruction
        ]
