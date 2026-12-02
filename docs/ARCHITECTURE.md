# Architecture

## Vue d'ensemble

```
BentoApp (@main, SwiftUI App)
  └── AppDelegate (NSApplicationDelegate, agent app)
        ├── OtterSettings          (état persistant, ObservableObject)
        ├── NSStatusItem           (la mascotte de la barre des menus)
        │     └── StatusItemDropView (fichier glissé → Étagère)
        └── MenuBarPanelController (ouvre / ferme le panneau sous la mascotte)
              ├── MenuBarPanel (NSPanel transparent, non-activant)
              │     └── NSHostingView
              │           └── MenuBarPanelView (SwiftUI)
              │                 ├── PanelGlassBackground (Liquid Glass)
              │                 └── IslandContentView (onglets, Live, nettoyage)
              │                       └── OtterSceneView (mascotte SpriteKit)
              └── NotchViewModel (agrège les providers : batterie, musique,
                                  agenda, presse-papier, inbox Claude Code…)
```

## Principes

1. **Un module par feature.** Chaque dossier sous `Features/` est autonome: un provider `ObservableObject` + sa vue. Le `NotchViewModel` agrège, il ne contient pas de logique métier.
2. **La fenêtre est bête.** `MenuBarPanel` ne fait que se placer sous la mascotte et rester transparente. Toute l'UI est SwiftUI, testable en preview.
3. **Zéro dépendance externe au Milestone 1.** Pas de SPM tiers tant qu'on n'en a pas besoin. La mascotte est une série d'images (`Assets.xcassets/Mascotte`), découpées dans `docs/mascotte-bento.png` par `scripts/cut_mascot.swift`.
4. **Plus d'encoche.** Bento vivait d'abord dans l'encoche (héritage d'OtterIsland). Elle vit désormais uniquement dans la barre des menus : le même contenu, dans un panneau sous la mascotte. Les noms `Notch*` qui restent (`NotchViewModel`, `NotchTab`) sont historiques.

## Cycle de vie du panneau

- `applicationDidFinishLaunching` passe l'app en `.accessory` (pas de Dock) et pose la mascotte dans la barre des menus.
- `NotchViewModel.isExpanded` est la seule vérité « ouvert / fermé ». Clic gauche sur la mascotte, raccourci du presse-papier (⌥V), fichier glissé sur la mascotte ou verrouillage du clavier la changent ; `MenuBarPanelController` montre ou cache la fenêtre en conséquence.
- Le panneau se pose sous la mascotte, centré sur elle, sans sortir de l'écran. Un moniteur global de clics le referme au clic dans une autre app, comme un menu.
- Le panneau ne devient jamais key : le presse-papier colle dans l'app où l'on était.

## Concurrence

Providers annotés pour tourner sur le main actor côté UI. Les sources IOKit / FSEvents postent sur des callbacks C: on repasse sur `DispatchQueue.main` avant de toucher un `@Published`.

## Conventions de code

- Swift API design guidelines. Noms explicites, pas d'abréviations.
- Une vue SwiftUI par fichier quand elle dépasse ~40 lignes.
- Les providers exposent des `@Published` simples, pas de Combine complexe tant que ce n'est pas nécessaire.
- Commentaires en français, courts, sur le pourquoi pas le quoi.
