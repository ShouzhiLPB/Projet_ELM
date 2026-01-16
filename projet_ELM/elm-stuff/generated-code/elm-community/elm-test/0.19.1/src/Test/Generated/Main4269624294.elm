module Test.Generated.Main4269624294 exposing (main)

import TurtleParserTests
import TestMain
import MainTests
import DrawTests

import Test.Reporter.Reporter exposing (Report(..))
import Console.Text exposing (UseColor(..))
import Test.Runner.Node
import Test

main : Test.Runner.Node.TestProgram
main =
    [     Test.describe "TurtleParserTests" [TurtleParserTests.testParseMissingBracket,
    TurtleParserTests.testParseLeft,
    TurtleParserTests.testParseMultipleInstructions,
    TurtleParserTests.testParseRight,
    TurtleParserTests.testParseEmpty,
    TurtleParserTests.testParseInvalidNumber,
    TurtleParserTests.testParseRepeat,
    TurtleParserTests.testParseSyntaxError,
    TurtleParserTests.testParseForward,
    TurtleParserTests.testParseComplex,
    TurtleParserTests.testParseUnknownInstruction,
    TurtleParserTests.suite,
    TurtleParserTests.testParseNestedRepeat],     Test.describe "TestMain" [TestMain.allTests],     Test.describe "MainTests" [MainTests.testUpdateExecuteButtonClickedSuccess,
    MainTests.testErrorToStringInvalidNumber,
    MainTests.testErrorToStringUnexpectedEnd,
    MainTests.testLoadExample,
    MainTests.testErrorToStringUnknownInstruction,
    MainTests.testInit,
    MainTests.testAnimateButtonClicked,
    MainTests.testAnimationTick,
    MainTests.testResetAnimation,
    MainTests.testUpdateInputChanged,
    MainTests.suite,
    MainTests.testClearButtonClicked,
    MainTests.testErrorToStringSyntaxError,
    MainTests.testUpdateExecuteButtonClickedFailure],     Test.describe "DrawTests" [DrawTests.testDisplayPartial,
    DrawTests.testExecuteForward,
    DrawTests.testDisplayCircle,
    DrawTests.testFlattenProgram,
    DrawTests.testExecuteLeft,
    DrawTests.testDisplaySquare,
    DrawTests.testDisplaySingleLine,
    DrawTests.suite,
    DrawTests.testExecuteRepeat,
    DrawTests.testExecuteRight,
    DrawTests.testDisplayEmpty] ]
        |> Test.concat
        |> Test.Runner.Node.run { runs = Nothing, report = (ConsoleReport UseColor), seed = 220306064950337, processes = 16, paths = ["E:\\1项目\\elm\\projet\\projetA\\tests\\DrawTests.elm","E:\\1项目\\elm\\projet\\projetA\\tests\\MainTests.elm","E:\\1项目\\elm\\projet\\projetA\\tests\\TestMain.elm","E:\\1项目\\elm\\projet\\projetA\\tests\\TurtleParserTests.elm"]}