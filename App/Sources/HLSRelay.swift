import Foundation
import Network
import KastideoCore

/// Relais HLS : transforme un direct HLS (.m3u8, par exemple une chaîne du monde) en flux continu .ts servi au moteur
/// VLC par 127.0.0.1, comme le relais des abonnements. VLC peut alors mettre en pause et lire en différé.
///
/// Fonctionnement : une tâche télécharge les segments au fil de la liste (meilleure qualité) et les ajoute à un fichier
/// temporaire ; une autre les envoie à VLC à son rythme. En pause, VLC cesse de lire, le téléchargement continue
/// (jusqu'à `maxBytes`) : la reprise se fait en différé. Les flux en fragments MP4 ou chiffrés ne se concatènent pas :
/// VLC est alors renvoyé vers l'adresse d'origine (lecture directe, sans pause).
final class HLSRelay: @unchecked Sendable {
    let client: NWConnection
    let source: URL
    private let session: URLSession
    private let lock = NSLock()
    private var written: Int64 = 0
    private var sent: Int64 = 0
    private var finished = false
    private var stopped = false
    private var tasks: [Task<Void, Never>] = []
    private let file: URL
    private var writer: FileHandle?
    private let started = Date()

    /// Différé maximal conservé sur l'appareil (au-delà, le téléchargement attend que la lecture avance).
    private let maxBytes: Int64 = {
        let minutes = Int64(UserDefaults.standard.object(forKey: "timeshift.maxMinutes") as? Int ?? 120)
        #if os(macOS)
        return min(minutes * 60 * 1_000_000, 8_000_000_000)
        #else
        return min(minutes * 60 * 1_000_000, 1_500_000_000)
        #endif
    }()

    init(client: NWConnection, source: URL, session: URLSession) {
        self.client = client
        self.source = source
        self.session = session
        file = FileManager.default.temporaryDirectory.appendingPathComponent("kastideo-hls-\(UUID().uuidString).ts")
    }

    func start() {
        tasks.append(Task { [weak self] in
            guard let self else { return }
            await self.run()
        })
        watchClient()
    }

    /// Arrêt : tâches annulées, connexion VLC fermée, fichier temporaire supprimé.
    func stop(reason: String?) {
        lock.lock()
        let already = stopped
        stopped = true
        let running = tasks
        lock.unlock()
        guard !already else { return }
        running.forEach { $0.cancel() }
        client.cancel()
        try? writer?.close()
        try? FileManager.default.removeItem(at: file)
        if let reason {
            PlaybackLog.shared.note(String(format: "Relais HLS : arrêté (%@, après %.0f s, %@)", reason, Date().timeIntervalSince(started),
                                           ByteCountFormatter.string(fromByteCount: sentBytes, countStyle: .file)))
        }
    }

    var sentBytes: Int64 { locked { sent } }
    private var isStopped: Bool { locked { stopped } }

    // MARK: Démarrage

    private func run() async {
        do {
            var media = try await playlist(source)
            var mediaURL = source
            if media.isMaster, let best = media.bestVariant {
                mediaURL = best.url
                media = try await playlist(best.url)
                PlaybackLog.shared.note("Relais HLS : variante \(best.bandwidth / 1000) kbit/s")
            }
            guard media.isRelayable, !media.segments.isEmpty else {
                PlaybackLog.shared.note("Relais HLS : flux \(media.isEncrypted ? "chiffré" : "en fragments MP4") — lecture directe, sans pause")
                redirect()
                return
            }
            FileManager.default.createFile(atPath: file.path, contents: nil)
            writer = try FileHandle(forWritingTo: file)
            let head = "HTTP/1.1 200 OK\r\nContent-Type: video/mp2t\r\nCache-Control: no-cache\r\nConnection: close\r\n\r\n"
            guard await send(Data(head.utf8)) else { return stop(reason: "lecteur fermé") }
            PlaybackLog.shared.note("Relais HLS : \(source.host ?? "?") servi en flux continu (pause et différé possibles)")
            let consumer = Task { [weak self] in
                guard let self else { return }
                await self.consume()
            }
            locked { tasks.append(consumer) }
            await produce(first: media, url: mediaURL)
        } catch {
            if isStopped { return }
            PlaybackLog.shared.note("Relais HLS : liste injoignable (\(error.localizedDescription)) — lecture directe")
            redirect()
        }
    }

    private func playlist(_ url: URL) async throws -> HLSPlaylist {
        let (data, response) = try await session.data(from: url)
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw URLError(.badServerResponse)
        }
        return HLSPlaylist.parse(String(decoding: data, as: UTF8.self), base: response.url ?? url)
    }

    /// Renvoie VLC vers l'adresse d'origine (flux non relayable).
    private func redirect() {
        let text = "HTTP/1.1 302 Found\r\nLocation: \(source.absoluteString)\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"
        client.send(content: Data(text.utf8), completion: .contentProcessed { [weak self] _ in self?.stop(reason: nil) })
    }

    // MARK: Téléchargement des segments

    private func produce(first: HLSPlaylist, url: URL) async {
        var current = first
        var last = (first.segments.dropLast(3).last?.sequence) ?? (first.segments.first.map { $0.sequence - 1 } ?? -1)
        var failures = 0
        while !Task.isCancelled && !isStopped {
            for segment in current.segments where segment.sequence > last {
                // Différé maximal atteint : on attend que la lecture avance.
                while backlog() > maxBytes && !Task.isCancelled { try? await Task.sleep(nanoseconds: 500_000_000) }
                if Task.isCancelled || isStopped { return }
                do {
                    let (data, response) = try await session.data(from: segment.url)
                    if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) { throw URLError(.badServerResponse) }
                    append(data)
                    failures = 0
                } catch {
                    if Task.isCancelled { return }
                    failures += 1
                    PlaybackLog.shared.note("Relais HLS : segment \(segment.sequence) manqué (\(error.localizedDescription))")
                }
                last = segment.sequence
            }
            if current.endList { break }
            try? await Task.sleep(nanoseconds: UInt64(max(1, current.targetDuration / 2) * 1_000_000_000))
            do {
                current = try await playlist(url)
            } catch {
                failures += 1
            }
            if failures >= 6 {
                PlaybackLog.shared.note("Relais HLS : le flux ne répond plus")
                break
            }
        }
        locked { finished = true }
    }

    private func append(_ data: Data) {
        guard !data.isEmpty, let writer else { return }
        writer.write(data)
        locked { written += Int64(data.count) }
    }

    private func backlog() -> Int64 { locked { written - sent } }

    /// Accès protégé aux compteurs (fonction synchrone : utilisable depuis les tâches async).
    private func locked<T>(_ body: () -> T) -> T {
        lock.lock()
        defer { lock.unlock() }
        return body()
    }

    // MARK: Envoi à VLC

    private func consume() async {
        guard let reader = try? FileHandle(forReadingFrom: file) else { return stop(reason: "fichier temporaire") }
        defer { try? reader.close() }
        var offset: Int64 = 0
        while !Task.isCancelled && !isStopped {
            let (available, done) = locked { (written, finished) }
            if offset < available {
                try? reader.seek(toOffset: UInt64(offset))
                let chunk = reader.readData(ofLength: Int(min(available - offset, 262_144)))
                if chunk.isEmpty { try? await Task.sleep(nanoseconds: 100_000_000); continue }
                // L'envoi attend que VLC lise : en pause, il reste en attente (c'est le différé).
                guard await send(chunk) else { return stop(reason: "lecteur fermé") }
                offset += Int64(chunk.count)
                locked { sent = offset }
            } else if done {
                client.send(content: nil, isComplete: true, completion: .contentProcessed { [weak self] _ in self?.stop(reason: "fin du flux") })
                return
            } else {
                try? await Task.sleep(nanoseconds: 200_000_000)
            }
        }
    }

    private func send(_ data: Data) async -> Bool {
        await withCheckedContinuation { continuation in
            client.send(content: data, completion: .contentProcessed { error in continuation.resume(returning: error == nil) })
        }
    }

    /// Détecte la fermeture côté VLC (changement de chaîne, arrêt).
    private func watchClient() {
        client.receive(minimumIncompleteLength: 1, maximumLength: 4096) { [weak self] _, _, complete, error in
            guard let self else { return }
            if complete || error != nil {
                self.stop(reason: "lecteur fermé")
            } else if !self.isStopped {
                self.watchClient()
            }
        }
    }
}
