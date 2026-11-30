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

    // Live 100% Real Discord State
    @Published var isConnected: Bool = false
    @Published var isBusy: Bool = false
    @Published var connectionError: String = ""
    @Published var botName: String = "DenzerBot"
    @Published var botUptime: String = "--"
    @Published var botLatencyMs: Int = 0
    @Published var lastSyncText: String = "Sin sincronizar"
    @Published var lockdownActive: Bool = false

    @Published var livesChannelId: String = "1552827664136540211"
    @Published var livesChannelName: String = "lives"
    @Published var linkChannelId: String = "1521338694441631855"
    @Published var linkChannelName: String = "link-servidor"
    @Published var permanentInviteUrl: String = "https://discord.gg/2NTFjRqemq"

    @Published var guild: DiscordGuildInfo?
    @Published var categories: [DiscordCategoryItem] = []
    @Published var roles: [DiscordRoleItem] = []
    @Published var channels: [DiscordChannelItem] = []
    @Published var members: [DiscordMemberItem] = []
    @Published var liveStreamers: [LiveStreamerItem] = []
    @Published var bans: [DiscordBanItem] = []
    @Published var channelMessages: [DiscordMessageItem] = []
    @Published var loadingMessages: Bool = false

    private var syncTimer: Timer?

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
            startAutoSync()
            Task { await refreshOverview() }
            return true
        }
        return false
    }

    func logout() {
        stopAutoSync()
        savedAuth = false
        withAnimation(.easeInOut(duration: 0.25)) {
            isAuthenticated = false
        }
    }

    func startAutoSync() {
        syncTimer?.invalidate()
        syncTimer = Timer.scheduledTimer(withTimeInterval: 12.0, repeats: true) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                if self.isAuthenticated && !self.isBusy && self.isConnected {
                    await self.refreshOverview(silent: true)
                }
            }
        }
    }

    func stopAutoSync() {
        syncTimer?.invalidate()
        syncTimer = nil
    }

    func showBanner(_ message: String) {
        bannerToast = message
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) { [weak self] in
            if self?.bannerToast == message {
                self?.bannerToast = ""
            }
        }
    }

    func endpoint(_ path: String) -> URL? {
        var base = botBaseUrl.trimmingCharacters(in: .whitespacesAndNewlines)
        if base.hasSuffix("/") { base.removeLast() }
        if !base.lowercased().hasPrefix("http://") && !base.lowercased().hasPrefix("https://") {
            base = "https://" + base
        }
        return URL(string: base + path)
    }

    private func makeRequest(_ path: String, method: String = "GET", body: [String: Any]? = nil, timeout: TimeInterval = 12) -> URLRequest? {
        guard let url = endpoint(path) else { return nil }
        var req = URLRequest(url: url, timeoutInterval: timeout)
        req.httpMethod = method
        req.setValue(botSecret.trimmingCharacters(in: .whitespacesAndNewlines), forHTTPHeaderField: "X-Panel-Secret")
        if let body {
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.httpBody = try? JSONSerialization.data(withJSONObject: body)
        }
        return req
    }

    func refreshOverview(silent: Bool = false) async {
        guard let req = makeRequest("/api/mobile/overview", timeout: 10) else {
            connectionError = "URL del bot inválida"
            isConnected = false
            return
        }
        if !silent { isBusy = true }
        connectionError = ""
        defer { if !silent { isBusy = false } }

        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
            let decoded = try JSONDecoder().decode(DiscordOverviewResponse.self, from: data)
            if code == 200 && decoded.ok {
                let wasConnected = isConnected
                isConnected = true
                botName = decoded.bot_name ?? "DenzerBot"
                botUptime = decoded.uptime ?? "--"
                botLatencyMs = decoded.latency_ms ?? 0
                if let pUrl = decoded.public_url, !pUrl.isEmpty {
                    botBaseUrl = pUrl
                }
                livesChannelId = decoded.lives_channel_id ?? livesChannelId
                livesChannelName = decoded.lives_channel_name ?? livesChannelName
                linkChannelId = decoded.link_channel_id ?? linkChannelId
                linkChannelName = decoded.link_channel_name ?? linkChannelName
                if let inv = decoded.permanent_invite_url, !inv.isEmpty {
                    permanentInviteUrl = inv
                }
                guild = decoded.guild
                categories = decoded.categories ?? []
                roles = decoded.roles ?? []
                channels = decoded.channels ?? []
                members = decoded.members ?? []
                liveStreamers = decoded.live_streamers ?? []

                let fmt = DateFormatter()
                fmt.dateFormat = "HH:mm:ss"
                lastSyncText = "En vivo \(fmt.string(from: Date()))"

                if !silent || !wasConnected {
                    showBanner("Conectado 100% real a \(guild?.name ?? "Discord")")
                }
            } else {
                isConnected = false
                connectionError = decoded.error ?? "HTTP \(code)"
            }
        } catch {
            isConnected = false
            connectionError = error.localizedDescription
        }
    }

    @discardableResult
    func postAction(_ path: String, payload: [String: Any], successMsg: String, reload: Bool = true) async -> Bool {
        guard let req = makeRequest(path, method: "POST", body: payload, timeout: 15) else {
            showBanner("URL inválida")
            return false
        }
        isBusy = true
        defer { isBusy = false }

        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
            let decoded = try JSONDecoder().decode(ApiActionResponse.self, from: data)
            if code == 200 && decoded.ok {
                showBanner(successMsg)
                if reload {
                    await refreshOverview(silent: true)
                }
                return true
            } else {
                showBanner("Error: \(decoded.error ?? "HTTP \(code)")")
                return false
            }
        } catch {
            showBanner("Error red: \(error.localizedDescription)")
            return false
        }
    }

    func fetchMessages(channelId: String) async {
        guard let req = makeRequest("/api/mobile/messages/history?channel_id=\(channelId)&limit=35") else { return }
        loadingMessages = true
        defer { loadingMessages = false }
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
            let decoded = try JSONDecoder().decode(DiscordMessagesResponse.self, from: data)
            if code == 200 && decoded.ok {
                channelMessages = decoded.messages ?? []
            } else {
                showBanner(decoded.error ?? "No se pudieron leer mensajes")
            }
        } catch {
            showBanner("Error leyendo chat: \(error.localizedDescription)")
        }
    }

    func fetchBans() async {
        guard let req = makeRequest("/api/mobile/bans") else { return }
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
            let decoded = try JSONDecoder().decode(DiscordBansResponse.self, from: data)
            if code == 200 && decoded.ok {
                bans = decoded.bans ?? []
            }
        } catch {
            showBanner("Error cargando bans")
        }
    }

    func publishPermanentInvite(note: String, mentionEveryone: Bool, customUrl: String, regenerate: Bool, sendToChannel: Bool = true) async {
        guard let req = makeRequest("/api/mobile/invite/publish", method: "POST", body: [
            "channel_id": linkChannelId,
            "note": note,
            "mention_everyone": mentionEveryone,
            "custom_url": customUrl,
            "regenerate": regenerate,
            "send_to_channel": sendToChannel
        ], timeout: 15) else {
            showBanner("URL inválida")
            return
        }
        isBusy = true
        defer { isBusy = false }
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
            let decoded = try JSONDecoder().decode(InvitePublishResponse.self, from: data)
            if code == 200 && decoded.ok {
                if let url = decoded.invite_url, !url.isEmpty {
                    permanentInviteUrl = url
                    UIPasteboard.general.string = url
                }
                showBanner(sendToChannel ? "Link enviado a #\(decoded.channel_name ?? "link") y copiado" : "Link permanente actualizado")
            } else {
                showBanner("Error: \(decoded.error ?? "HTTP \(code)")")
            }
        } catch {
            showBanner("Error red: \(error.localizedDescription)")
        }
    }
}
