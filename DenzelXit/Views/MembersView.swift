import SwiftUI

struct MembersView: View {
    @EnvironmentObject private var store: DenzelStore

    @State private var searchText: String = ""
    @State private var filterMode: String = "all" // all | online | voice | bots | bans
    @State private var selectedMember: DiscordMemberItem?
    @State private var editNick: String = ""
    @State private var modReason: String = "Moderación desde DENZEL XIT iOS"
    @State private var dmText: String = ""
    @State private var moveTargetVcId: String = ""
    @State private var confirmBanMember: DiscordMemberItem?

    private var isDark: Bool { store.darkNeonTheme }
    private var bgCol: Color { isDark ? Color(red: 0.035, green: 0.039, blue: 0.055) : Color(red: 0.955, green: 0.957, blue: 0.969) }
    private var cardCol: Color { isDark ? Color(red: 0.075, green: 0.082, blue: 0.114) : Color.white }
    private var subBgCol: Color { isDark ? Color(red: 0.11, green: 0.12, blue: 0.165) : Color(red: 0.94, green: 0.95, blue: 0.97) }
    private var strokeCol: Color { isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.05) }
    private var textCol: Color { isDark ? .white : Color(red: 0.08, green: 0.08, blue: 0.10) }

    private var filteredMembers: [DiscordMemberItem] {
        store.members.filter { m in
            if filterMode == "online" && m.status == "offline" { return false }
            if filterMode == "voice" && (m.voice_channel_id ?? "").isEmpty { return false }
            if filterMode == "bots" && !m.bot { return false }
            if searchText.isEmpty { return true }
            let q = searchText.lowercased()
            return m.display_name.lowercased().contains(q) || m.name.lowercased().contains(q) || m.top_role.lowercased().contains(q)
        }
    }

    private var voiceChannels: [DiscordChannelItem] {
        store.channels.filter { $0.type == "voice" || $0.type == "stage" }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("MIEMBROS & MODERACIÓN")
                        .font(.system(size: 16.5, weight: .heavy, design: .rounded))
                        .foregroundColor(textCol)
                    Spacer()
                    Button("Actualizar") {
                        Task {
                            await store.refreshOverview()
                            if filterMode == "bans" { await store.fetchBans() }
                        }
                    }
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color(red: 0.35, green: 0.65, blue: 1.0))
                }
                .padding(.top, 4)

                // Search Bar
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                    TextField("Buscar usuario o rol...", text: $searchText)
                        .font(.system(size: 14))
                }
                .padding(11)
                .background(cardCol)
                .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).stroke(strokeCol, lineWidth: 1))

                // Filters
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 7) {
                        filterPill("Todos", mode: "all")
                        filterPill("Online", mode: "online")
                        filterPill("En Voz", mode: "voice")
                        filterPill("Bots", mode: "bots")
                        filterPill("Baneados", mode: "bans")
                    }
                }

                if filterMode == "bans" {
                    bansListCard
                } else {
                    membersListCard
                }

                Spacer(minLength: 96)
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
        }
        .background(bgCol.ignoresSafeArea())
        .sheet(item: $selectedMember) { member in
            memberDetailModal(member)
        }
        .alert("Confirmar Ban Permanente", isPresented: Binding(
            get: { confirmBanMember != nil },
            set: { if !$0 { confirmBanMember = nil } }
        )) {
            Button("Cancelar", role: .cancel) { confirmBanMember = nil }
            Button("Banear Ahora", role: .destructive) {
                if let m = confirmBanMember {
                    confirmBanMember = nil
                    selectedMember = nil
                    Task {
                        await store.postAction("/api/mobile/members/action", payload: [
                            "member_id": m.id, "action": "ban", "reason": modReason, "delete_days": 1
                        ], successMsg: "\(m.display_name) baneado del servidor")
                    }
                }
            }
        } message: {
            Text("¿Seguro que deseas banear a \(confirmBanMember?.display_name ?? "") y borrar sus mensajes del último día?")
        }
    }

    private var membersListCard: some View {
        VStack(spacing: 0) {
            if filteredMembers.isEmpty {
                Text(store.isConnected ? "Sin resultados en este filtro." : "Conecta el bot en Inicio para ver los miembros reales.")
                    .font(.system(size: 13.5))
                    .foregroundColor(.secondary)
                    .padding(20)
            } else {
                ForEach(Array(filteredMembers.enumerated()), id: \.element.id) { idx, m in
                    Button(action: {
                        editNick = m.nick ?? m.display_name
                        dmText = ""
                        moveTargetVcId = voiceChannels.first?.id ?? ""
                        selectedMember = m
                    }) {
                        HStack(spacing: 12) {
                            AsyncImage(url: URL(string: m.avatar)) { img in
                                img.resizable().scaledToFill()
                            } placeholder: {
                                Circle().fill(Color.gray.opacity(0.25))
                            }
                            .frame(width: 40, height: 40)
                            .clipShape(Circle())
                            .overlay(
                                Circle()
                                    .fill(statusColor(m.status))
                                    .frame(width: 11, height: 11)
                                    .overlay(Circle().stroke(cardCol, lineWidth: 2)),
                                alignment: .bottomTrailing
                            )

                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 5) {
                                    Text(m.display_name)
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(textCol)
                                    if m.bot {
                                        Text("BOT")
                                            .font(.system(size: 9, weight: .heavy))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 5)
                                            .padding(.vertical, 1)
                                            .background(Color.blue)
                                            .clipShape(Capsule())
                                    }
                                    if m.timed_out {
                                        Text("AISLADO")
                                            .font(.system(size: 9, weight: .heavy))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 5)
                                            .padding(.vertical, 1)
                                            .background(Color.orange)
                                            .clipShape(Capsule())
                                    }
                                }
                                HStack(spacing: 6) {
                                    Text("@\(m.name) • \(m.top_role)")
                                        .font(.system(size: 11))
                                        .foregroundColor(.secondary)
                                    if let vc = m.voice_channel_name, !vc.isEmpty {
                                        Text("🔊 \(vc)")
                                            .font(.system(size: 10.5, weight: .semibold))
                                            .foregroundColor(Color(red: 0.25, green: 0.85, blue: 0.50))
                                    }
                                }
                            }

                            Spacer()
                            Image(systemName: "slider.horizontal.3")
                                .font(.system(size: 13))
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 11)
                    }
                    .buttonStyle(.plain)

                    if idx < filteredMembers.count - 1 {
                        Divider().background(strokeCol).padding(.leading, 64)
                    }
                }
            }
        }
        .background(cardCol)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(strokeCol, lineWidth: 1))
    }

    private var bansListCard: some View {
        VStack(spacing: 0) {
            if store.bans.isEmpty {
                Text(store.isConnected ? "No hay usuarios baneados." : "Conecta el bot primero.")
                    .font(.system(size: 13.5))
                    .foregroundColor(.secondary)
                    .padding(20)
            } else {
                ForEach(Array(store.bans.enumerated()), id: \.element.id) { idx, b in
                    HStack(spacing: 12) {
                        AsyncImage(url: URL(string: b.avatar)) { img in
                            img.resizable().scaledToFill()
                        } placeholder: {
                            Circle().fill(Color.red.opacity(0.25))
                        }
                        .frame(width: 36, height: 36)
                        .clipShape(Circle())

                        VStack(alignment: .leading, spacing: 2) {
                            Text(b.name)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(textCol)
                            Text("Motivo: \(b.reason)")
                                .font(.system(size: 11))
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }

                        Spacer()
                        Button("Desbanear") {
                            Task {
                                let ok = await store.postAction("/api/mobile/members/action", payload: [
                                    "member_id": b.id, "action": "unban", "reason": "Unban desde DENZEL XIT iOS"
                                ], successMsg: "\(b.name) desbaneado")
                                if ok { await store.fetchBans() }
                            }
                        }
                        .font(.system(size: 12, weight: .bold))
                        .buttonStyle(.bordered)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)

                    if idx < store.bans.count - 1 {
                        Divider().background(strokeCol)
                    }
                }
            }
        }
        .background(cardCol)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(strokeCol, lineWidth: 1))
    }

    private func filterPill(_ label: String, mode: String) -> some View {
        let active = (filterMode == mode)
        return Button(action: {
            filterMode = mode
            if mode == "bans" {
                Task { await store.fetchBans() }
            }
        }) {
            Text(label)
                .font(.system(size: 12.5, weight: .bold))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(active ? Color(red: 0.92, green: 0.16, blue: 0.24) : cardCol)
                .foregroundColor(active ? .white : textCol)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(strokeCol, lineWidth: active ? 0 : 1))
        }
    }

    private func statusColor(_ status: String) -> Color {
        switch status {
        case "online": return Color(red: 0.16, green: 0.85, blue: 0.45)
        case "idle": return Color.orange
        case "dnd": return Color(red: 0.95, green: 0.25, blue: 0.30)
        default: return Color.gray
        }
    }

    private func memberDetailModal(_ m: DiscordMemberItem) -> some View {
        NavigationView {
            Form {
                Section(header: Text("Roles del Usuario")) {
                    ForEach(store.roles) { role in
                        let hasRole = m.role_ids.contains(role.id)
                        Button(action: {
                            Task {
                                await store.postAction("/api/mobile/members/role", payload: [
                                    "member_id": m.id,
                                    "role_id": role.id,
                                    "action": hasRole ? "remove" : "add"
                                ], successMsg: "\(hasRole ? "Quitado" : "Asignado") \(role.name)")
                                selectedMember = store.members.first(where: { $0.id == m.id }) ?? m
                            }
                        }) {
                            HStack {
                                Circle().fill(Color(hex: role.color)).frame(width: 11, height: 11)
                                Text(role.name).foregroundColor(.primary)
                                Spacer()
                                Image(systemName: hasRole ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(hasRole ? .green : .secondary)
                            }
                        }
                    }
                }

                Section(header: Text("Apodo & DM Directo")) {
                    TextField("Apodo (Nick)", text: $editNick)
                    Button("Guardar Apodo") {
                        Task {
                            await store.postAction("/api/mobile/members/action", payload: [
                                "member_id": m.id, "action": "nick", "nick": editNick
                            ], successMsg: "Apodo actualizado")
                        }
                    }
                    TextField("Enviar DM privado como el bot...", text: $dmText)
                    Button("Enviar DM") {
                        let msg = dmText.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !msg.isEmpty else { return }
                        dmText = ""
                        Task {
                            await store.postAction("/api/mobile/members/action", payload: [
                                "member_id": m.id, "action": "dm", "message": msg
                            ], successMsg: "DM enviado a \(m.display_name)", reload: false)
                        }
                    }
                }

                if let vcName = m.voice_channel_name, !vcName.isEmpty {
                    Section(header: Text("Control de Voz (En: \(vcName))")) {
                        HStack(spacing: 10) {
                            Button((m.voice_mute == true) ? "Desmutear Voz" : "Mutear Voz") {
                                Task {
                                    await store.postAction("/api/mobile/members/action", payload: [
                                        "member_id": m.id, "action": "voice_mute", "muted": !(m.voice_mute == true)
                                    ], successMsg: "Mute voz actualizado")
                                }
                            }
                            .buttonStyle(.bordered)

                            Button((m.voice_deaf == true) ? "Quitar Ensordecer" : "Ensordecer") {
                                Task {
                                    await store.postAction("/api/mobile/members/action", payload: [
                                        "member_id": m.id, "action": "voice_deaf", "deafened": !(m.voice_deaf == true)
                                    ], successMsg: "Ensordecer actualizado")
                                }
                            }
                            .buttonStyle(.bordered)
                        }

                        if !voiceChannels.isEmpty {
                            Picker("Mover a canal", selection: $moveTargetVcId) {
                                ForEach(voiceChannels) { vc in
                                    Text(vc.name).tag(vc.id)
                                }
                            }
                            Button("Mover de Canal de Voz") {
                                Task {
                                    await store.postAction("/api/mobile/members/action", payload: [
                                        "member_id": m.id, "action": "voice_move", "target_channel_id": moveTargetVcId
                                    ], successMsg: "\(m.display_name) movido")
                                }
                            }
                        }

                        Button("Desconectar de Llamada", role: .destructive) {
                            Task {
                                await store.postAction("/api/mobile/members/action", payload: [
                                    "member_id": m.id, "action": "voice_disconnect"
                                ], successMsg: "Desconectado de voz")
                            }
                        }
                    }
                }

                Section(header: Text("Moderación Real (Timeout / Kick / Ban)")) {
                    TextField("Motivo", text: $modReason)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            timeoutBtn(m, label: "5m", mins: 5)
                            timeoutBtn(m, label: "10m", mins: 10)
                            timeoutBtn(m, label: "1h", mins: 60)
                            timeoutBtn(m, label: "1 día", mins: 1440)
                            timeoutBtn(m, label: "Quitar", mins: 0)
                        }
                    }

                    Button("Expulsar del Servidor (Kick)", role: .destructive) {
                        selectedMember = nil
                        Task {
                            await store.postAction("/api/mobile/members/action", payload: [
                                "member_id": m.id, "action": "kick", "reason": modReason
                            ], successMsg: "\(m.display_name) expulsado")
                        }
                    }

                    Button("Banear Permanentemente", role: .destructive) {
                        confirmBanMember = m
                    }
                }
            }
            .navigationTitle(m.display_name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") { selectedMember = nil }
                }
            }
        }
    }

    private func timeoutBtn(_ m: DiscordMemberItem, label: String, mins: Int) -> some View {
        Button("Timeout \(label)") {
            Task {
                await store.postAction("/api/mobile/members/action", payload: [
                    "member_id": m.id, "action": "timeout", "minutes": mins, "reason": modReason
                ], successMsg: mins > 0 ? "Timeout \(label) aplicado" : "Timeout retirado")
            }
        }
        .font(.system(size: 12, weight: .bold))
        .buttonStyle(.bordered)
        .tint(mins == 0 ? .green : .orange)
    }
}
