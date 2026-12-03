<div align="center">

<img src="Resources/Assets.xcassets/AppIcon.appiconset/icon_256.png" width="128" alt="Icône Bento">

# Bento

**Tout ce qu'il te faut, rangé au même endroit**, en haut de ton écran : presse-papier, captures,
moniteur système, mode présentateur, agenda, musique…

[![Dernière version](https://img.shields.io/github/v/release/ProjetsElodie/Bento?label=version&color=A2D4E6)](https://github.com/ProjetsElodie/Bento/releases/latest)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-black)
[![Licence MIT](https://img.shields.io/badge/licence-MIT-blue)](LICENSE)

### [⬇️ Télécharger Bento](https://github.com/ProjetsElodie/Bento/releases/latest)

<sub>Gratuit et open source · macOS 14 ou plus récent · tout Mac · <a href="https://github.com/ProjetsElodie/Bento/releases/latest/download/Bento.dmg">téléchargement direct du .dmg</a></sub>

<sub>macOS bloque le premier lancement ? C'est normal, l'app n'est pas notarisée : <a href="#installer">la section Installer explique comment la débloquer</a> en deux clics, sans Terminal ni mot de passe admin.</sub>

<sub>Bento est dérivée d'<a href="https://github.com/RoYaL63/OtterIsland">OtterIsland</a>, d'Otterwise Solutions, sous licence MIT.</sub>

</div>

---

## Sommaire

- [Installer](#installer)
- [Fonctionnalités](#fonctionnalités)
  - [Le panneau](#le-panneau) · [La mascotte de compagnie](#la-mascotte-de-compagnie) · [Presse-papier](#presse-papier) · [Captures d'écran](#captures-décran) · [Moniteur](#moniteur)
  - [Live — mode présentateur](#live--mode-présentateur)
  - [Agenda, musique, étagère, miroir, Pomodoro](#agenda-musique-étagère-miroir-pomodoro) · [Raccourcis et barre des menus](#raccourcis-et-barre-des-menus) · [Assistants IA](#assistants-ia--claude-code-et-codex)
- [Autorisations macOS](#autorisations-macos)
- [Confidentialité : clés, comptes, données personnelles](#confidentialité--clés-comptes-données-personnelles)
- [Mettre à jour · désinstaller](#mettre-à-jour--désinstaller)
- [Compiler, forker, contribuer](#compiler-forker-contribuer)

---

## Installer

1. **Télécharger** : récupérez [Bento.dmg](https://github.com/ProjetsElodie/Bento/releases/latest/download/Bento.dmg), ouvrez-le et glissez Bento sur le dossier **Applications**.
2. **Lancer** : ouvrez Bento depuis Applications. Si vous la lancez depuis ailleurs (Téléchargements, l'image disque), elle propose de s'installer toute seule dans Applications.
3. **Débloquer l'app, une seule fois** : elle n'est pas notarisée par Apple, donc macOS affiche « Élément "Bento" non ouvert ».
   - Cliquez sur **Terminé** (surtout pas *Placer dans la corbeille*).
   - Allez dans **Réglages Système › Confidentialité et sécurité** et descendez jusqu'à la section *Sécurité*.
   - À côté de « L'ouverture de "Bento" a été bloquée », cliquez sur **Ouvrir quand même**, validez avec Touch ID ou votre mot de passe, puis cliquez sur **Ouvrir**.
   - Pour les adeptes du Terminal, une ligne suffit : `xattr -dr com.apple.quarantine /Applications/Bento.app`
4. **C'est parti** : Bento vit dans la barre des menus (la petite mascotte), sans icône dans le Dock. Cliquez sur la mascotte pour ouvrir son panneau.
5. **Autorisations, au fil de l'eau** : l'app ne demande un accès que quand une fonction en a besoin, et tous sont facultatifs. Ils se règlent dans Réglages Système › Confidentialité et sécurité :
   - **Accessibilité** : coller depuis l'historique du presse-papier, masquer les clés pendant le Live, afficher les touches.
   - **Calendriers** : agenda et prochain rendez-vous.
   - **Caméra** : le miroir.
   - **Automatisation** : piloter Spotify ou Musique.
   - Rien d'autre : pas d'enregistrement de l'écran, pas de micro, pas de localisation.
6. **Mises à jour** : Réglages de l'app › Mise à jour › **Installer et redémarrer**. Le déblocage de l'étape 3 n'est plus à refaire.

Le code est sous licence MIT : forks, idées et retours bienvenus, ici ou dans les [issues GitHub](https://github.com/ProjetsElodie/Bento/issues). Je suis preneur de tous vos retours, surtout sur le mode Live si vous faites des démos ou des formations.

---

## Fonctionnalités

### Le panneau

- **Un clic sur la mascotte** de la barre des menus ouvre le panneau juste en dessous : accueil (batterie, mémoire, prochain rendez-vous, Pomodoro), presse-papier, captures, moniteur, musique, agenda, étagère, miroir. Il rouvre sur le dernier onglet utilisé.
- **Il se referme** d'un clic ailleurs, ou d'un nouveau clic sur la mascotte. Clic droit sur la mascotte : le menu (presse-papier en fenêtre, Live, réglages, quitter).
- **Un fichier glissé sur la mascotte** ouvre le panneau sur l'Étagère et l'y range.
- **Tout se règle** dans Réglages › Fonctionnalités : onglets affichés et leur ordre, éléments de l'accueil (Pomodoro, RAM, calendrier…), options de l'onglet Musique.
- **Mascotte de compagnie** en option : voir [ci-dessous](#la-mascotte-de-compagnie).
- Design Liquid Glass. **Apparence** (Réglages › Apparence) : style Bento, style **Système** qui suit le mode clair / sombre, le Liquid Glass transparent / teinté et la couleur du thème de macOS, ou Personnalisé : couleur d'accentuation (dont celle du système), teinte et opacité du verre, Liquid Glass / verre dépoli / opaque, contraste du texte — avec aperçu en direct.

### La mascotte de compagnie

Un petit sushi dessiné qui réagit à ce qui se passe sur ton Mac. **Désactivée par défaut** : active-la dans **Réglages › Général › Mascotte de compagnie** (menu de la mascotte, dans la barre des menus).

Une fois activée, elle se loge dans la rangée des onglets du panneau, à gauche du bouton Live, sans prendre de place au contenu. Son animation suit ton contexte :

| Elle… | Quand… |
|---|---|
| te salue | tu ouvres le panneau |
| danse | de la musique joue (Spotify, Musique) |
| est contente | le Mac est en charge |
| met son casque | un Pomodoro est en cours |
| regarde l'heure | un rendez-vous commence dans moins de 5 min |
| est surprise | Claude Code attend ta réponse |
| se cache derrière un mur | la batterie est faible |
| stresse | la mémoire sature |
| somnole, puis s'allonge sous la lune | tu es inactif, ou il fait nuit |

Et elle réagit sur le moment : liste cochée brandie quand tu approuves une action Claude Code, flash à chaque capture d'écran, fichier attrapé au vol sur l'étagère, clin d'œil à la fin d'un Pomodoro. Elle s'efface pendant le Live.

### Presse-papier

- **⌥V** (modifiable) depuis n'importe quel champ de texte : l'historique s'ouvre, un clic colle l'élément là où tu étais.
- Texte, images et captures d'écran ; 30 derniers éléments.
- **Les mots de passe copiés depuis un gestionnaire** (1Password, Bitwarden, Trousseau…) **ne sont jamais enregistrés.**

### Captures d'écran

- Après ⌘⇧4, une **notification cliquable** apparaît en bas à droite : un clic ouvre la capture dans **Aperçu** pour l'annoter, glisser la dépose ailleurs.
- La capture part **directement dans le presse-papier** : ⌘⇧4 puis ⌘V.
- Onglet **Captures** : la dernière en grand, les précédentes en bande.
- Un interrupteur coupe la vignette flottante de macOS, qui retarde la capture d'environ 5 secondes.

### Moniteur

- **Un verdict en une ligne** : « Tout va bien », « Redémarrage conseillé », « Fais de la place sur le disque »… et pour chaque constat, sa cause et l'action en un clic.
- **Mémoire détaillée** : apps, système, compressée, cache, libre, swap — avec ce que chaque part veut dire.
- **Chaleur** : température de la puce et ventilateurs (lus dans le SMC), charge sur 1/5/15 min, qui fait chauffer.
- **Batterie** : capacité maximale (le même chiffre que Réglages Système), cycles de charge, état, autonomie restante et puissance du chargeur branché. Le diagnostic prévient quand la batterie passe sous 80 %.
- **Applications** regroupées (les 30 processus de Chrome comptent comme une app), processus système expliqués (Spotlight qui indexe, iCloud qui synchronise…), quitter ou forcer l'arrêt.
- **Historique sur 14 jours** : les apps — et les pages web — qui ralentissent ton Mac **régulièrement**.
- **Rapport Markdown** exportable.

### Live — mode présentateur

Bouton **● Live** dans le panneau, ou **⌃⌥L**. Le témoin ● apparaît devant la mascotte de la barre des menus, et le panneau devient une barre d'outils : un clic sur la mascotte l'ouvre.

| | |
|---|---|
| **Dessiner** | Stylo, flèche, rectangle, cercle, surligneur, laser. Les traits **s'estompent** après 3 à 20 s (ou restent). Une flèche ou un cercle tracés à main levée sont **redressés**. Maintenir **⌃** et glisser : trait rapide sans choisir d'outil. |
| **Pastilles numérotées** | Chaque clic pose ①, ②, ③… ; tape aussitôt une **étiquette** (↩ pour valider), ou reclique ailleurs pour la pastille seule. |
| **Curseur** | Anneau fin, **comète**, **étincelles** ou **pointillés** ; animation différente au clic gauche, au double-clic et au clic droit ; projecteur qui assombrit tout sauf autour du curseur. |
| **Touches affichées** | Les raccourcis tapés (⌘C, ⌘⇧4…) s'affichent en bas de l'écran — **jamais le texte tapé**. |
| **Masquage** | Les **champs mot de passe sont couverts dès qu'ils s'affichent** (le bouton œil reste visible), et les **clés API et mots de passe visibles** sont recouverts (OpenAI, Anthropic, Stripe, GitHub, AWS, Google, Slack, Airtable, Notion, jetons JWT, webhooks Make, en-têtes `Authorization: Bearer …`, `?key=` dans les URL…). Les apps sensibles (1Password, Trousseau, Messages…) sont cachées entières. |
| **Bureau caché** | Les icônes du bureau disparaissent derrière ton fond d'écran ; option pour masquer les autres apps. |
| **Concentration** | Coupe les notifications pendant le Live (via tes raccourcis Concentration). |
| **Personnaliser** | Palette et sélecteur de couleurs avec codes hexa, effets, tailles, apps à masquer, **raccourcis configurables**. |

> **Partage l'écran entier**, pas une seule fenêtre : sinon les participants ne voient ni les dessins ni les masques.
> Le Live ne capture **aucun** raccourci des apps (⌘Z, ⌘V, Échap continuent de marcher partout) et reste sous 2 % de processeur.

### Agenda, musique, étagère, miroir, Pomodoro

- **Agenda** : évènements des prochaines 24 h. **Clique sur un rendez-vous** (dans l'Agenda ou sur l'accueil) pour régler un réveil : 15 min avant par défaut, ou 5 min, 30 min, 1 h, à l'heure pile. Une petite 🔔 apparaît à côté de l'heure, et le réveil rejoint le Pense-bête. S'il y a un lien de visio, le même menu propose de la rejoindre : Bento le cherche dans le lien du rendez-vous, ses notes et son lieu (un lieu qui n'est qu'un lien web, comme la page d'une salle en ligne, compte comme une visio).
- **Pense-bête** : note une chose à faire, coche-la quand c'est fait. Ajoute une heure avec 🔔 : à l'heure dite, Bento sonne, affiche une notification, la mascotte fait signe et le panneau s'ouvre sur ta note. Si l'heure est déjà passée aujourd'hui, le réveil sonne demain. Tout reste sur le Mac.
- **Musique** : titre, pochette, progression et contrôles pour **Spotify** et **Apple Music**, volume et coupure du son, bouton pour ouvrir le lecteur (ou le lancer quand rien ne joue).
- **Étagère** : glisse des fichiers sur la mascotte pour les garder sous la main (ils ne sont ni copiés ni déplacés), envoi **AirDrop**.
- **Miroir** : la caméra, pour vérifier sa tête avant une visio. Choix de la caméra (intégrée, USB, iPhone), image en miroir ou telle que les autres te verront, cadrage plein ou complet. **Fond et effets…** ouvre le miroir en grand avec les effets vidéo de macOS — arrière-plan, mode Portrait, Lumière studio, Cadre centré — pour te préparer.
- **Pomodoro** avec mode Concentration, pause de la musique et carillon.
- **Anniversaire** : donne ta date (jour et mois) dans Réglages › Général. Le jour J, la mascotte danse avec un chapeau de fête, des confettis tombent, un petit mot t'attend sur l'accueil et une notification te le souhaite le matin. « Voir la fête » permet d'essayer tout de suite.

### Raccourcis et barre des menus

- **Raccourcis** : épingle des apps, des dossiers ou fichiers, des liens et des raccourcis de l'app Raccourcis de macOS. Les trois premiers s'affichent en bas de l'accueil, une flèche › montre les autres ; un onglet dédié (éclair) est activable. À gérer dans **Réglages › Raccourcis et barre**.
- **Plier la barre des menus** : quand une app a un long menu, macOS cache sans prévenir les icônes de droite qui ne tiennent plus. Active la flèche dans les réglages, range avec ⌘-glisser à gauche du trait │ les icônes dont tu n'as pas besoin en permanence : un clic sur la flèche (ou depuis l'onglet Raccourcis) les cache ou les montre. Aucune autorisation requise.

### Assistants IA : Claude Code et Codex

Dans **Réglages › Assistants IA**, choisis les assistants à suivre :

- **Statistiques** dans l'onglet **Assistants IA**, sur la journée, 7 jours ou 30 jours : **temps actif**, **conversations**, **tokens** et **temps par projet** (un dépôt git = un projet, les worktrees de Claude Code sont rattachés à leur dépôt), avec le détail jour par jour. Le temps actif compte les échanges séparés de moins de 5 minutes. Lu dans les journaux de session sur ce Mac (`~/.claude/projects`, `~/.codex/sessions`), rien n'est envoyé nulle part. Les journaux ne sont relus **que quand tu ouvres l'onglet** (ou au clic sur ↻) : un premier relevé de 600 Mo prend moins de 2 secondes, les suivants ne lisent que ce qui a été ajouté.
- **Demandes** : « Claude veut utiliser Bash », « Claude attend ta réponse », « Codex a terminé » s'affichent dans le sous-menu **Demandes** de cet onglet, avec une pastille sur l'onglet et la mascotte qui lève la tête, **sans jamais bloquer le reste du panneau**. Tu peux approuver, refuser, **ignorer** une demande périmée, ou tout ignorer ; elles disparaissent seules après une heure. Pour Claude Code, un clic sur **Brancher** ajoute le hook nécessaire (avec copie de sauvegarde de `~/.claude/settings.json`) ; pour Codex, une ligne à coller dans `~/.codex/config.toml`.

Le suivi de Codex est écrit d'après sa documentation, sans avoir pu l'essayer. L'app ChatGPT ne laisse rien de lisible sur le Mac : elle ne peut pas être suivie.

Pour tes propres scripts, l'**inbox par dossier** reste disponible : voir [docs/CLAUDE_CODE.md](docs/CLAUDE_CODE.md).

## Autorisations macOS

Bento ne demande une autorisation **qu'au moment où une fonction en a besoin**. Toutes sont facultatives : sans elles, la fonction concernée est simplement indisponible. La page **Réglages › Autorisations** montre l'état de chacune et ouvre directement le bon panneau des Réglages Système.

| Autorisation | Pourquoi | Fonctions concernées | Où l'activer |
|---|---|---|---|
| **Accessibilité** | Simuler ⌘V, lire le texte affiché et les titres de fenêtres | Collage depuis le presse-papier, masquage des clés pendant le Live, touches affichées, titres de pages dans le Moniteur | Réglages Système › Confidentialité et sécurité › Accessibilité |
| **Calendriers** | Lire tes évènements | Agenda, prochain rendez-vous de l'accueil | … › Calendriers |
| **Caméra** | Afficher l'image de la caméra | Miroir | … › Caméra |
| **Automatisation** (Spotify, Musique, System Events) | Lire le morceau en cours, piloter la lecture, demander un redémarrage | Musique, bouton « Redémarrer » du Moniteur | … › Automatisation |
| **Notifications** | Afficher une bannière quand un réveil sonne, ou le matin de ton anniversaire | Pense-bête (demandée au premier réveil ; sans elle, Bento sonne quand même), anniversaire | Réglages Système › Notifications › Bento |
| **Ouverture au démarrage** | Se lancer à l'ouverture de session | Réglages › Général | Réglages Système › Général › Ouverture |

**Aucune autre autorisation** : pas d'enregistrement de l'écran, pas de micro, pas de localisation, pas de contacts.

> Après une mise à jour, macOS peut décocher une autorisation si l'app n'est pas signée avec une identité stable : décoche puis recoche-la. Les builds officielles sont signées pour l'éviter ([docs/SIGNING.md](docs/SIGNING.md)).

---

## Confidentialité : clés, comptes, données personnelles

**Bento n'a besoin d'aucun compte, d'aucune clé API, d'aucun identifiant.** Rien n'est à configurer, rien n'est envoyé à un serveur de Bento — il n'y en a pas.

**Ce qui sort du Mac — uniquement :**

- **Recherche de mise à jour** : une requête à l'API publique GitHub (`api.github.com/repos/ProjetsElodie/Bento/releases/latest`), au lancement si l'option est cochée, et le téléchargement de la mise à jour quand tu l'installes.
- **Pochette d'album** : téléchargée depuis l'adresse fournie par Spotify, pour l'afficher.

**Ce qui reste sur le Mac**, dans `~/Library/Application Support/Bento/` :

| Fichier | Contenu | Pour l'effacer |
|---|---|---|
| `clipboard.json` | Les 30 derniers éléments copiés (hors mots de passe des gestionnaires) | Presse-papier › Vider |
| `screenshots.json` | Chemins des 40 dernières captures | Captures › Vider |
| `memos.json` | Tes notes du Pense-bête et leurs heures de réveil | Pense-bête › ✕ ou Effacer les terminés |
| `shelf.json` | Chemins des fichiers posés sur l'étagère | Étagère |
| `usage-history.json` | Consommation des apps sur 14 jours, et titres des pages web lors des emballements du navigateur | Moniteur › Historique › Effacer (désactivable) |

Les réglages sont dans les préférences macOS (`com.projetselodie.bento`). **Aucun mot de passe, aucune clé, aucun jeton n'est stocké.** Le masquage du Live lit le texte à l'écran pour le recouvrir, sans jamais l'enregistrer.

---

## Mettre à jour · désinstaller

**Mettre à jour** : Réglages › Mise à jour › **Installer et redémarrer**. L'app se remplace elle-même, sans zip ni nouveau passage par Gatekeeper.

**Désinstaller** : quitte Bento (menu de la mascotte › Quitter), mets l'app à la corbeille, puis supprime si tu veux ses données :

```bash
rm -rf ~/Library/Application\ Support/Bento ~/.bento
defaults delete com.projetselodie.bento
```

---

## Compiler, forker, contribuer

```bash
git clone https://github.com/ProjetsElodie/Bento.git
cd Bento
brew install xcodegen
xcodegen generate        # génère Bento.xcodeproj depuis project.yml
open Bento.xcodeproj
```

Dans Xcode : target **Bento** › Signing & Capabilities › ton équipe (ou « Sign to Run Locally »), puis ⌘R. macOS 14+ et Xcode 16 requis.

**Pour publier ton propre fork** :

1. Remplace `owner` / `repo` dans `Sources/Bento/Features/Update/Updater.swift` — sinon ton app proposera les mises à jour de ce dépôt.
2. Change l'identifiant `com.projetselodie.bento` dans `project.yml` (`bundleIdPrefix` et `PRODUCT_BUNDLE_IDENTIFIER`).
3. Publie une version : onglet **Actions › Release › Run workflow** avec le numéro de version (celui de `MARKETING_VERSION` dans `project.yml`). La signature stable est facultative : [docs/SIGNING.md](docs/SIGNING.md).

**Pour aller plus loin** : architecture dans [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md), pistes dans [docs/ROADMAP.md](docs/ROADMAP.md). Les PR sont bienvenues.

<sub>Licence [MIT](LICENSE) © 2026 ProjetsElodie, d’après OtterIsland © 2026 Otterwise Solutions — fais-en ce que tu veux, en gardant la mention de licence. 🍱</sub>
