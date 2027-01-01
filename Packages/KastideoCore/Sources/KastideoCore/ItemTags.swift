import Foundation

/// Petites infos affichées sous une vignette pour distinguer des titres identiques (recherche, grilles TV) :
/// type, année, qualité et langue déduites du nom ou de la catégorie du fournisseur, catégorie.
/// Même logique que desktop/lib/core/item_tags.dart.
public struct ItemTags: Equatable, Sendable {
    /// « Film », « Série », « Direct »… (clé de traduction française).
    public var kind: String
    public var year: Int?
    /// « 4K », « FHD », « HD », « SD », « HDR », « HEVC ».
    public var quality: [String]
    /// « MULTI », « VOSTFR », « VF », « VO », ou code de langue du préfixe (« FR », « EN »…).
    public var language: [String]
    public var category: String

    /// Ligne courte : « Film · 2026 · 4K · VOSTFR ».
    public func line(kindLabel: String) -> String {
        ([kindLabel] + (year.map { [String($0)] } ?? []) + quality + language).joined(separator: " · ")
    }

    public static func kindKey(_ kind: MediaKind) -> String {
        switch kind {
        case .live: return "Direct"
        case .movie: return "Film"
        case .series: return "Série"
        case .episode: return "Épisode"
        }
    }

    public static func make(_ item: MediaItem) -> ItemTags {
        let text = item.name + " " + item.group
        let words = tokens(text)
        var quality: [String] = []
        func addQ(_ q: String) { if !quality.contains(q) { quality.append(q) } }
        if words.contains(where: { ["4K", "UHD", "2160P"].contains($0) }) { addQ("4K") }
        else if words.contains(where: { ["FHD", "1080P", "1080"].contains($0) }) { addQ("FHD") }
        else if words.contains(where: { ["HD", "720P"].contains($0) }) { addQ("HD") }
        else if words.contains("SD") { addQ("SD") }
        if words.contains(where: { $0.hasPrefix("HDR") || $0 == "DV" || $0 == "DOLBYVISION" }) { addQ("HDR") }
        if words.contains(where: { ["HEVC", "H265", "X265"].contains($0) }) { addQ("HEVC") }
        if words.contains("LIGHT") { addQ("Light") }

        var language: [String] = []
        func addL(_ l: String) { if !language.contains(l) { language.append(l) } }
        if words.contains("MULTI") { addL("MULTI") }
        if words.contains(where: { $0 == "VOSTFR" || $0 == "VOST" || $0 == "SUBFRENCH" }) { addL("VOSTFR") }
        if words.contains(where: { ["VF", "VFF", "VFQ", "FRENCH", "TRUEFRENCH"].contains($0) }) { addL("VF") }
        if words.contains("VO") { addL("VO") }
        if language.isEmpty, let prefix = prefixLanguage(item.group) ?? prefixLanguage(item.name) { addL(prefix) }
        let year = item.year ?? yearIn(item.name)
        return ItemTags(kind: kindKey(item.kind), year: year, quality: quality, language: language,
                        category: item.group.trimmingCharacters(in: .whitespaces))
    }

    static func tokens(_ text: String) -> Set<String> {
        Set(text.uppercased().components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty })
    }

    /// Préfixe de langue ou de pays d'un nom de fournisseur : « FR | Films », « |EN| … », « [DE] … », « FR: … ».
    static func prefixLanguage(_ text: String) -> String? {
        let t = text.trimmingCharacters(in: .whitespaces)
        let pattern = "^[\\[|(]?\\s*([A-Za-z]{2,3})\\s*[\\]|):\\-]"
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let m = regex.firstMatch(in: t, range: NSRange(t.startIndex..., in: t)),
              let r = Range(m.range(at: 1), in: t) else { return nil }
        let code = t[r].uppercased()
        let known: Set<String> = ["FR", "EN", "UK", "US", "DE", "ES", "IT", "PT", "AR", "TR", "NL", "BE", "CH", "CA", "QC", "AF", "MA", "DZ", "TN", "PL", "RU", "IN", "VOST", "VF", "MULTI"]
        return known.contains(code) ? code : nil
    }

    static func yearIn(_ text: String) -> Int? {
        guard let regex = try? NSRegularExpression(pattern: "(?<![0-9])(19[3-9][0-9]|20[0-4][0-9])(?![0-9])") else { return nil }
        let matches = regex.matches(in: text, range: NSRange(text.startIndex..., in: text))
        guard let last = matches.last, let r = Range(last.range, in: text) else { return nil }
        return Int(text[r])
    }
}
