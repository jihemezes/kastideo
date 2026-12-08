import SwiftUI
import CryptoKit
#if !os(tvOS)
import LocalAuthentication
#endif

/// Code PIN facultatif des contenus adultes (Mac, iPhone / iPad, Apple TV) : s'il est défini, il est demandé pour
/// activer l'affichage des contenus adultes. Sans code, rien ne change. Même format que la version Android
/// (« sel:empreinte SHA-256 », clé adult.pin). Sur iPhone, iPad et Mac, Face ID / Touch ID peut remplacer la saisie.
enum AdultPin {
    static let key = "adult.pin"
    static let biometricsKey = "adult.biometrics"

    static var isSet: Bool { (UserDefaults.standard.string(forKey: key) ?? "").contains(":") }

    static func check(_ pin: String) -> Bool {
        let stored = UserDefaults.standard.string(forKey: key) ?? ""
        guard let i = stored.firstIndex(of: ":") else { return true }
        return hash(salt: String(stored[..<i]), pin: pin) == String(stored[stored.index(after: i)...])
    }

    /// Définit le code (4 à 8 chiffres) ; `nil` le supprime.
    static func set(_ pin: String?) {
        guard let pin, !pin.isEmpty else {
            UserDefaults.standard.removeObject(forKey: key)
            return
        }
        var bytes = [UInt8](repeating: 0, count: 9)
        for i in bytes.indices { bytes[i] = UInt8.random(in: 0...255) }
        let salt = Data(bytes).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_")
        UserDefaults.standard.set("\(salt):\(hash(salt: salt, pin: pin))", forKey: key)
    }

    static func isValid(_ pin: String) -> Bool { (4...8).contains(pin.count) && pin.allSatisfy(\.isNumber) }

    private static func hash(salt: String, pin: String) -> String {
        SHA256.hash(data: Data("kastideo:\(salt):\(pin)".utf8)).map { String(format: "%02x", $0) }.joined()
    }

    /// Face ID / Touch ID disponible sur cet appareil (jamais sur Apple TV).
    static var biometricsAvailable: Bool {
        #if os(tvOS)
        return false
        #else
        return LAContext().canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
        #endif
    }

    static var biometricsEnabled: Bool { UserDefaults.standard.bool(forKey: biometricsKey) && biometricsAvailable }

    /// Déverrouillage biométrique (true si réussi).
    static func unlockWithBiometrics() async -> Bool {
        #if os(tvOS)
        return false
        #else
        let context = LAContext()
        return (try? await context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics,
                                                   localizedReason: String(localized: "Afficher les contenus adultes"))) ?? false
        #endif
    }
}

/// Interrupteur « contenus adultes » : demande le code (ou Face ID / Touch ID) pour l'activer quand un code est défini.
struct AdultToggle: View {
    let title: LocalizedStringKey
    /// Appelé après chaque changement (recalcul des listes).
    var onChange: () -> Void = {}

    @AppStorage("adult.show") private var showAdult = false
    @State private var asking = false

    var body: some View {
        Toggle(title, isOn: Binding(get: { showAdult }, set: { value in
            if value && AdultPin.isSet {
                Task { await unlock() }
            } else {
                showAdult = value
                onChange()
            }
        }))
        .sheet(isPresented: $asking) {
            AdultPinSheet(mode: .unlock) { ok in
                asking = false
                if ok { showAdult = true; onChange() }
            }
        }
    }

    private func unlock() async {
        if AdultPin.biometricsEnabled, await AdultPin.unlockWithBiometrics() {
            showAdult = true
            onChange()
            return
        }
        asking = true
    }
}

/// Réglages du code PIN facultatif : définir, modifier, supprimer ; Face ID / Touch ID.
struct AdultPinSettings: View {
    @AppStorage(AdultPin.key) private var stored = ""
    @AppStorage(AdultPin.biometricsKey) private var biometrics = false
    @State private var sheet: AdultPinSheet.Mode?

    var body: some View {
        let isSet = stored.contains(":")
        Button(isSet ? String(localized: "Modifier le code PIN…") : String(localized: "Protéger par un code PIN…")) {
            sheet = isSet ? .change : .create
        }
        if isSet {
            Button(String(localized: "Supprimer le code PIN"), role: .destructive) { sheet = .remove }
            if AdultPin.biometricsAvailable {
                Toggle("Déverrouiller avec Face ID / Touch ID", isOn: $biometrics)
            }
        }
        Text("Facultatif : sans code, l'interrupteur s'active librement. Avec un code, il est demandé pour afficher les contenus adultes.")
            .font(.caption)
            .foregroundStyle(.secondary)
            .sheet(item: $sheet) { mode in
                AdultPinSheet(mode: mode) { _ in sheet = nil }
            }
    }
}

/// Saisie du code : déverrouiller, créer (deux fois), modifier (ancien puis nouveau), supprimer (ancien).
struct AdultPinSheet: View {
    enum Mode: String, Identifiable { case unlock, create, change, remove; var id: String { rawValue } }

    let mode: Mode
    let done: (Bool) -> Void

    @State private var step = 0
    @State private var first = ""
    @State private var entry = ""
    @State private var error: String?
    @FocusState private var focused: Bool

    private var prompt: String {
        switch (mode, step) {
        case (.unlock, _): return String(localized: "Code PIN des contenus adultes")
        case (.remove, _): return String(localized: "Code PIN actuel")
        case (.change, 0): return String(localized: "Code PIN actuel")
        case (.create, 0), (.change, 1): return String(localized: "Nouveau code (4 à 8 chiffres)")
        default: return String(localized: "Confirmez le nouveau code")
        }
    }

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "lock.fill").font(.system(size: 34)).foregroundStyle(.orange)
            Text(prompt).font(.headline)
            SecureField("Code", text: $entry)
                #if os(iOS)
                .keyboardType(.numberPad)
                #endif
                .focused($focused)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 260)
                .onSubmit(validate)
            if let error { Text(error).font(.callout).foregroundStyle(.red) }
            HStack(spacing: 16) {
                Button("Annuler", role: .cancel) { done(false) }
                Button("Valider", action: validate).buttonStyle(.borderedProminent)
            }
        }
        .padding(30)
        .onAppear { focused = true }
    }

    private func validate() {
        let pin = entry.trimmingCharacters(in: .whitespaces)
        entry = ""
        switch (mode, step) {
        case (.unlock, _):
            if AdultPin.check(pin) { done(true) } else { error = String(localized: "Code incorrect.") }
        case (.remove, _):
            if AdultPin.check(pin) { AdultPin.set(nil); done(true) } else { error = String(localized: "Code incorrect.") }
        case (.change, 0):
            if AdultPin.check(pin) { step = 1; error = nil } else { error = String(localized: "Code incorrect.") }
        case (.create, 0), (.change, 1):
            guard AdultPin.isValid(pin) else { error = String(localized: "4 à 8 chiffres."); return }
            first = pin
            step = mode == .create ? 1 : 2
            error = nil
        default:
            if pin == first { AdultPin.set(pin); done(true) } else { error = String(localized: "Les deux codes sont différents."); step = mode == .create ? 0 : 1 }
        }
    }
}
