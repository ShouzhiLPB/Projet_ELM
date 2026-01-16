module TestMain exposing (..)

{-|
  Fichier d'entrée principal des tests

  Ce fichier agrège tous les modules de test, servant de point d'entrée pour elm-test.
-}

import Test exposing (Test, describe)
import TurtleParserTests
import DrawTests
import MainTests


{-|
  Agrégation de tous les tests
  
  Combine les suites de tous les modules de test ensemble
-}
allTests : Test
allTests =
    describe "Suite de tests du projet TcTurtle"
        [ TurtleParserTests.suite
        , DrawTests.suite
        , MainTests.suite
        ]
