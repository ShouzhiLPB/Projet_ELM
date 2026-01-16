@echo off
chcp 65001 >nul
echo Compilation du programme Elm en cours...
echo.

REM Vider temporairement les dépendances de test
powershell -Command "$content = Get-Content elm.json -Raw | ConvertFrom-Json; $content.'test-dependencies'.direct = @{}; $content | ConvertTo-Json -Depth 10 | Set-Content elm.json"

REM Compiler le programme principal
elm make src/Main.elm --output=Main.js

REM Restaurer les dépendances de test
powershell -Command "$content = Get-Content elm.json -Raw | ConvertFrom-Json; $content.'test-dependencies'.direct = @{'elm-explorations/test' = '1.2.2'}; $content | ConvertTo-Json -Depth 10 | Set-Content elm.json"

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ✅ Compilation réussie ! Main.js a été généré.
    echo.
) else (
    echo.
    echo ❌ La compilation a échoué, veuillez vérifier les messages d'erreur.
    echo.
)

pause
