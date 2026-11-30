import Foundation
import SwiftUI

struct DiscordGuildInfo: Codable {
    let id: String
    let name: String
    let icon: String
    let banner: String?
    let description: String?
    let verification_level: String?
    let member_count: Int
    let online_count: Int
    let boosts: Int
    let boost_tier: Int
    let role_count: Int
    let channel_count: Int
    let category_count: Int?
    let voice_connected: Bool?
    let voice_channel_name: String?
}

struct DiscordCategoryItem: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let position: Int
}

struct DiscordRolePerms: Codable, Hashable {
    var administrator: Bool
    var manage_guild: Bool
    var manage_roles: Bool
    var manage_channels: Bool
    var kick_members: Bool
    var ban_members: Bool
    var moderate_members: Bool
    var manage_messages: Bool
    var mention_everyone: Bool
    var mute_members: Bool
    var deafen_members: Bool
    var move_members: Bool
    var send_messages: Bool
    var view_channel: Bool

    static let empty = DiscordRolePerms(
        administrator: false, manage_guild: false, manage_roles: false, manage_channels: false,
        kick_members: false, ban_members: false, moderate_members: false, manage_messages: false,
        mention_everyone: false, mute_members: false, deafen_members: false, move_members: false,
        send_messages: true, view_channel: true
    )

    func toDict() -> [String: Bool] {
        [
            "administrator": administrator,
            "manage_guild": manage_guild,
            "manage_roles": manage_roles,
            "manage_channels": manage_channels,
            "kick_members": kick_members,
            "ban_members": ban_members,
            "moderate_members": moderate_members,
            "manage_messages": manage_messages,
            "mention_everyone": mention_everyone,
            "mute_members": mute_members,
            "deafen_members": deafen_members,
            "move_members": move_members,
            "send_messages": send_messages,
            "view_channel": view_channel
        ]
    }
}

struct DiscordRoleItem: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let color: String
    let position: Int
    let hoist: Bool
    let mentionable: Bool
    let managed: Bool
    let is_admin: Bool
    let member_count: Int
    let permissions: DiscordRolePerms?
}

struct DiscordVoiceMember: Identifiable, Codable, Hashable {
    let id: String
    let display_name: String
    let avatar: String
    let muted: Bool
    let deaf: Bool
}

struct DiscordChannelItem: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let type: String
    let category_id: String?
    let category: String
    let position: Int?
    let slowmode: Int
    let topic: String
    let nsfw: Bool?
    let locked: Bool
    let hidden: Bool?
    let bitrate: Int?
    let user_limit: Int?
    let voice_members: [DiscordVoiceMember]?
}

struct DiscordMemberItem: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let nick: String?
    let display_name: String
    let avatar: String
    let bot: Bool
    let status: String
    let role_ids: [String]
    let top_role: String
    let top_role_color: String?
    let timed_out: Bool
    let voice_channel_id: String?
    let voice_channel_name: String?
    let voice_mute: Bool?
    let voice_deaf: Bool?
}

struct DiscordMessageItem: Identifiable, Codable, Hashable {
    let id: String
    let author: String
    let author_id: String
    let avatar: String
    let bot: Bool
    let content: String
    let attachments: [String]
    let pinned: Bool
    let timestamp: String
}

struct DiscordMessagesResponse: Codable {
    let ok: Bool
    let channel_id: String?
    let channel_name: String?
    let messages: [DiscordMessageItem]?
    let error: String?
}

struct DiscordBanItem: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let avatar: String
    let reason: String
}

struct DiscordBansResponse: Codable {
    let ok: Bool
    let bans: [DiscordBanItem]?
    let error: String?
}

struct LiveStreamerItem: Identifiable, Codable, Hashable {
    let id: String
    let platform: String
    let username: String
    let display_name: String
    let url: String
    let mention: String
    let custom_message: String?
    let channel_id: String?
    let enabled: Bool
    let is_live: Bool
    let viewer_count: Int?
    let title: String?
    let avatar: String?
    let last_error: String?
}

struct InvitePublishResponse: Codable {
    let ok: Bool
    let invite_url: String?
    let channel_id: String?
    let channel_name: String?
    let error: String?
}

struct DiscordOverviewResponse: Codable {
    let ok: Bool
    let bot_name: String?
    let bot_id: String?
    let uptime: String?
    let latency_ms: Int?
    let public_url: String?
    let lives_channel_id: String?
    let lives_channel_name: String?
    let link_channel_id: String?
    let link_channel_name: String?
    let permanent_invite_url: String?
    let guild: DiscordGuildInfo?
    let categories: [DiscordCategoryItem]?
    let roles: [DiscordRoleItem]?
    let channels: [DiscordChannelItem]?
    let members: [DiscordMemberItem]?
    let live_streamers: [LiveStreamerItem]?
    let error: String?
}

struct ApiActionResponse: Codable {
    let ok: Bool
    let error: String?
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r, g, b: UInt64
        if cleaned.count == 6 {
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        } else {
            (r, g, b) = (235, 41, 61)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255.0,
            green: Double(g) / 255.0,
            blue: Double(b) / 255.0,
            opacity: 1.0
        )
    }

    func toHexString() -> String {
        let ui = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        let ri = Int(max(0, min(255, round(r * 255))))
        let gi = Int(max(0, min(255, round(g * 255))))
        let bi = Int(max(0, min(255, round(b * 255))))
        return String(format: "#%02X%02X%02X", ri, gi, bi)
    }
}
