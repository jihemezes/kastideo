import SwiftUI

extension View {
    /// Titre de rubrique des Réglages : en couleur d'accent, gras et plus grand, pour bien se repérer (Mac, iPhone,
    /// iPad, Apple TV). Sur iPhone/iPad, sans les majuscules forcées des en-têtes de liste.
    @ViewBuilder
    func settingsHeader() -> some View {
        #if os(macOS)
        self.font(.title3.weight(.bold)).foregroundStyle(Color.accentColor)
        #elseif os(tvOS)
        self.font(.title3.weight(.bold)).foregroundStyle(Color.accentColor)
        #else
        self.font(.title3.weight(.bold)).foregroundStyle(Color.accentColor).textCase(nil)
        #endif
    }
}

/// Section de formulaire dont le titre est mis en valeur (couleur d'accent, gras, plus grand) sur toutes les plateformes Apple.
struct AccentSection<Content: View>: View {
    let title: LocalizedStringKey
    @ViewBuilder let content: () -> Content

    init(_ title: LocalizedStringKey, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.content = content
    }

    var body: some View {
        Section {
            content()
        } header: {
            Text(title).settingsHeader()
        }
    }
}
