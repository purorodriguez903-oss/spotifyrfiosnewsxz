import SwiftUI

struct MembersView: View {
    @EnvironmentObject private var store: DenzelStore
    @State private var searchText: String = ""
    @State private var filterMode: Int = 0 // 0=Todos, 1=Online, 2=Bots
    @State private var selectedMember: DiscordMemberItem?
    @State private var customNick: String = ""
    @State private var customReason: String = "Moderación DENZEL XIT iOS"

    private var isDark: Bool { store.darkNeonTheme }
    private var bgCol: Color { isDark ? Color(red: 0.035, green: 0.039, blue: 0.055) : Color(red: 0.955, green: 0.957, blue: 0.969) }
    private var cardCol: Color { isDark ? Color(red: 0.075, green: 0.082, blue: 0.114) : Color.white }
    private var subBgCol: Color { isDark ? Color(red: 0.12, green: 0.13, blue: 0.18) : Color(red: 0.94, green: 0.95, blue: 0.97) }
    private var strokeCol: Color { isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.05) }
    private var textCol: Color { isDark ? .white : Color(red: 0.08, green: 0.08, blue: 0.10) }

    private var filteredMembers: [DiscordMemberItem] {
        store.members.filter { m in
            let matchesSearch = searchText.isEmpty ||
                m.display_name.localizedCaseInsensitiveContains(searchText) ||
                m.name.localizedCaseInsensitiveContains(searchText)
            if !matchesSearch { return false }
            if filterMode == 1 { return m.status != "offline" && !m.bot }
            if filterMode == 2 { return m.bot }
            return true
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("MIEMBROS & ROLES")
                        .font(.system(size: 16.5, weight: .heavy, design: .rounded))
                        .foregroundColor(textCol)
                    Spacer()
                    Button("Actualizar") { Task { await store.refreshOverview() } }
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(Color(red: 0.35, green: 0.65, blue: 1.0))
                }
                .padding(.top, 6)

                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                    TextField("Buscar usuario...", text: $searchText)
                        .textInputAutocapitalization(.never)
                        .font(.system(size: 14))
                }
                .padding(11)
                .background(cardCol)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(strokeCol, lineWidth: 1))

                HStack(spacing: 8) {
                    filterChip("Todos (\(store.members.count))", idx: 0)
                    filterChip("Online", idx: 1)
                    filterChip("Bots", idx: 2)
                }

                VStack(spacing: 0) {
                    if filteredMembers.isEmpty {
                        Text(store.isConnected ? "Sin resultados" : "Conecta el bot en Inicio para gestionar miembros y roles.")
                            .font(.system(size: 13.5))
                            .foregroundColor(.secondary)
                            .padding(20)
                    } else {
                        ForEach(Array(filteredMembers.enumerated()), id: \.element.id) { idx, member in
                            Button(action: {
                                customNick = member.display_name
                                selectedMember = member
                            }) {
                                HStack(spacing: 12) {
                                    Circle()
                                        .fill(statusColor(member.status))
                                        .frame(width: 10, height: 10)

                                    VStack(alignment: .leading, spacing: 2) {
                                        HStack(spacing: 6) {
                                            Text(member.display_name)
                                                .font(.system(size: 14.5, weight: .bold))
                                                .foregroundColor(textCol)
                                            if member.bot {
                                                Text("BOT")
                                                    .font(.system(size: 9, weight: .heavy))
                                                    .padding(.horizontal, 5)
                                                    .padding(.vertical, 2)
                                                    .background(Color.blue.opacity(0.22))
                                                    .foregroundColor(.blue)
                                                    .clipShape(Capsule())
                                            }
                                            if member.timed_out {
                                                Text("MUTE")
                                                    .font(.system(size: 9, weight: .heavy))
                                                    .padding(.horizontal, 5)
                                                    .padding(.vertical, 2)
                                                    .background(Color.red.opacity(0.22))
                                                    .foregroundColor(.red)
                                                    .clipShape(Capsule())
                                            }
                                        }
                                        Text("@\(member.name) • \(member.top_role)")
                                            .font(.system(size: 11.5))
                                            .foregroundColor(.secondary)
                                    }

                                    Spacer()
                                    Image(systemName: "slider.horizontal.3")
                                        .font(.system(size: 13))
                                        .foregroundColor(.secondary)
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                            }
                            .buttonStyle(.plain)

                            if idx < filteredMembers.count - 1 {
                                Divider().background(strokeCol).padding(.leading, 36)
                            }
                        }
                    }
                }
                .background(cardCol)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(strokeCol, lineWidth: 1))

                Spacer(minLength: 96)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .background(bgCol.ignoresSafeArea())
        .sheet(item: $selectedMember) { member in
            NavigationView {
                Form {
                    Section(header: Text("Asignar / Quitar Roles")) {
                        ForEach(store.roles) { role in
                            let hasRole = member.role_ids.contains(role.id)
                            Button(action: {
                                Task {
                                    await store.postAction("/api/mobile/members/role", payload: [
                                        "member_id": member.id,
                                        "role_id": role.id,
                                        "action": hasRole ? "remove" : "add"
                                    ], successMsg: hasRole ? "Rol quitado: \(role.name)" : "Rol asignado: \(role.name)")
                                    selectedMember = nil
                                }
                            }) {
                                HStack {
                                    Circle().fill(Color(hex: role.color)).frame(width: 12, height: 12)
                                    Text(role.name).foregroundColor(.primary)
                                    Spacer()
                                    Image(systemName: hasRole ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(hasRole ? .green : .secondary)
                                }
                            }
                        }
                    }

                    Section(header: Text("Apodo (Nickname)")) {
                        TextField("Nuevo apodo", text: $customNick)
                        Button("Cambiar Apodo") {
                            Task {
                                await store.postAction("/api/mobile/members/action", payload: [
                                    "member_id": member.id,
                                    "action": "nick",
                                    "nick": customNick
                                ], successMsg: "Apodo actualizado")
                                selectedMember = nil
                            }
                        }
                    }

                    Section(header: Text("Moderación")) {
                        TextField("Razón", text: $customReason)
                        Button("Timeout 10 min") {
                            Task {
                                await store.postAction("/api/mobile/members/action", payload: [
                                    "member_id": member.id, "action": "timeout", "minutes": 10, "reason": customReason
                                ], successMsg: "Timeout 10m aplicado")
                                selectedMember = nil
                            }
                        }
                        Button("Quitar Timeout") {
                            Task {
                                await store.postAction("/api/mobile/members/action", payload: [
                                    "member_id": member.id, "action": "timeout", "minutes": 0, "reason": customReason
                                ], successMsg: "Timeout removido")
                                selectedMember = nil
                            }
                        }
                        Button("Desconectar de Voz") {
                            Task {
                                await store.postAction("/api/mobile/members/action", payload: [
                                    "member_id": member.id, "action": "voice_disconnect", "reason": customReason
                                ], successMsg: "Desconectado de voz")
                                selectedMember = nil
                            }
                        }
                        Button("Expulsar (Kick)", role: .destructive) {
                            Task {
                                await store.postAction("/api/mobile/members/action", payload: [
                                    "member_id": member.id, "action": "kick", "reason": customReason
                                ], successMsg: "Miembro expulsado")
                                selectedMember = nil
                            }
                        }
                        Button("Banear Permanente (Ban)", role: .destructive) {
                            Task {
                                await store.postAction("/api/mobile/members/action", payload: [
                                    "member_id": member.id, "action": "ban", "reason": customReason
                                ], successMsg: "Miembro baneado")
                                selectedMember = nil
                            }
                        }
                    }
                }
                .navigationTitle(member.display_name)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Cerrar") { selectedMember = nil }
                    }
                }
            }
        }
    }

    private func filterChip(_ title: String, idx: Int) -> some View {
        Button(action: { filterMode = idx }) {
            Text(title)
                .font(.system(size: 12, weight: .bold))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(filterMode == idx ? Color(red: 0.92, green: 0.16, blue: 0.24) : cardCol)
                .foregroundColor(filterMode == idx ? .white : textCol)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(strokeCol, lineWidth: 1))
        }
    }

    private func statusColor(_ status: String) -> Color {
        switch status {
        case "online": return Color(red: 0.16, green: 0.82, blue: 0.45)
        case "idle": return Color.orange
        case "dnd": return Color(red: 0.92, green: 0.16, blue: 0.24)
        default: return Color.gray
        }
    }
}
