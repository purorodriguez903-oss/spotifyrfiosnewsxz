import Foundation
import SwiftUI

struct DiscordGuildInfo: Codable {
    let id: String
    let name: String
    let icon: String
    let member_count: Int
    let online_count: Int
    let boosts: Int
    let boost_tier: Int
    let role_count: Int
    let channel_count: Int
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
}

struct DiscordChannelItem: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let type: String
    let category: String
    let slowmode: Int
    let topic: String
    let locked: Bool
}

struct DiscordMemberItem: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let display_name: String
    let avatar: String
    let bot: Bool
    let status: String
    let role_ids: [String]
    let top_role: String
    let timed_out: Bool
}

struct DiscordOverviewResponse: Codable {
    let ok: Bool
    let bot_name: String?
    let uptime: String?
    let latency_ms: Int?
    let guild: DiscordGuildInfo?
    let roles: [DiscordRoleItem]?
    let channels: [DiscordChannelItem]?
    let members: [DiscordMemberItem]?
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
}
