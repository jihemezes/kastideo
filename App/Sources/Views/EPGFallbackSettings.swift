import SwiftUI
import KastideoCore

/// Réglages : « Guides TV » — état du guide de chaque source, guide complémentaire fusionné (xmltvfr.fr ou autre
/// adresse XMLTV), utilisé aussi pour les chaînes du monde. Mac, iPhone/iPad et Apple TV.
struct EPGFallbackSettingsSection: View {
    @Environment(LibraryStore.self) private var store
    @State private var enabled = EPGKeys.fallbackEnabled
    @State private var urlText = EPGKeys.fallbackURLText

    var body: some View {
        AccentSection("Guides TV") {
            ForEach(store.sources.filter { $0.kind.isIPTV && $0.isEnabled }) { source in
                sourceRow(source)
            }
            Toggle("Fusionner avec un guide complémentaire", isOn: $enabled)
                .onChange(of: enabled) { _, value in store.setFallbackEnabled(value) }
            if enabled || WorldCatalog.isEnabled {
                HStack {
                    TextField("Adresse du guide (XMLTV, .xml ou .xml.gz)", text: $urlText)
                        .onSubmit { choose(urlText) }
                        #if os(iOS)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        #endif
                    GuidePresetMenu(title: String(localized: "Choisir"), includeProvider: false) { url in
                        urlText = url
                        choose(url)
                    }
                    .fixedSize()
                }
                HStack {
                    status
                    Spacer()
                    if store.fallbackStatus.isLoading { ProgressView() }
                    Button("Actualiser maintenant") { choose(urlText) }
                        .disabled(store.fallbackStatus.isLoading)
                }
            }
            Text("Le guide de votre fournisseur reste prioritaire : le guide complémentaire remplit seulement les chaînes qui n'ont pas de programme, en les rapprochant par leur nom (« |FR| TF1 FHD » → TF1). Il donne aussi leur programme aux chaînes du monde françaises, belges et suisses. Guide gratuit et communautaire de xmltvfr.fr, rechargé toutes les 12 heures. En cas d'échec, le dernier guide reçu est conservé.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func choose(_ url: String) {
        EPGKeys.remember(url)
        store.setFallbackURL(url)
    }

    @ViewBuilder
    private func sourceRow(_ source: Source) -> some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(source.name).font(.callout.weight(.semibold))
                if let error = store.epgErrors[source.id] {
                    Label(error, systemImage: "exclamationmark.triangle.fill").font(.caption).foregroundStyle(.orange)
                }
                let count = store.epgCounts[source.id] ?? 0
                Text(count > 0 ? String(localized: "\(count) programmes (guide du fournisseur)")
                               : String(localized: "Aucun programme du fournisseur"))
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Button("Recharger") { store.reloadGuide(for: source.id) }
        }
    }

    @ViewBuilder
    private var status: some View {
        let state = store.fallbackStatus
        if let error = state.error {
            Label(error, systemImage: "exclamationmark.triangle.fill")
                .font(.caption)
                .foregroundStyle(.orange)
        } else if let date = state.updated {
            Text("\(state.channelCount) chaînes, \(state.matchedChannels) reliées à vos chaînes · mis à jour \(date.formatted(.relative(presentation: .named)))")
                .font(.caption)
                .foregroundStyle(.secondary)
        } else if !state.isLoading {
            Text("Pas encore chargé.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

/// Menu de choix d'un guide XMLTV : guide du fournisseur (automatique), guides xmltvfr.fr et adresses personnelles
/// déjà utilisées. `pick("")` = guide du fournisseur.
struct GuidePresetMenu: View {
    var title: String
    var includeProvider = true
    let pick: (String) -> Void

    var body: some View {
        Menu(title) {
            if includeProvider {
                Button("Guide du fournisseur (automatique)") { pick("") }
                Divider()
            }
            ForEach(EPGKeys.presets, id: \.url) { preset in
                Button(preset.label) { pick(preset.url) }
            }
            let custom = EPGKeys.customGuides
            if !custom.isEmpty {
                Divider()
                ForEach(custom, id: \.self) { url in
                    Button(url) { pick(url) }
                }
            }
        }
    }
}

/// Bandeau du Guide TV : un guide n'a pas pu être rechargé. Le dernier guide reçu reste affiché.
struct GuideErrorBanner: View {
    @Environment(LibraryStore.self) private var store

    var body: some View {
        let failed = store.sources.filter { $0.kind.isIPTV && $0.isEnabled && store.epgErrors[$0.id] != nil }
        if let source = failed.first, let error = store.epgErrors[source.id] {
            HStack(spacing: 10) {
                Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Guide de « \(source.name) » non rechargé").font(.callout.weight(.semibold))
                    Text(error).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                    if (store.epgCounts[source.id] ?? 0) > 0 {
                        Text("Le dernier guide reçu reste affiché.").font(.caption).foregroundStyle(.secondary)
                    }
                }
                Spacer(minLength: 0)
                Button("Réessayer") { store.reloadGuide(for: source.id) }
                    .frame(minHeight: 44)
            }
            .padding(10)
            .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
            .padding(.horizontal)
        }
    }
}
