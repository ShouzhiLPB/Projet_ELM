# Guide de démarrage rapide du projet TcTurtle

> Si vous avez déjà installé Elm et Node.js et souhaitez exécuter rapidement le projet, c'est ici !

---

## 🚀 Démarrage rapide

### ⚠️ Important : Configurer d'abord l'environnement PowerShell (nécessaire à chaque ouverture d'un nouveau PowerShell)

Si la commande Elm n'est pas trouvée, exécutez dans PowerShell :

```powershell
$env:Path = $env:Path + ";E:\ProgramFiles_E\0.19.1\bin"
```

**Vérifier le succès** :
```powershell
elm --version
```

**Exemple de succès** :
```
PS C:\Users\Francois> $env:Path = $env:Path + ";E:\ProgramFiles_E\0.19.1\bin"
PS C:\Users\Francois> elm --version
0.19.1
```

Si la version s'affiche (comme `0.19.1`), la configuration est réussie ! ✅

**Note** : Ce paramètre n'est valide que dans la fenêtre PowerShell actuelle, il doit être réinitialisé après fermeture.

---

### 1. Accéder au répertoire du projet
```powershell
cd E:\1项目\elm\projet\projetA
```

Ou utiliser des guillemets (si le chemin contient des caractères spéciaux) :
```powershell
cd "E:\1项目\elm\projet\projetA"
```

### 2. Compiler le projet

**Méthode recommandée : Utiliser le script de compilation**

```powershell
.\compiler.bat
```

Ou double-cliquer directement sur le fichier `compiler.bat` dans le répertoire du projet.

**Le script traite automatiquement toutes les étapes de compilation, y compris :**
- Traitement temporaire des dépendances de test (pour éviter les erreurs de détection Elm)
- Compilation du programme principal
- Restauration des dépendances de test (pour assurer le fonctionnement normal des tests)

**Si réussi** : Affichera "Compilation réussie ! Main.js a été généré." et générera le fichier `Main.js`.

### 3. Ouvrir la page web et tester
- Double-cliquer sur le fichier `index.html`
- Ou exécuter `elm reactor` puis accéder à http://localhost:8000

### 4. Tester le dessin d'un carré
Coller le code suivant dans la zone de saisie, puis cliquer sur "Exécuter" :
```
[Repeat 4 [Forward 50, Left 90]]
```

Vous devriez voir un carré !

---

## 🎨 Référence rapide de la syntaxe

**Quatre types d'instructions** :
- `Forward nombre` - Avancer
- `Left nombre` - Tourner à gauche (degrés)
- `Right nombre` - Tourner à droite (degrés)
- `Repeat nombre [liste d'instructions]` - Répéter l'exécution

**Règles** :
- Le programme entier est enveloppé dans `[]`
- Les instructions sont séparées par `,`
- Les noms d'instructions commencent par une majuscule

**Exemples de code** :
```
# Dessiner une ligne
[Forward 100]

# Dessiner un carré (test recommandé)
[Repeat 4 [Forward 50, Left 90]]

# Dessiner un cercle
[Repeat 360 [Right 1, Forward 1]]
```

---

## 🧪 Exécuter les tests (en un clic)

**Prérequis** : Node.js et elm-test doivent être installés

```powershell
# Si elm-test n'est pas encore installé, l'installer d'abord :
npm install -g elm-test

# Puis exécuter les tests :
elm-test
```

**Ou utiliser npx (pas besoin d'installation globale)** :
```powershell
npx elm-test
```

**Si le message "elm-test non reconnu" apparaît** :
1. Vérifier si Node.js est installé : `node --version`
2. Si non installé, visiter https://nodejs.org/ pour télécharger et installer
3. Pour plus de détails, consulter : `Guide-Complet.md`

**C'est aussi simple que ça !** Cette commande exécutera automatiquement tous les cas de test.

---

## 📝 Commandes courantes

```powershell
# Configurer PATH (nécessaire à chaque ouverture d'un nouveau PowerShell)
$env:Path = $env:Path + ";E:\ProgramFiles_E\0.19.1\bin"

# Compiler (recommandé d'utiliser le script)
.\compiler.bat
# Ou double-cliquer sur le fichier compiler.bat

# Exécuter les tests (exécuter tous les tests en un clic)
elm-test

# Ou utiliser npx (si elm-test n'est pas installé)
npx elm-test

# Serveur de développement
elm reactor

# Installer les dépendances (si nécessaire)
elm install nom_du_paquet
```

---

## ❓ Problèmes rencontrés ?

Pour des explications détaillées, consultez : `Guide-Complet.md`
