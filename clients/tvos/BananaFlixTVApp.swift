import SwiftUI
import AVKit

@main
struct BananaFlixTVApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct MediaItem: Identifiable, Hashable {
    let id: String
    let title: String
    let poster: String?
    let stream: String?
    let path: String?
}

@MainActor
final class API: ObservableObject {
    @Published var items: [MediaItem] = []
    @Published var status: String = ""
    @Published var connected = false
    var host: String = ""
    var token: String = ""

    private func request(_ path: String) async throws -> Any {
        guard let url = URL(string: host + path) else { throw URLError(.badURL) }
        var req = URLRequest(url: url)
        req.timeoutInterval = 10
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        if !token.isEmpty { req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        let (data, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        return try JSONSerialization.jsonObject(with: data)
    }

    func connect(host raw: String, token: String) async {
        var h = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if !h.lowercased().hasPrefix("http://") && !h.lowercased().hasPrefix("https://") { h = "http://" + h }
        while h.hasSuffix("/") { h.removeLast() }
        self.host = h
        self.token = token.trimmingCharacters(in: .whitespacesAndNewlines)
        status = "Connecting…"
        do {
            let meta = try await request("/api/v1/meta") as? [String: Any]
            guard meta?["name"] as? String == "BananaFlix" else { throw URLError(.cannotParseResponse) }
            connected = true
            status = ""
            await loadHome()
        } catch {
            connected = false
            status = "Could not connect: \(error.localizedDescription)"
        }
    }

    func loadHome() async {
        var found: [MediaItem] = []
        for path in ["/api/v1/library", "/api/v1/catalog/home"] {
            if let obj = try? await request(path) {
                found.append(contentsOf: Self.collect(obj))
            }
        }
        items = Self.dedupe(found)
    }

    func search(_ query: String) async {
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        status = "Searching…"
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        if let obj = try? await request("/api/v1/catalog/search?q=\(encoded)") {
            items = Self.dedupe(Self.collect(obj))
            status = items.isEmpty ? "No results" : ""
        } else {
            status = "Search failed"
        }
    }

    func playbackURL(_ item: MediaItem) -> URL? {
        if let s = item.stream, let u = URL(string: s) { return u }
        if let p = item.path {
            let enc = p.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? p
            return URL(string: host + "/api/stream?path=" + enc)
        }
        return nil
    }

    static func collect(_ value: Any) -> [MediaItem] {
        var out: [MediaItem] = []
        if let dict = value as? [String: Any] {
            if let items = dict["items"] as? [Any] { out += collect(items) }
            if let results = dict["results"] as? [Any] { out += collect(results) }
            if dict["title"] != nil || dict["name"] != nil {
                let title = (dict["title"] as? String) ?? (dict["name"] as? String) ?? "Untitled"
                let id = (dict["id"] as? String) ?? (dict["url"] as? String) ?? title
                let poster = (dict["poster_url"] as? String) ?? (dict["poster"] as? String) ?? (dict["art"] as? String)
                let stream = (dict["stream_url"] as? String) ?? (dict["url"] as? String)
                let path = dict["path"] as? String
                out.append(MediaItem(id: id, title: title, poster: poster, stream: stream, path: path))
            }
            for (_, v) in dict where v is [Any] || v is [String: Any] { out += collect(v) }
        } else if let arr = value as? [Any] {
            for v in arr { out += collect(v) }
        }
        return out
    }

    static func dedupe(_ items: [MediaItem]) -> [MediaItem] {
        var seen = Set<String>()
        return items.filter { seen.insert($0.id).inserted }
    }
}

struct ContentView: View {
    @StateObject private var api = API()
    @AppStorage("bananaflix_tv_host") private var savedHost = ""
    @AppStorage("bananaflix_tv_token") private var savedToken = ""
    @State private var showSetup = false

    var body: some View {
        ZStack {
            Color(red: 0.03, green: 0.02, blue: 0.06).ignoresSafeArea()
            if api.connected {
                LibraryView(api: api, showSetup: $showSetup)
            } else {
                SetupView(api: api, savedHost: $savedHost, savedToken: $savedToken, showSetup: $showSetup)
            }
        }
        .onAppear {
            if !savedHost.isEmpty {
                Task { await api.connect(host: savedHost, token: savedToken) }
            }
        }
    }
}

struct SetupView: View {
    @ObservedObject var api: API
    @Binding var savedHost: String
    @Binding var savedToken: String
    @Binding var showSetup: Bool
    @State private var host = ""
    @State private var token = ""
    @FocusState private var focus: Int?

    var body: some View {
        VStack(spacing: 28) {
            Image("Brand").resizable().frame(width: 160, height: 160).cornerRadius(36)
            Text("BananaFlix").font(.system(size: 64, weight: .bold)).foregroundColor(Color(red: 1, green: 0.84, blue: 0.04))
            Text("Watch. Listen. Read.").font(.title2).foregroundColor(.secondary)
            VStack(alignment: .leading, spacing: 14) {
                Text("Host address").foregroundColor(.secondary)
                TextField("http://192.168.1.10:41595", text: $host)
                    .textFieldStyle(.plain).padding().background(Color.white.opacity(0.08)).cornerRadius(12)
                    .focused($focus, equals: 0)
                Text("API token").foregroundColor(.secondary)
                SecureField("Token from Settings → Web UI", text: $token)
                    .textFieldStyle(.plain).padding().background(Color.white.opacity(0.08)).cornerRadius(12)
                    .focused($focus, equals: 1)
            }.frame(maxWidth: 900)
            HStack(spacing: 24) {
                Button("Connect") {
                    savedHost = host; savedToken = token
                    Task { await api.connect(host: host, token: token) }
                }.buttonStyle(.borderedProminent).tint(Color(red: 1, green: 0.84, blue: 0.04))
                Button("Change host") { showSetup = false; api.connected = false }
                    .buttonStyle(.bordered)
            }
            if !api.status.isEmpty { Text(api.status).foregroundColor(.red) }
        }
        .padding(60)
        .onAppear { host = savedHost; token = savedToken; focus = 0 }
    }
}

struct LibraryView: View {
    @ObservedObject var api: API
    @Binding var showSetup: Bool
    @State private var query = ""
    @State private var playing: MediaItem?

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("BananaFlix").font(.system(size: 42, weight: .bold)).foregroundColor(Color(red: 1, green: 0.84, blue: 0.04))
                Spacer()
                Button("Change host") { showSetup = true; api.connected = false }
                Button("Refresh") { Task { await api.loadHome() } }
            }
            HStack {
                TextField("Search", text: $query).textFieldStyle(.plain)
                    .padding(12).background(Color.white.opacity(0.08)).cornerRadius(10)
                    .onSubmit { Task { await api.search(query) } }
                Button("Search") { Task { await api.search(query) } }
            }
            if !api.status.isEmpty { Text(api.status).foregroundColor(.secondary) }
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 260), spacing: 24)], spacing: 28) {
                    ForEach(api.items) { item in
                        Button { playing = item } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                AsyncImage(url: item.poster.flatMap(URL.init(string:))) { image in
                                    image.resizable().aspectRatio(contentMode: .fill)
                                } placeholder: {
                                    Color.white.opacity(0.06)
                                }
                                .frame(width: 260, height: 360).clipped().cornerRadius(14)
                                Text(item.title).lineLimit(2).font(.headline).foregroundColor(.white)
                            }
                        }.buttonStyle(.plain)
                    }
                }.padding(.vertical)
            }
        }
        .padding(50)
        .fullScreenCover(item: $playing) { item in
            if let url = api.playbackURL(item) {
                PlayerView(url: url, title: item.title)
            } else {
                Text("No direct stream for this item").padding()
            }
        }
    }
}

struct PlayerView: View {
    let url: URL
    let title: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VideoPlayer(player: AVPlayer(url: url)).ignoresSafeArea()
            Button("Close") { dismiss() }.padding(30)
        }
    }
}
