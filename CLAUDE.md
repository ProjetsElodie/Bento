# Notes pour Claude

## Le projet

Bento est dérivée d'OtterIsland (RoYaL63/OtterIsland, MIT). Ce dépôt,
ProjetsElodie/Bento, est indépendant : les pull requests visent son `main`,
jamais le projet d'origine. La mention de licence d'Otterwise Solutions doit
rester dans `LICENSE` et dans le copyright de l'app.

## Compiler

```bash
xcodegen generate
xcodebuild -project Bento.xcodeproj -scheme Bento -configuration Debug \
  -destination 'platform=macOS' CODE_SIGN_IDENTITY="-" CODE_SIGN_STYLE=Manual build
```

Mode langage Swift 6 : un warning de concurrence est une erreur. Lire le log
de `xcodebuild`, un `swiftc -typecheck` seul ne voit pas tout.
