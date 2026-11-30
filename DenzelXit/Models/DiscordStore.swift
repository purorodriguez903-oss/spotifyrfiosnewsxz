import Foundation
import SwiftUI

@MainActor
final class DenzelStore: ObservableObject {
    static let validUsername = "denzel negro"
    static let validPassword = "anal"

    @AppStorage("denzel_saved_auth") private var savedAuth: Bool = false
    @AppStorage("denzel_saved_user") var loggedUsername: String = "denzel negro"
    @AppStorage("denzel_dark_theme") var darkNeonTheme: Bool = true
    @AppStorage("denzel_bot_url") var botBaseUrl: String = "https://denzeracitvarbotsnewxd33-production.up.railway.app"
    @AppStorage("denzel_bot_secret") var botSecret: String = "denzel_panel_v7_key"

    @Published var isAuthenticated: Bool = false
    @Published var selectedTab: Int = 0
    @Published var showSettingsSheet: Bool = false
    @Published var bannerToast: String = ""

    // Live Discord State
    @Published var isConnected: Bool = false
    @Published var isBusy: Bool = false
    @Published var connectionError: String = ""
    @Published var botName: String = "DenzerBot"
    @Published var botUptime: String = "--"
    @Published var botLatencyMs: Int = 0
    @Published var lockdownActive: Bool = false
    @Published var guild: DiscordGuildInfo?
    @Published var roles: [DiscordRoleItem] = []
    @Published var channels: [DiscordChannelItem] = []
    @Published var members: [DiscordMemberItem] = []

    init() {
        self.isAuthenticated = savedAuth
    }

    func attemptLogin(username: String, password: String, remember: Bool) -> Bool {
        let u = username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let p = password.trimmingCharacters(in: .whitespacesAndNewlines)
        if u == Self.validUsername && p == Self.validPassword {
            loggedUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)
            savedAuth = remember
            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                isAuthenticated = true
            }
            Task { await refreshOverview() }
            return true
        }
        return false
    }

    func logout() {
        savedAuth = false
        withAnimation(.easeInOut(duration: 0.25)) {
            isAuthenticated = false
        }
    }

    func showBanner(_ message: String) {
        bannerToast = message
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak self] in
            if self?.bannerToast == message {
                self?.bannerToast = ""
            }
        }
    }

    private func endpoint(_ path: String) -> URL? {
        var base = botBaseUrl.trimmingCharacters(in: .whitespacesAndNewlines)
        if base.hasSuffix("/") { base.removeLast() }
        if !base.lowercased().hasPrefix("http://") && !base.lowercased().hasPrefix("https://") {
            base = "https://" + base
        }
        return URL(string: base + path)
    }

    func refreshOverview() async {
        guard let url = endpoint("/api/mobile/overview") else {
            connectionError = "URL del bot inválida"
            isConnected = false
            return
        }
        isBusy = true
        connectionError = ""
        defer { isBusy = false }

        var req = URLRequest(url: url, timeoutInterval: 10)
        req.httpMethod = "GET"
        req.setValue(botSecret.trimmingCharacters(in: .whitespacesAndNewlines), forHTTPHeaderField: "X-Panel-Secret")

        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
            let decoded = try JSONDecoder().decode(DiscordOverviewResponse.self, from: data)
            if code == 200 && decoded.ok {
                isConnected = true
                botName = decoded.bot_name ?? "DenzerBot"
                botUptime = decoded.uptime ?? "--"
                botLatencyMs = decoded.latency_ms ?? 0
                guild = decoded.guild
                roles = decoded.roles ?? []
                channels = decoded.channels ?? []
                members = decoded.members ?? []
                showBanner("Conectado a \(guild?.name ?? "Discord")")
            } else {
                isConnected = false
                connectionError = decoded.error ?? "HTTP \(code)"
            }
        } catch {
            isConnected = false
            connectionError = error.localizedDescription
        }
    }

    func postAction(_ path: String, payload: [String: Any], successMsg: String) async {
        guard let url = endpoint(path) else {
            showBanner("URL inválida")
            return
        }
        isBusy = true
        defer { isBusy = false }

        var req = URLRequest(url: url, timeoutInterval: 12)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue(botSecret.trimmingCharacters(in: .whitespacesAndNewlines), forHTTPHeaderField: "X-Panel-Secret")
        req.httpBody = try? JSONSerialization.data(withJSONObject: payload)

        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
            let decoded = try JSONDecoder().decode(ApiActionResponse.self, from: data)
            if code == 200 && decoded.ok {
                showBanner(successMsg)
                await refreshOverview()
            } else {
                showBanner("Error: \(decoded.error ?? "HTTP \(code)")")
            }
        } catch {
            showBanner("Error red: \(error.localizedDescription)")
        }
    }
}
