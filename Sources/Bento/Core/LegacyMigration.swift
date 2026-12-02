import Foundation

/// Reprend les données d'OtterIsland au premier lancement de Bento.
///
/// Bento a un nouvel identifiant (`com.projetselodie.bento`) : pour macOS,
/// c'est une autre app, avec des réglages et un dossier vides. On recopie
/// donc, une seule fois :
/// - les réglages (préférences `com.otterwise.otterisland`) ;
/// - le presse-papier, les captures, l'étagère et l'historique
///   (Application Support/OtterIsland) ;
/// - le branchement Claude Code, s'il était fait : le relais vit désormais
///   dans `~/.bento`.
///
/// On COPIE sans rien effacer : OtterIsland peut encore être installée, et
/// doit continuer de marcher. Ce qui existe déjà côté Bento n'est jamais
/// écrasé. Les autorisations macOS (Accessibilité…), elles, ne se recopient
/// pas : elles sont liées à l'app, il faut les redonner une fois.
enum LegacyMigration {
    private static let legacyDomain = "com.otterwise.otterisland"
    private static let legacyFolder = "OtterIsland"
    private static let legacyHookScript = ".otterisland/claude-notify.sh"
    private static let doneKey = "legacyMigrationFromOtterIslandDone"

    /// À appeler avant de lire les réglages (`OtterSettings`).
    static func runIfNeeded() {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: doneKey) else { return }
        migrateSettings(into: defaults)
        migrateFiles()
        migrateClaudeHook()
        defaults.set(true, forKey: doneKey)
    }

    private static func migrateSettings(into defaults: UserDefaults) {
        guard let legacy = defaults.persistentDomain(forName: legacyDomain) else { return }
        for (key, value) in legacy where defaults.object(forKey: key) == nil {
            // Positions des icônes de barre des menus : propres à l'ancienne
            // app, macOS les gère lui-même.
            if key.hasPrefix("NSStatusItem") { continue }
            defaults.set(value, forKey: key)
        }
    }

    private static func migrateFiles() {
        let fm = FileManager.default
        guard let support = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else { return }
        let old = support.appendingPathComponent(legacyFolder, isDirectory: true)
        guard let names = try? fm.contentsOfDirectory(atPath: old.path) else { return }
        let new = Persistence.directory
        for name in names {
            let destination = new.appendingPathComponent(name)
            guard !fm.fileExists(atPath: destination.path) else { continue }
            try? fm.copyItem(at: old.appendingPathComponent(name), to: destination)
        }
    }

    /// Le hook installé par OtterIsland relaie vers `~/.otterisland/inbox`,
    /// que Bento ne surveille pas. On le réinstalle : la même entrée dans les
    /// réglages de Claude Code, qui pointe vers le relais de `~/.bento`.
    private static func migrateClaudeHook() {
        let settings = AIHookInstaller.claudeSettings
        guard let text = try? String(contentsOf: settings, encoding: .utf8),
              text.contains(legacyHookScript) else { return }
        do {
            try AIHookInstaller.installClaudeHook()
        } catch {
            NSLog("Bento: reprise du branchement Claude Code impossible — \(error.localizedDescription)")
        }
    }
}
