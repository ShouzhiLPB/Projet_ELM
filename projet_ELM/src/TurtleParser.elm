module TurtleParser exposing (read, Instruction(..), TurtleProgram, ParseError(..))

{-|
  Module de parsing du langage TcTurtle

  Ce module est responsable du parsing des chaînes de code TcTurtle en structures de données de programme.
  
  Types exportés :
  - Instruction: Type d'instruction (Forward, Left, Right, Repeat)
  - Program: Type de programme (liste d'instructions)
  - ParseError: Type d'erreur de parsing
  
  Fonctions exportées :
  - read: Fonction principale de parsing, convertit une chaîne en programme
-}

import Parser as ParserLib exposing (Parser, (|.), (|=), succeed, symbol, int, spaces, oneOf, andThen, end, lazy, run, DeadEnd)

-- ============================================================================
-- Définitions de types
-- ============================================================================

{-|
  Type d'instruction
  
  Représente les quatre types d'instructions du langage TcTurtle :
  - Forward Int: Instruction d'avancement, paramètre est la distance (entier)
  - Left Int: Instruction de rotation à gauche, paramètre est l'angle (entier, degrés)
  - Right Int: Instruction de rotation à droite, paramètre est l'angle (entier, degrés)
  - Repeat Int (List Instruction): Instruction de répétition, paramètres sont le nombre de fois et la liste d'instructions à répéter
-}
type Instruction
    = Forward Int      -- Instruction d'avancement, paramètre est la distance (entier)
    | Left Int        -- Instruction de rotation à gauche, paramètre est l'angle (entier, degrés)
    | Right Int       -- Instruction de rotation à droite, paramètre est l'angle (entier, degrés)
    | Repeat Int (List Instruction)  -- Instruction de répétition, paramètres sont le nombre de fois et la liste d'instructions

{-|
  Type de programme (TurtleProgram, pour éviter les conflits avec Browser.Program)
  
  Un programme est une liste d'instructions.
-}
type alias TurtleProgram =
    List Instruction

{-|
  Type d'erreur de parsing
  
  Représente les différents types d'erreurs qui peuvent survenir pendant le parsing :
  - SyntaxError String: Erreur de syntaxe, contient la description de l'erreur
  - UnexpectedEnd: Fin inattendue (par exemple, crochet droit manquant)
  - InvalidNumber String: Nombre invalide, contient la chaîne invalide
  - UnknownInstruction String: Instruction inconnue, contient le nom de l'instruction
-}
type ParseError
    = SyntaxError String      -- Erreur de syntaxe, contient la description de l'erreur
    | UnexpectedEnd           -- Fin inattendue (par exemple, crochet droit manquant)
    | InvalidNumber String    -- Nombre invalide, contient la chaîne invalide
    | UnknownInstruction String  -- Instruction inconnue, contient le nom de l'instruction


-- ============================================================================
-- Fonctions exportées
-- ============================================================================

{-|
  Fonction principale de parsing
  
  Entrée: String - Chaîne de code TcTurtle (par exemple: "[Forward 100, Left 90]")
  Sortie: Result ParseError Program
    - Ok Program: Parsing réussi, retourne le programme
    - Err ParseError: Parsing échoué, retourne les informations d'erreur
  
  Fonction: Parse une chaîne de programme TcTurtle complète, la convertit en structure de données de programme
  
  Logique d'exécution:
  1. Appeler le parser parseProgram pour parser la chaîne
  2. Utiliser Parser.run pour exécuter le parsing
  3. Traiter le résultat:
     - Si réussi, retourner Ok program
     - Si échoué, convertir les informations d'erreur du Parser en type ParseError et retourner
-}
read : String -> Result ParseError TurtleProgram
read input =
    case ParserLib.run parseProgram input of
        Ok program ->
            Ok program

        Err deadEnds ->
            Err (convertParserError deadEnds)


-- ============================================================================
-- Fonctions internes (non exportées)
-- ============================================================================

{-|
  Parser un programme complet
  
  Type: Parser Program - Type Parser Elm
  
  Fonction: Parse une liste d'instructions enveloppée dans des crochets
  
  Logique d'exécution:
  1. Parser le token "["
  2. Ignorer les espaces
  3. Parser la liste d'instructions (parseInstructionList)
  4. Ignorer les espaces
  5. Parser le token "]"
  6. Retourner la liste d'instructions
-}
parseProgram : Parser TurtleProgram
parseProgram =
    succeed identity
        |. symbol "["
        |. spaces
        |= parseInstructionList
        |. spaces
        |. symbol "]"


{-|
  Parser une liste d'instructions
  
  Type: Parser (List Instruction)
  
  Fonction: Parse une liste d'instructions séparées par des virgules
  
  Logique d'exécution:
  1. Utiliser oneOf pour essayer deux cas:
     - Cas 1: Au moins une instruction (appeler parseInstructionListNonEmpty)
     - Cas 2: Liste vide (retourner [])
  2. Retourner la liste d'instructions parsée
-}
parseInstructionList : Parser (List Instruction)
parseInstructionList =
    oneOf
        [ parseInstructionListNonEmpty  -- 非空列表
        , succeed []                    -- 空列表
        ]


{-|
  Parser une liste d'instructions non vide
  
  Type: Parser (List Instruction)
  
  Fonction: Parse une liste d'instructions contenant au moins une instruction
  
  Logique d'exécution:
  1. Parser la première instruction (parseInstruction)
  2. Essayer de parser la partie restante:
     - Utiliser andThen pour traiter le suffixe optionnel
     - S'il y a un token ",", parser récursivement la liste d'instructions restante
     - Sinon, retourner une liste contenant uniquement la première instruction
  3. Fusionner la première instruction et les instructions restantes
-}
parseInstructionListNonEmpty : Parser (List Instruction)
parseInstructionListNonEmpty =
    parseInstruction
        |. spaces
        |> andThen
            (\first ->
                oneOf
                    [ succeed (\rest -> first :: rest)
                        |. symbol ","
                        |. spaces
                        |= parseInstructionListNonEmpty
                    , succeed [ first ]
                    ]
            )


{-|
  Parser une instruction unique
  
  Type: Parser Instruction
  
  Fonction: Parse une instruction unique (l'une de Forward, Left, Right, Repeat)
  
  Logique d'exécution:
  1. Utiliser oneOf pour essayer successivement de parser les quatre types d'instructions:
     - Forward: Parser le token "Forward", ignorer les espaces, parser un entier, retourner Forward n
     - Left: Parser le token "Left", ignorer les espaces, parser un entier, retourner Left n
     - Right: Parser le token "Right", ignorer les espaces, parser un entier, retourner Right n
     - Repeat: Parser le token "Repeat", ignorer les espaces, parser un entier (nombre de fois), ignorer les espaces,
               parser le token "[", parser récursivement la liste d'instructions, parser le token "]", retourner Repeat n instructions
  2. Retourner la première instruction correspondante
-}
parseInstruction : Parser Instruction
parseInstruction =
    oneOf
        [ parseForward
        , parseLeft
        , parseRight
        , parseRepeat
        ]


{-|
  Parser l'instruction Forward
  
  Type: Parser Instruction
  
  Fonction: Parse une instruction au format "Forward n"
  
  Logique d'exécution:
  1. Parser le token "Forward"
  2. Ignorer les espaces
  3. Parser un entier (distance)
  4. Retourner Forward n
-}
parseForward : Parser Instruction
parseForward =
    succeed Forward
        |. symbol "Forward"
        |. spaces
        |= int


{-|
  Parser l'instruction Left
  
  Type: Parser Instruction
  
  Fonction: Parse une instruction au format "Left n"
  
  Logique d'exécution:
  1. Parser le token "Left"
  2. Ignorer les espaces
  3. Parser un entier (angle)
  4. Retourner Left n
-}
parseLeft : Parser Instruction
parseLeft =
    succeed Left
        |. symbol "Left"
        |. spaces
        |= int


{-|
  Parser l'instruction Right
  
  Type: Parser Instruction
  
  Fonction: Parse une instruction au format "Right n"
  
  Logique d'exécution:
  1. Parser le token "Right"
  2. Ignorer les espaces
  3. Parser un entier (angle)
  4. Retourner Right n
-}
parseRight : Parser Instruction
parseRight =
    succeed Right
        |. symbol "Right"
        |. spaces
        |= int


{-|
  Parser l'instruction Repeat
  
  Type: Parser Instruction
  
  Fonction: Parse une instruction au format "Repeat n [instructions]"
  
  Logique d'exécution:
  1. Parser le token "Repeat"
  2. Ignorer les espaces
  3. Parser un entier (nombre de répétitions)
  4. Ignorer les espaces
  5. Parser le token "["
  6. Ignorer les espaces
  7. Parser récursivement la liste d'instructions (parseInstructionList)
  8. Ignorer les espaces
  9. Parser le token "]"
  10. Retourner Repeat n instructions
-}
parseRepeat : Parser Instruction
parseRepeat =
    succeed Repeat
        |. symbol "Repeat"
        |. spaces
        |= int
        |. spaces
        |. symbol "["
        |. spaces
        |= lazy (\_ -> parseInstructionList)
        |. spaces
        |. symbol "]"


{-|
  Convertir les erreurs du Parser en ParseError
  
  Entrée: List DeadEnd - Liste d'erreurs générées par le package Parser
  Sortie: ParseError - Type d'erreur que nous avons défini
  
  Fonction: Convertit les informations d'erreur du package Parser en notre type ParseError
  
  Logique d'exécution:
  1. Vérifier le type d'erreur:
     - Si on attendait un symbole mais qu'il n'a pas été trouvé, c'est probablement une erreur de syntaxe
     - Si c'est une fin inattendue, retourner UnexpectedEnd
     - Si l'analyse d'un entier a échoué, retourner InvalidNumber
     - Sinon retourner SyntaxError
  2. Retourner le ParseError correspondant
-}
convertParserError : List DeadEnd -> ParseError
convertParserError deadEnds =
    case deadEnds of
        [] ->
            SyntaxError "Erreur de parsing inconnue"

        deadEnd :: _ ->
            case deadEnd.problem of
                ParserLib.ExpectingEnd ->
                    UnexpectedEnd

                ParserLib.ExpectingSymbol sym ->
                    SyntaxError ("Symbole attendu : " ++ sym)

                ParserLib.ExpectingInt ->
                    InvalidNumber "Entier invalide"

                ParserLib.ExpectingNumber ->
                    InvalidNumber "Nombre invalide"

                ParserLib.ExpectingFloat ->
                    InvalidNumber "Nombre décimal invalide"

                ParserLib.ExpectingVariable ->
                    UnknownInstruction "Instruction inconnue"

                _ ->
                    SyntaxError "Erreur de syntaxe"
