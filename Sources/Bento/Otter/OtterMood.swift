import Foundation

/// Humeur de la mascotte, pilotée par le contexte (survol, charge, demande Claude Code, inactivité).
enum OtterMood: String {
    case idle     // au repos, respire doucement
    case happy    // en charge, contente
    case curious  // une demande Claude Code arrive
    case playful  // l'utilisateur ouvre l'encoche
    case swimming // musique en cours : elle danse
    case worried    // batterie faible, elle se cache derrière un mur
    case sleepy     // inactivité prolongée
    case overloaded // pression mémoire : la RAM sature, elle s'essouffle
    case focused    // Pomodoro en cours : casque sur les oreilles, elle bosse
    case meetingSoon // un RDV commence dans moins de 5 min : elle regarde l'heure
    case night       // il fait nuit et rien ne se passe : allongée sous la lune
    case birthday    // jour d'anniversaire : chapeau de fête, danse et confettis

    /// Pose dessinée associée.
    var pose: MascotPose {
        switch self {
        case .idle: return .repos
        case .happy: return .contente
        case .curious: return .surprise
        case .playful: return .salut
        case .swimming: return .danse
        case .worried: return .cachee
        case .sleepy: return .somnole
        case .overloaded: return .stress
        case .focused: return .concentree
        case .meetingSoon: return .interroge
        case .night: return .allongee
        case .birthday: return .danse
        }
    }

    /// Durée d'un cycle de balancement/respiration, en secondes.
    var bobDuration: Double {
        switch self {
        case .idle: return 1.8
        case .happy: return 0.9
        case .curious: return 0.6
        case .playful: return 1.0
        case .swimming: return 1.2
        case .worried: return 0.5
        case .sleepy: return 2.8
        case .overloaded: return 0.35 // respiration courte : elle halète
        case .focused: return 2.4     // ample et régulière : elle est posée
        case .meetingSoon: return 0.7 // un peu pressée
        case .night: return 3.2       // encore plus lente que sleepy
        case .birthday: return 0.8    // entraînante
        }
    }
}

/// Pose de la mascotte : une image de `Assets.xcassets/Mascotte`, découpée
/// dans `docs/mascotte-bento.png` par `scripts/cut_mascot.swift`.
enum MascotPose: String {
    case repos, contente, surprise, salut, danse, cachee, somnole
    case stress, concentree, interroge, allongee
    case yeuxFermes = "yeux-fermes" // clignement
    case approuve   // action Claude Code approuvée
    case clinOeil = "clin-oeil" // Pomodoro terminé
    case etincelle  // capture d'écran

    var assetName: String { "mascotte-\(rawValue)" }
}

/// Événement ponctuel joué par la mascotte (distinct d'une humeur persistante).
///
/// Une humeur dit « voilà où on en est » ; un événement dit « ça vient de se
/// passer ». C'est la deuxième catégorie qui rend la mascotte vivante : sans
/// elle, rien ne réagit à ce que fait l'utilisateur dans la seconde.
enum OtterEvent {
    case celebrate // une action Claude Code est approuvée : elle brandit sa liste cochée
    case snapshot  // une capture d'écran vient d'être prise
    case caught    // un fichier vient d'être déposé sur l'étagère
    case pomodoroDone // une session de travail est allée au bout
    case alarm     // un réveil du Pense-bête sonne
}

/// Jeton pour déclencher un événement via onChange SwiftUI (l'id force le changement).
struct OtterEventToken: Equatable {
    let id = UUID()
    let event: OtterEvent

    static func == (lhs: OtterEventToken, rhs: OtterEventToken) -> Bool {
        lhs.id == rhs.id
    }
}
