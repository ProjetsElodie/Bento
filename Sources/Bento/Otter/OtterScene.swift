import SpriteKit

/// Scène SpriteKit de la mascotte Bento : une pose dessinée par humeur
/// (`MascotPose`), animée par-dessus (respiration, balancement, sauts) avec des
/// effets selon l'humeur (Zzz endormie, étincelles curieuse, notes en musique).
final class OtterScene: SKScene {
    private var otter: SKSpriteNode?
    private var otterSide: CGFloat = 60
    private(set) var mood: OtterMood = .idle
    private var textureCache: [MascotPose: SKTexture] = [:]
    /// Pose de réaction montrée quelques instants (approbation, capture…), par
    /// dessus la pose de l'humeur.
    private var temporaryPose: MascotPose?

    override init(size: CGSize) {
        super.init(size: size)
        scaleMode = .resizeFill
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) non supporté")
    }

    private var center: CGPoint {
        CGPoint(x: size.width / 2, y: size.height / 2)
    }

    /// Unité de distance : 1 à la taille d'origine (mascotte de 50 pt), environ
    /// 0,5 en version compacte. Tous les déplacements passent par elle, sinon
    /// un saut de 8 pt pensé pour 50 pt fait sortir une mascotte de 26 pt du cadre.
    private var u: CGFloat { otterSide / 50 }

    /// Taille de police d'un effet, réduite avec la mascotte mais jamais sous
    /// 7 pt : en dessous, un emoji n'est plus qu'une tache de couleur.
    private func fs(_ points: CGFloat) -> CGFloat { max(7, points * u) }

    override func didMove(to view: SKView) {
        setupOtter()
        // L'humeur ACTUELLE, pas `.idle` : la vue SwiftUI pousse l'humeur à
        // son apparition, AVANT que la scène soit présentée. Repartir de
        // `.idle` ici l'écrasait — et comme elle ne « changeait » plus, la
        // mascotte restait au repos tant que l'île était ouverte, musique ou pas.
        applyMood(mood)
    }

    override func didChangeSize(_ oldSize: CGSize) {
        otter?.position = center
    }

    // MARK: Textures

    private func texture(for pose: MascotPose) -> SKTexture {
        if let cached = textureCache[pose] { return cached }
        let made: SKTexture
        if let image = NSImage(named: pose.assetName) {
            made = SKTexture(image: image)
        } else {
            // Image absente du catalogue : on garde la pose de repos plutôt
            // qu'un carré vide.
            assertionFailure("Pose \(pose.assetName) absente de Assets.xcassets")
            made = pose == .repos ? SKTexture() : texture(for: .repos)
        }
        made.filteringMode = .linear // dessin lissé, pas du pixel art
        textureCache[pose] = made
        return made
    }

    // MARK: Setup

    private func setupOtter() {
        guard otter == nil else { return }
        let node = SKSpriteNode(texture: texture(for: .repos))
        // Toute la scène : les images ont déjà leur marge (toile commune, la
        // mascotte posée en bas), assez pour les sauts et la respiration.
        otterSide = min(size.width, size.height)
        node.size = CGSize(width: otterSide, height: otterSide)
        node.position = center
        addChild(node)
        otter = node

        scheduleBlink()
    }

    // MARK: Humeur

    func update(mood: OtterMood) {
        guard mood != self.mood else { return }
        applyMood(mood)
    }

    private func applyMood(_ mood: OtterMood) {
        self.mood = mood
        clearEffects()
        setPose()
        startBob()
        startBreathing()

        switch mood {
        case .curious:
            hop()
            startSparkle()
            loop(every: 2.2) { $0.hop() }
        case .happy:
            wiggle()
            loop(every: 2.6) { $0.wiggle() }
        case .playful:
            wiggle()
            // Elle alterne saut et frétillement : on ouvre l'île, elle joue.
            var flip = false
            loop(every: 1.8) { scene in
                flip.toggle()
                if flip { scene.hop() } else { scene.wiggle() }
            }
        case .swimming:
            startSwim()
        case .worried:
            startWorried()
        case .sleepy:
            startZzz()
        case .overloaded:
            startOverloaded()
        case .focused:
            startFocused()
        case .meetingSoon:
            startMeetingSoon()
        case .night:
            startNight()
        case .birthday:
            startBirthday()
        case .idle:
            // Au repos, elle regarde de temps en temps autour d'elle : sans ça
            // elle ne faisait que respirer, et passait pour figée.
            loop(every: 4.5) { $0.lookAround() }
        }
    }

    /// Animation de signature rejouée en boucle tant que l'humeur dure.
    /// Effacée par `clearEffects` au changement d'humeur.
    private func loop(every interval: TimeInterval, _ body: @escaping (OtterScene) -> Void) {
        let tick = SKAction.run { [weak self] in
            guard let self else { return }
            body(self)
        }
        let wait = SKAction.wait(forDuration: interval, withRange: interval * 0.3)
        run(.repeatForever(.sequence([wait, tick])), withKey: "signature")
    }

    /// Petit coup d'œil d'un côté puis de l'autre.
    private func lookAround() {
        guard let otter else { return }
        otter.run(.sequence([
            .rotate(toAngle: 0.12, duration: 0.25),
            .wait(forDuration: 0.4),
            .rotate(toAngle: -0.12, duration: 0.35),
            .wait(forDuration: 0.4),
            .rotate(toAngle: 0, duration: 0.25),
        ]), withKey: "look")
    }

    /// Texture courante : la pose de réaction en cours, sinon celle de l'humeur.
    private func currentTexture() -> SKTexture {
        texture(for: temporaryPose ?? mood.pose)
    }

    private func setPose() {
        guard let otter else { return }
        otter.texture = currentTexture()
        otter.size = CGSize(width: otterSide, height: otterSide) // le setter texture peut retailler
    }

    /// Montre une pose de réaction quelques instants, puis revient à l'humeur.
    private func showPose(_ pose: MascotPose, for duration: TimeInterval) {
        temporaryPose = pose
        setPose()
        run(.sequence([
            .wait(forDuration: duration),
            .run { [weak self] in
                self?.temporaryPose = nil
                self?.setPose()
            },
        ]), withKey: "reaction")
    }

    // MARK: Animations continues

    private func startBob() {
        guard let otter else { return }
        otter.removeAction(forKey: "bob")
        otter.position = center
        let up = SKAction.moveBy(x: 0, y: 3 * u, duration: mood.bobDuration / 2)
        up.timingMode = .easeInEaseOut
        otter.run(.repeatForever(.sequence([up, up.reversed()])), withKey: "bob")
    }

    private func startBreathing() {
        guard let otter else { return }
        otter.removeAction(forKey: "breathe")
        let inhale = SKAction.scale(to: 1.05, duration: mood.bobDuration / 2)
        inhale.timingMode = .easeInEaseOut
        let exhale = SKAction.scale(to: 1.0, duration: mood.bobDuration / 2)
        exhale.timingMode = .easeInEaseOut
        otter.run(.repeatForever(.sequence([inhale, exhale])), withKey: "breathe")
    }

    private func scheduleBlink() {
        let wait = SKAction.wait(forDuration: 2.5, withRange: 2.0)
        let blink = SKAction.run { [weak self] in self?.doBlink() }
        run(.repeatForever(.sequence([wait, blink])), withKey: "blink")
    }

    private func doBlink() {
        // L'image « yeux fermés » est la pose de repos : les autres poses
        // changeraient de corps le temps d'un clignement.
        guard let otter, mood == .idle, temporaryPose == nil else { return }
        otter.run(.sequence([
            .setTexture(texture(for: .yeuxFermes)),
            .wait(forDuration: 0.12),
            .setTexture(currentTexture()),
        ]))
    }

    // MARK: Réactions ponctuelles

    private func hop() {
        guard let otter else { return }
        let hop = SKAction.sequence([
            .moveBy(x: 0, y: 8 * u, duration: 0.15),
            .moveBy(x: 0, y: -8 * u, duration: 0.15),
        ])
        otter.run(.repeat(hop, count: 2))
    }

    private func wiggle() {
        guard let otter else { return }
        otter.run(.sequence([
            .rotate(byAngle: 0.14, duration: 0.1),
            .rotate(byAngle: -0.28, duration: 0.2),
            .rotate(byAngle: 0.14, duration: 0.1),
        ]))
    }

    private func startSwim() {
        guard let otter else { return }
        let sway = SKAction.sequence([
            .moveBy(x: 6 * u, y: 0, duration: 0.6),
            .moveBy(x: -12 * u, y: 0, duration: 1.2),
            .moveBy(x: 6 * u, y: 0, duration: 0.6),
        ])
        sway.timingMode = .easeInEaseOut
        otter.run(.repeatForever(sway), withKey: "swim")
        startNotes()
    }

    /// Notes de musique qui s'élèvent pendant qu'elle danse.
    private func startNotes() {
        let spawn = SKAction.run { [weak self] in self?.spawnNote() }
        run(.repeatForever(.sequence([spawn, .wait(forDuration: 1.1)])), withKey: "notes")
    }

    private func spawnNote() {
        let note = SKLabelNode(text: Bool.random() ? "♪" : "♫")
        note.name = "fx"
        note.fontName = "Menlo"
        note.fontSize = fs(11)
        note.fontColor = SKColor(white: 1, alpha: 0.85)
        note.alpha = 0
        note.position = CGPoint(
            x: size.width * CGFloat.random(in: 0.25...0.75),
            y: size.height * 0.62
        )
        addChild(note)
        note.run(.sequence([
            .fadeIn(withDuration: 0.2),
            .group([
                .moveBy(x: CGFloat.random(in: -6...6) * u, y: 18 * u, duration: 1.4),
                .sequence([.wait(forDuration: 0.7), .fadeOut(withDuration: 0.7)]),
            ]),
            .removeFromParent(),
        ]))
    }


    // MARK: RAM saturée : elle halète, s'évente et transpire

    private func startOverloaded() {
        guard let otter else { return }
        // Petit tremblement latéral rapide, comme un moteur qui peine.
        let jitter = SKAction.sequence([
            .moveBy(x: 2.5 * u, y: 0, duration: 0.06),
            .moveBy(x: -5 * u, y: 0, duration: 0.12),
            .moveBy(x: 2.5 * u, y: 0, duration: 0.06),
            .wait(forDuration: 0.5),
        ])
        otter.run(.repeatForever(jitter), withKey: "jitter")

        let spawn = SKAction.run { [weak self] in self?.spawnSweat() }
        run(.repeatForever(.sequence([spawn, .wait(forDuration: 0.9)])), withKey: "sweat")
    }

    private func spawnSweat() {
        let drop = SKLabelNode(text: "💦")
        drop.name = "fx"
        drop.fontSize = fs(10)
        drop.alpha = 0
        // Alternance des deux tempes.
        let side: CGFloat = Bool.random() ? 0.3 : 0.7
        drop.position = CGPoint(x: size.width * side, y: size.height * 0.68)
        addChild(drop)
        drop.run(.sequence([
            .fadeIn(withDuration: 0.1),
            .group([
                .moveBy(x: (side < 0.5 ? -8 : 8) * u, y: -6 * u, duration: 0.7),
                .fadeOut(withDuration: 0.7),
            ]),
            .removeFromParent(),
        ]))
    }

    // MARK: Concentration : casque sur les oreilles, elle ne bouge plus

    /// Pomodoro en cours : la pose dessinée porte déjà le casque et le minuteur.
    /// Rien qui clignote ni qui saute : la mascotte doit signaler « je bosse »
    /// sans redevenir elle-même une source de distraction — ce serait
    /// contredire la fonctionnalité qu'elle annonce. Seule reste la
    /// respiration lente de `focused.bobDuration`.
    private func startFocused() {}

    // MARK: RDV imminent : elle regarde l'heure

    private func startMeetingSoon() {
        guard let otter else { return }
        // Elle se penche d'un côté puis de l'autre, comme on cherche l'horloge.
        let lean = SKAction.sequence([
            .rotate(toAngle: 0.10, duration: 0.5),
            .rotate(toAngle: -0.10, duration: 0.5),
        ])
        lean.timingMode = .easeInEaseOut
        otter.run(.repeatForever(lean), withKey: "lean")

        let spawn = SKAction.run { [weak self] in self?.spawnClock() }
        run(.repeatForever(.sequence([spawn, .wait(forDuration: 1.6)])), withKey: "clock")
    }

    private func spawnClock() {
        let clock = SKLabelNode(text: "⏰")
        clock.name = "fx"
        clock.fontSize = fs(12)
        clock.alpha = 0
        clock.position = CGPoint(x: size.width * 0.68, y: size.height * 0.66)
        addChild(clock)
        clock.run(.sequence([
            .fadeIn(withDuration: 0.15),
            .group([
                .sequence([
                    .rotate(byAngle: 0.25, duration: 0.08),
                    .rotate(byAngle: -0.5, duration: 0.16),
                    .rotate(byAngle: 0.25, duration: 0.08),
                ]),
                .sequence([.wait(forDuration: 0.6), .fadeOut(withDuration: 0.4)]),
            ]),
            .removeFromParent(),
        ]))
    }

    // MARK: Nuit : la lune est là, elle bâille

    private func startNight() {
        let moon = SKLabelNode(text: "🌙")
        moon.name = "fx"
        moon.fontSize = fs(12)
        moon.alpha = 0.85
        moon.position = CGPoint(x: size.width * 0.76, y: size.height * 0.76)
        addChild(moon)

        // Bien plus espacé que les Zzz de `sleepy` : la nuit, elle somnole,
        // elle ne dort pas encore.
        let spawn = SKAction.run { [weak self] in self?.spawnZ() }
        run(.repeatForever(.sequence([spawn, .wait(forDuration: 3.4)])), withKey: "zzz")
    }

    // MARK: Effets (nodes nommés "fx")

    private func clearEffects() {
        otter?.childNode(withName: "hat")?.removeFromParent()
        for key in ["zzz", "sparkle", "drops", "notes", "sweat", "clock", "signature", "reaction", "confetti"] {
            removeAction(forKey: key)
        }
        otter?.removeAction(forKey: "swim")
        otter?.removeAction(forKey: "shiver")
        otter?.removeAction(forKey: "jitter")
        otter?.removeAction(forKey: "lean")
        otter?.removeAction(forKey: "look")
        otter?.zRotation = 0
        temporaryPose = nil
        enumerateChildNodes(withName: "fx") { node, _ in node.removeFromParent() }
        // Les effets accrochés AU CORPS ne sont pas des enfants de la scène :
        // sans cette seconde passe, ils survivaient au changement d'humeur.
        otter?.enumerateChildNodes(withName: "fx") { node, _ in node.removeFromParent() }
    }

    private func startZzz() {
        let spawn = SKAction.run { [weak self] in self?.spawnZ() }
        run(.repeatForever(.sequence([spawn, .wait(forDuration: 1.4)])), withKey: "zzz")
    }

    private func spawnZ() {
        let label = SKLabelNode(text: "z")
        label.name = "fx"
        label.fontName = "Menlo-Bold"
        label.fontSize = fs(12)
        label.fontColor = SKColor(white: 1, alpha: 0.85)
        label.position = CGPoint(x: size.width * 0.62, y: size.height * 0.62)
        addChild(label)
        label.run(.sequence([
            .group([.moveBy(x: 10 * u, y: 20 * u, duration: 1.6), .fadeOut(withDuration: 1.6)]),
            .removeFromParent(),
        ]))
    }

    private func startSparkle() {
        let spawn = SKAction.run { [weak self] in self?.spawnSparkle() }
        run(.repeatForever(.sequence([spawn, .wait(forDuration: 0.9)])), withKey: "sparkle")
    }

    private func spawnSparkle() {
        let label = SKLabelNode(text: "✨")
        label.name = "fx"
        label.fontSize = fs(12)
        label.alpha = 0
        label.position = CGPoint(x: size.width * 0.66, y: size.height * 0.66)
        addChild(label)
        label.run(.sequence([
            .fadeIn(withDuration: 0.2),
            .wait(forDuration: 0.3),
            .fadeOut(withDuration: 0.3),
            .removeFromParent(),
        ]))
    }

    // MARK: Batterie faible : elle se cache derrière un mur et tremble

    private func startWorried() {
        guard let otter else { return }
        otter.run(.moveBy(x: 0, y: -5 * u, duration: 0.2)) // s'accroupit
        let shiver = SKAction.sequence([
            .rotate(toAngle: 0.06, duration: 0.07),
            .rotate(toAngle: -0.06, duration: 0.07),
        ])
        otter.run(.repeatForever(shiver), withKey: "shiver")
        startDrops()
    }

    private func startDrops() {
        let spawn = SKAction.run { [weak self] in self?.spawnDrop() }
        run(.repeatForever(.sequence([spawn, .wait(forDuration: 1.2)])), withKey: "drops")
    }

    private func spawnDrop() {
        let drop = SKLabelNode(text: "💧")
        drop.name = "fx"
        drop.fontSize = fs(11)
        drop.position = CGPoint(x: size.width * 0.64, y: size.height * 0.6)
        addChild(drop)
        drop.run(.sequence([
            .group([.moveBy(x: 6 * u, y: -2 * u, duration: 0.8), .fadeOut(withDuration: 0.8)]),
            .removeFromParent(),
        ]))
    }

    // MARK: Événements ponctuels

    func play(_ event: OtterEvent) {
        switch event {
        case .celebrate: celebrate()
        case .snapshot: snapshot()
        case .caught: caught()
        case .pomodoroDone: pomodoroDone()
        case .alarm: alarm()
        }
    }

    /// Capture d'écran : un vrai flash d'appareil photo, court et sec.
    private func snapshot() {
        let flash = SKSpriteNode(color: .white, size: size)
        flash.name = "fx"
        flash.position = center
        flash.zPosition = 10
        flash.alpha = 0
        addChild(flash)
        flash.run(.sequence([
            .fadeAlpha(to: 0.55, duration: 0.05),
            .fadeOut(withDuration: 0.28),
            .removeFromParent(),
        ]))

        let camera = SKLabelNode(text: "📸")
        camera.name = "fx"
        camera.fontSize = fs(14)
        camera.position = CGPoint(x: size.width * 0.5, y: size.height * 0.72)
        camera.setScale(0.4)
        addChild(camera)
        camera.run(.sequence([
            .group([.scale(to: 1, duration: 0.18), .moveBy(x: 0, y: 6 * u, duration: 0.18)]),
            .wait(forDuration: 0.35),
            .fadeOut(withDuration: 0.25),
            .removeFromParent(),
        ]))
        showPose(.etincelle, for: 1.0)
        hop()
    }

    /// Fichier déposé sur l'étagère : elle l'attrape au vol.
    private func caught() {
        let parcel = SKLabelNode(text: "📦")
        parcel.name = "fx"
        parcel.fontSize = fs(13)
        parcel.position = CGPoint(x: size.width * 0.5, y: size.height * 1.05)
        addChild(parcel)

        let fall = SKAction.move(to: CGPoint(x: size.width * 0.5, y: size.height * 0.56), duration: 0.32)
        fall.timingMode = .easeIn
        parcel.run(.sequence([
            fall,
            .group([.scale(to: 0.6, duration: 0.18), .fadeOut(withDuration: 0.18)]),
            .removeFromParent(),
        ]))
        // Elle se baisse pour réceptionner, puis se redresse.
        otter?.run(.sequence([
            .wait(forDuration: 0.24),
            .moveBy(x: 0, y: -5 * u, duration: 0.08),
            .moveBy(x: 0, y: 5 * u, duration: 0.2),
        ]))
    }

    /// Session de travail bouclée : clin d'œil, elle s'étire et souffle.
    private func pomodoroDone() {
        guard let otter else { return }
        showPose(.clinOeil, for: 1.6)
        otter.run(.sequence([
            .scaleX(to: 1.14, y: 0.92, duration: 0.22),
            .scaleX(to: 1.0, y: 1.0, duration: 0.30),
        ]))
        let mark = SKLabelNode(text: "✅")
        mark.name = "fx"
        mark.fontSize = fs(14)
        mark.alpha = 0
        mark.position = CGPoint(x: size.width * 0.5, y: size.height * 0.74)
        addChild(mark)
        mark.run(.sequence([
            .group([.fadeIn(withDuration: 0.15), .moveBy(x: 0, y: 8 * u, duration: 0.5)]),
            .wait(forDuration: 0.5),
            .fadeOut(withDuration: 0.35),
            .removeFromParent(),
        ]))
    }

    /// Approbation d'une action Claude Code : elle brandit sa liste cochée.
    private func celebrate() {
        showPose(.approuve, for: 1.6)
        hop()
    }

    /// Réveil du Pense-bête : elle fait signe et une cloche s'agite au-dessus.
    private func alarm() {
        showPose(.salut, for: 2.4)
        hop()
        let bell = SKLabelNode(text: "🔔")
        bell.name = "fx"
        bell.fontSize = fs(14)
        bell.position = CGPoint(x: size.width * 0.5, y: size.height * 0.76)
        addChild(bell)
        let ring = SKAction.sequence([
            .rotate(toAngle: 0.35, duration: 0.08),
            .rotate(toAngle: -0.35, duration: 0.08),
        ])
        bell.run(.sequence([
            .repeat(ring, count: 8),
            .rotate(toAngle: 0, duration: 0.06),
            .fadeOut(withDuration: 0.3),
            .removeFromParent(),
        ]))
    }

    // MARK: Anniversaire

    /// Jour J : chapeau de fête sur la tête, elle danse, des confettis tombent.
    private func startBirthday() {
        guard let otter else { return }
        otter.addChild(makePartyHat())
        startSwim() // le même pas de danse qu'en musique
        confettiBurst(count: 14)
        let rain = SKAction.run { [weak self] in self?.confettiBurst(count: 4) }
        run(.repeatForever(.sequence([.wait(forDuration: 2.5, withRange: 1.0), rain])), withKey: "confetti")
        loop(every: 3.2) { $0.hop() }
    }

    /// Cône rayé et pompon, posé sur le saumon de la pose « danse » (réglé
    /// sur un aperçu de l'image : un peu à droite du centre, 7 % au-dessus),
    /// penché vers la droite comme sa tête. Enfant de la mascotte : il suit
    /// sa respiration, ses sauts et son balancement.
    private func makePartyHat() -> SKNode {
        let side = otterSide
        let width = side * 0.2
        let height = side * 0.24
        let hat = SKNode()
        hat.name = "hat"
        hat.position = CGPoint(x: 0.02 * side, y: 0.07 * side)
        hat.zRotation = -0.12
        hat.zPosition = 2

        let cone = CGMutablePath()
        cone.move(to: CGPoint(x: -width / 2, y: 0))
        cone.addLine(to: CGPoint(x: width / 2, y: 0))
        cone.addLine(to: CGPoint(x: 0, y: height))
        cone.closeSubpath()
        let body = SKShapeNode(path: cone)
        body.fillColor = NSColor(red: 1.0, green: 0.42, blue: 0.62, alpha: 1)
        body.strokeColor = NSColor(white: 0.2, alpha: 0.9)
        body.lineWidth = max(0.6, side * 0.012)
        body.lineJoin = .round
        hat.addChild(body)

        // Deux rayures jaunes, coupées au bord du cône.
        let crop = SKCropNode()
        let mask = SKShapeNode(path: cone)
        mask.fillColor = .white
        mask.strokeColor = .clear
        crop.maskNode = mask
        for fraction in [0.25, 0.58] {
            let stripe = SKSpriteNode(
                color: NSColor(red: 1.0, green: 0.85, blue: 0.3, alpha: 1),
                size: CGSize(width: width * 1.4, height: height * 0.11)
            )
            stripe.position = CGPoint(x: 0, y: height * fraction)
            stripe.zRotation = -0.35
            crop.addChild(stripe)
        }
        hat.addChild(crop)

        let pompom = SKShapeNode(circleOfRadius: side * 0.035)
        pompom.position = CGPoint(x: 0, y: height)
        pompom.fillColor = NSColor(red: 1.0, green: 0.85, blue: 0.3, alpha: 1)
        pompom.strokeColor = NSColor(white: 0.2, alpha: 0.9)
        pompom.lineWidth = max(0.6, side * 0.012)
        hat.addChild(pompom)
        return hat
    }

    /// Petits confettis de couleur qui tombent en tournoyant.
    private func confettiBurst(count: Int) {
        let colors: [NSColor] = [
            NSColor(red: 1.0, green: 0.42, blue: 0.62, alpha: 1),
            NSColor(red: 1.0, green: 0.85, blue: 0.3, alpha: 1),
            NSColor(red: 0.35, green: 0.85, blue: 0.8, alpha: 1),
            NSColor(red: 0.55, green: 0.6, blue: 1.0, alpha: 1),
        ]
        for _ in 0..<count {
            let piece = SKSpriteNode(
                color: colors.randomElement() ?? .white,
                size: CGSize(width: max(2, 3 * u), height: max(1.5, 1.8 * u))
            )
            piece.name = "fx"
            piece.zPosition = 5
            piece.position = CGPoint(
                x: CGFloat.random(in: 0...size.width),
                y: size.height + CGFloat.random(in: 0...(6 * u))
            )
            piece.zRotation = CGFloat.random(in: 0...(.pi))
            addChild(piece)
            let duration = TimeInterval.random(in: 1.2...2.0)
            piece.run(.sequence([
                .group([
                    .moveBy(x: CGFloat.random(in: -8...8) * u, y: -size.height - 8 * u, duration: duration),
                    .rotate(byAngle: .pi * CGFloat.random(in: 2...4), duration: duration),
                    .sequence([.wait(forDuration: duration * 0.7), .fadeOut(withDuration: duration * 0.3)]),
                ]),
                .removeFromParent(),
            ]))
        }
    }
}
