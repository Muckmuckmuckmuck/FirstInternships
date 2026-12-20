import SwiftUI

struct Program: Codable, Identifiable, Hashable {
    let id, company, title: String
    let years: [Int]
    let yearLabel: String?
    let fields: [String]
    let pay, location, mode, summary: String?
    let eligibility: [String]?
    let timing, status, url, verified: String?
}
struct Catalog: Codable { let schemaVersion: Int; let programs: [Program] }

@MainActor final class Directory: ObservableObject {
    @Published var programs: [Program] = []
    @Published var message = ""
    @Published var saved: [String: String] = [:] { didSet { UserDefaults.standard.set(saved, forKey: "fi.local.planner") } }
    private let endpoint = URL(string: "https://firstinternships.com/mobile-catalog.json")!
    private var cache: URL { URL.cachesDirectory.appending(path: "firstinternships-catalog.json") }
    init() {
        saved = UserDefaults.standard.dictionary(forKey: "fi.local.planner") as? [String: String] ?? [:]
        if let data = try? Data(contentsOf: cache), let catalog = decode(data) { programs = catalog.programs }
        else if let url = Bundle.main.url(forResource: "catalog", withExtension: "json"),
                let data = try? Data(contentsOf: url), let catalog = decode(data) { programs = catalog.programs }
    }
    private func decode(_ data: Data) -> Catalog? {
        guard data.count < 8_000_000, let result = try? JSONDecoder().decode(Catalog.self, from: data),
              result.schemaVersion == 1, !result.programs.isEmpty,
              Set(result.programs.map(\.id)).count == result.programs.count else { return nil }
        return result
    }
    func refresh() async {
        do {
            let (data, response) = try await URLSession.shared.data(from: endpoint)
            guard (response as? HTTPURLResponse)?.statusCode == 200, let catalog = decode(data) else { throw URLError(.cannotParseResponse) }
            try? data.write(to: cache, options: .atomic)
            programs = catalog.programs; message = "Catalog refreshed"
        } catch { message = programs.isEmpty ? "Catalog unavailable. Pull down to retry." : "Offline catalog · verify openings with employers" }
    }
    func toggle(_ p: Program) { if saved[p.id] == nil { saved[p.id] = "Saved" } else { saved.removeValue(forKey: p.id) } }
}
@main struct FirstInternshipsApp: App {
    @StateObject private var directory = Directory()
    var body: some Scene { WindowGroup { Root().environmentObject(directory).tint(Color(red: 0.06, green: 0.25, blue: 0.15)) } }
}
struct Root: View {
    @EnvironmentObject var directory: Directory
    var body: some View {
        TabView {
            Browse().tabItem { Label("Explore", systemImage: "magnifyingglass") }
            Saved().tabItem { Label("Tracker", systemImage: "bookmark") }
            More().tabItem { Label("About", systemImage: "info.circle") }
        }.task { await directory.refresh() }
    }
}
final class BrowseFilters: ObservableObject {
    @Published var query = ""
    @Published var year = 0
    @Published var field = ""
}
struct Browse: View {
    @EnvironmentObject var directory: Directory
    @StateObject private var filters = BrowseFilters()
    var filtered: [Program] {
        directory.programs.filter { p in
            (filters.year == 0 || p.years.contains(filters.year)) && (filters.field.isEmpty || p.fields.contains(filters.field)) &&
            (filters.query.isEmpty || [p.company,p.title,p.location ?? "",p.summary ?? ""].joined(separator: " ").localizedCaseInsensitiveContains(filters.query))
        }.sorted { ($0.verified ?? "") > ($1.verified ?? "") }
    }
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("College year", selection: $filters.year) {
                        Text("All (including unconfirmed)").tag(0)
                        ForEach(1...4, id: \.self) { Text("Year \($0)").tag($0) }
                    }
                    Picker("Field", selection: $filters.field) {
                        Text("All fields").tag("")
                        ForEach(Set(directory.programs.flatMap(\.fields)).sorted(), id: \.self) { Text($0.replacingOccurrences(of: "-", with: " ").capitalized).tag($0) }
                    }
                    Text("\(filtered.count) program guides").font(.caption).foregroundStyle(.secondary)
                    if !directory.message.isEmpty { Text(directory.message).font(.caption) }
                }
                if filtered.isEmpty { ContentUnavailableView("No matching programs", systemImage: "magnifyingglass", description: Text("Try another search or remove a filter.")) }
                ForEach(filtered) { p in NavigationLink { Detail(program: p) } label: { Row(program: p) } }
            }.navigationTitle("FirstInternships").searchable(text: $filters.query, prompt: "Company, role or location").refreshable { await directory.refresh() }
        }
    }
}
struct Row: View {
    let program: Program
    @EnvironmentObject var directory: Directory
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack { Text(program.company).font(.caption.weight(.semibold)).foregroundStyle(.secondary); Spacer(); if directory.saved[program.id] != nil { Image(systemName: "bookmark.fill").accessibilityLabel("Saved") } }
            Text(program.title).font(.headline)
            Text([program.location, program.pay].compactMap{$0}.joined(separator: " · ")).font(.subheadline).foregroundStyle(.secondary)
            Text(program.yearLabel ?? "Check eligibility").font(.caption).foregroundStyle(.secondary)
        }.padding(.vertical, 5)
    }
}
struct Detail: View {
    let program: Program
    @EnvironmentObject var directory: Directory
    var body: some View {
        List {
            Section { Text(program.company).font(.headline); Text(program.summary ?? ""); Text(program.status ?? "Check current availability").font(.caption); Text("Source reviewed: " + (program.verified ?? "Unknown")).font(.caption).foregroundStyle(.secondary) }
            Section("Eligibility and timing") {
                Text(program.yearLabel ?? "Check employer requirements")
                ForEach(Array((program.eligibility ?? []).enumerated()), id: \.offset) { _, line in Text(line) }
                Text(program.timing ?? "Confirm on employer site.")
            }
            Section("Next steps") {
                Button { directory.toggle(program) } label: { Label(directory.saved[program.id] == nil ? "Save to tracker" : "Remove from tracker", systemImage: directory.saved[program.id] == nil ? "bookmark" : "bookmark.fill") }
                if let url = URL(string: program.url ?? ""), url.scheme == "https" { Link(destination: url) { Label("Official employer application", systemImage: "arrow.up.right") } }
                if let guide = URL(string: "https://firstinternships.com/programs/" + program.id) { Link("Full preparation guide", destination: guide) }
                Text("Independent guide, not a live vacancy guarantee. Apply on the employer's site.").font(.caption).foregroundStyle(.secondary)
            }
        }.navigationTitle(program.title).navigationBarTitleDisplayMode(.inline)
    }
}
struct Saved: View {
    @EnvironmentObject var directory: Directory
    let statuses = ["Saved", "Applied", "Interview", "Offer", "Closed"]
    var body: some View {
        NavigationStack { List {
            if directory.saved.isEmpty { ContentUnavailableView("Build your shortlist", systemImage: "bookmark", description: Text("Save programs from Explore. Your tracker stays on this device.")) }
            ForEach(directory.saved.keys.sorted(), id: \.self) { id in
                Section {
                    if let p = directory.programs.first(where: { $0.id == id }) { NavigationLink { Detail(program: p) } label: { Row(program: p) } } else { Text(id).font(.headline) }
                    Picker("Status", selection: Binding(get: { directory.saved[id] ?? "Saved" }, set: {directory.saved[id] = $0})) { ForEach(statuses, id: \.self) { Text($0) } }
                    Button("Remove", role: .destructive) { directory.saved.removeValue(forKey: id) }
                }
            }
        }.navigationTitle("Application tracker") }
    }
}
struct More: View {
    @EnvironmentObject var directory: Directory
    var body: some View {
        NavigationStack { List {
            Section("FirstInternships") { Text("Free, independently sourced guides for undergraduate internships. The employer determines eligibility and availability."); Link("Preparation guides", destination: URL(string:"https://firstinternships.com/guides")!) }
            Section("Privacy") { Text("No account is required for the iOS catalog. Saved programs and tracker statuses remain on this device."); Link("Privacy policy", destination: URL(string:"https://firstinternships.com/privacy")!); Link("Terms", destination: URL(string:"https://firstinternships.com/terms")!); Link("Support", destination: URL(string:"https://firstinternships.com/contact")!) }
        }.navigationTitle("About") }
    }
}
