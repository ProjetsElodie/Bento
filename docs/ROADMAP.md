# Roadmap Bento

Chaque feature demandée, son état, et comment on l'aborde. Un module = un dossier sous `Sources/Bento/Features/`.

## Milestone 1 — Squelette vivant (fait)

| Feature | État | Notes techniques |
|---|---|---|
| Fenêtre encoche | ✅ → remplacée | `NSPanel` collé à l'encoche ; remplacé par le panneau de la barre des menus (Milestone 6) |
| Détection taille encoche | retirée | Plus d'encoche : voir « Barre des menus seulement » |
| Batterie + charge | ✅ | IOKit `IOPSCopyPowerSourcesInfo`, source de run loop |
| Mascotte animée | ✅ | SpriteKit ; d'abord une loutre en pixel art générée en code, remplacée par la mascotte Bento (images) |
| Inbox Claude Code | ✅ | Surveillance de dossier, JSON in/out, approuver/refuser |
| Réglages | ✅ | Fenêtre SwiftUI `Settings`, persistance UserDefaults |

## Milestone 2 — Média et HUD

| Feature | Approche | Piège connu |
|---|---|---|
| 🎧 Playback live activity | Now Playing | ✅ titre/artiste/état, contrôles, **pochette d'album** (téléchargée) et **barre de progression** interpolée (AppleScript Spotify + Apple Music). Reste: pochette Apple Music (URL indispo en AppleScript), affichage état pause, secours `MediaRemote`. |
| 🎚️💡⌨️ HUD système (volume, luminosité, clavier) | Intercepter les touches média, masquer le HUD natif, redessiner dans l'encoche | Masquer le HUD Apple demande de tuer/relancer `OSDUIHelper` ou d'utiliser un overlay par-dessus. Gestion des touches via `CGEventTap` (demande accessibilité). |

## Milestone 3 — Productivité

| Feature | Approche | État |
|---|---|---|
| 📆 Calendrier | EventKit, `EKEventStore`, prochains évènements (24 h) dans l'onglet Agenda | ✅ `CalendarProvider` |
| ☑️ Rappels | EventKit rappels dans l'onglet Agenda | retiré, remplacé par le Pense-bête |
| 🔔 Pense-bête | Notes à cocher, réveil facultatif (son, notification, mascotte), `memos.json` | ✅ `MemoStore` / `MemosPanel` |
| ⏰ Réveil de rendez-vous | Clic sur un RDV (accueil, Agenda) : réveil 15 min avant par défaut, autres délais, lien visio | ✅ `EventAlarmMenu` |
| 🎂 Anniversaire | Date dans Réglages › Général ; le jour J : danse, chapeau, confettis, petit mot, notification du matin | ✅ `Birthday` / humeur `.birthday` |
| 📚 Shelf + AirDrop | Onglet Étagère : dépôt drag & drop, re-glisser, `NSSharingService` .sendViaAirDrop | ✅ `ShelfModel` / `ShelfPanel` |

## Milestone 4 — Interaction et écran

| Feature | Approche | État |
|---|---|---|
| 👆🏻 Gestes | Molette au-dessus de l'encoche pour ouvrir/fermer | retiré avec l'encoche |
| 🖥️ Tailles d'encoche fines | Réglages largeur + débordement par écran | retiré avec l'encoche |
| 📷 Miroir | `AVCaptureSession` + preview layer dans l'onglet Miroir | ✅ `MirrorPanel` |
| 🔋 Charge détaillée | Onglet Batterie du Moniteur : temps restant, capacité maximale, cycles, état, chargeur (IOKit `AppleSmartBattery` + `system_profiler`) ; alerte dans le diagnostic sous 80 % | ✅ `BatteryHealth` / `MonitorBatteryView` |
| 🎚️ HUD volume | CoreAudio, HUD sous l'encoche | retiré avec l'encoche (macOS a le sien) ; `VolumeMonitor` sert encore au curseur de l'onglet Musique |
| 🚀 Lancement au démarrage | `SMAppService` | ✅ `LaunchAtLogin` |
| 🍅 Pomodoro + actions vibe | Minuteur focus, lancer Claude Code | ✅ `PomodoroTimer` / `QuickActions` |
| 📋 Presse-papier | Historique texte/image, raccourci global (Cmd+Shift+V par défaut), collage auto, **persistance disque** | ✅ `ClipboardManager` / `HotKey` / `Paster` / `Persistence` |
| 💾 Persistance | Presse-papier + étagère sauvegardés dans Application Support/Bento | ✅ `Persistence` |

## Milestone 5 — Loutre et vibe coding

| Feature | Approche |
|---|---|
| Humeurs de la loutre | ✅ fait: idle/happy/curious/playful/swimming/worried/sleepy, expressions, respiration, queue animée, pose de nage dédiée. Effets: Zzz endormie, étincelles curieuse, bulles en nage, gouttes de stress. |
| Réactions Claude Code | ✅ fait: elle lance un coquillage 🐚 quand tu approuves une action. |
| Batterie faible | ✅ fait: sous 15% et débranchée, elle se planque et tremble (mood `worried`). |
| Nage sur la musique | ✅ fait: `AppleScriptNowPlaying` détecte Spotify/Music, la loutre passe en pose de nage. |
| Actions rapides vibe coder | Raccourcis: lancer Claude Code, coller le presse-papier vers un prompt, timer pomodoro, snippet launcher |
| Réactions Claude Code | La loutre apporte physiquement la carte de demande, animation dédiée |
| Animations compactes | ✅ fait: loutre de 30 pt dans la rangée des onglets (plus de colonne de 56 pt), tous les déplacements et effets proportionnels à sa taille (`OtterScene.u`, `fs`, polices ≥ 7 pt). |

## Milestone 6 — Finition

| Feature | État | Notes |
|---|---|---|
| Système visuel | ✅ | `Sources/Bento/UI/OtterTheme.swift` : 3 niveaux de texte, échelle typo, accent aqua prélevé sur l'icône. L'orange redevient une couleur d'ALERTE, plus un accent. |
| Icône d'app | ✅ | Générée depuis `icone.png` par `scripts/make_appicon.swift` (squircle, grille Apple). |
| Aperçu de design sans Xcode | ✅ | `scripts/render_card.swift` rend la carte en PNG, providers non démarrés. |
| Captures | ✅ | Copie auto dans le presse-papier (⌘⇧4 → ⌘V), dernière capture en grand + bande des précédentes, cache de vignettes `CGImageSource`. |
| Mise à jour intégrée | ✅ | `Features/Update/Updater.swift` + onglet Réglages. Sans quarantaine. |
| Installeur .dmg | ✅ | `scripts/make_dmg.sh` : fenêtre avec flèche vers Applications, fond généré par `make_dmg_background.swift`, mise en page persistée dans le .DS_Store. Repli sans mise en page si le Finder n'est pas scriptable. |
| Installation guidée | ✅ | `AppInstall.promptToInstallIfNeeded()` au premier lancement hors /Applications : déplace, nettoie la quarantaine de la copie, met l'original à la corbeille, relance. |
| Mode langage Swift 6 | ✅ | `SWIFT_VERSION` 6.0 : toute course de données détectable est une erreur de compilation. |
| Mises à jour indépendantes | ✅ | `Updater` interroge `ProjetsElodie/Bento`, plus jamais le projet d'origine (RoYaL63). Sans version publiée : « à jour ». |
| Renommer l'app | ✅ | **Bento** : nom affiché, `com.projetselodie.bento`, dépôt `ProjetsElodie/Bento`, dossiers `Application Support/Bento` et `~/.bento`, icône bleu lagon (`icone.png`, source `docs/icone-bento.svg`), la mascotte dans la barre des menus. `LegacyMigration` recopie au premier lancement les réglages, données et le branchement Claude Code d'OtterIsland. |
| Première version publiée | ⏳ | Passer `MARKETING_VERSION` à 2.0.0 (au-dessus de la 1.8.0 d'OtterIsland), puis Actions › Release › Run workflow. Tant qu'il n'y en a pas, l'app ne propose aucune mise à jour. |
| Mascotte Bento | ✅ | Un sushi dessiné remplace la loutre en pixel art : une pose par humeur (`MascotPose`), images dans `Assets.xcassets/Mascotte` découpées dans `docs/mascotte-bento.png` par `scripts/cut_mascot.swift`. Les animations et effets de `OtterScene` restent par-dessus. |
| Barre des menus seulement | ✅ | Plus d'encoche : un clic sur la mascotte de la barre des menus ouvre le panneau juste en dessous (`MenuBarPanelController`), un clic ailleurs le ferme. Fichier glissé sur la mascotte → Étagère. Retirés avec l'encoche : survol, molette, choix d'écran, tailles par écran, HUD de volume. |
| Retrait du nettoyage clavier et des Rappels | ✅ | Le verrouillage du clavier (et l'autorisation Surveillance des saisies) et les Rappels Apple (et leur autorisation) sont retirés. Moins d'autorisations demandées. |
| Couleurs de l'interface | ⏳ | L'accent aqua (`OtterTheme`) vient de l'ancienne icône : l'accorder au bleu lagon. |
| Site web | ⏳ | `site/` et `pages.yml` présentent encore OtterIsland (site de RoYaL63) : à refaire pour Bento ou à retirer. |
| Signature stable | ⏳ | Workflow prêt (secrets `MACOS_CERT_*`), reste à créer le certificat — `docs/SIGNING.md`. Condition pour que les permissions survivent aux mises à jour. |

## Modules stubés dès maintenant

Pour garder Milestone 1 compilable, les modules 2 à 4 exposent une interface (protocole) et un provider vide marqué `TODO`. On les remplit sans toucher au reste.
