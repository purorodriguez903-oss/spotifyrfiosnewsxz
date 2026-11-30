import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: DenzelStore
    @State private var newServerName: String = ""
    @State private var botActivityText: String = "DENZEL XIT • iOS Admin"
    @State private var selectedBotStatus: String = "online"
    @State private var verifyLevel: String = "low"

    // Permanent Invite Publisher (Channel 1521338694441631855)
    @State private var inviteNote: String = "¡Únete al Discord oficial de Denzel XT y comparte este enlace permanente!"
    @State private var customInviteUrl: String = ""
    @State private var mentionOnInvite: Bool = false

    private let gridColumns = [
        GridItem(.flexible(), spacing: 11),
        GridItem(.flexible(), spacing: 11)
    ]

    private var isDark: Bool { store.darkNeonTheme }
    private var bgCol: Color { isDark ? Color(red: 0.035, green: 0.039, blue: 0.055) : Color(red: 0.955, green: 0.957, blue: 0.969) }
    private var cardCol: Color { isDark ? Color(red: 0.075, green: 0.082, blue: 0.114) : Color.white }
    private var subBgCol: Color { isDark ? Color(red: 0.11, green: 0.12, blue: 0.165) : Color(red: 0.94, green: 0.95, blue: 0.97) }
    private var strokeCol: Color { isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.05) }
    private var textCol: Color { isDark ? .white : Color(red: 0.08, green: 0.08, blue: 0.10) }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 15) {
                // Header
                ZStack {
                    Text("DENZEL BOT REAL")
                        .font(.system(size: 16.5, weight: .heavy, design: .rounded))
                        .foregroundColor(textCol)

                    HStack {
                        Button(action: { Task { await store.refreshOverview() } }) {
                            HStack(spacing: 5) {
                                Circle()
                                    .fill(store.isConnected ? Color(red: 0.16, green: 0.85, blue: 0.45) : Color(red: 0.92, green: 0.16, blue: 0.24))
                                    .frame(width: 7, height: 7)
                                Text(store.isConnected ? "100% REAL" : "OFFLINE")
                                    .font(.system(size: 10, weight: .heavy))
                                    .foregroundColor(textCol)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(cardCol)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(store.isConnected ? Color.green.opacity(0.45) : strokeCol, lineWidth: 1))
                        }

                        Spacer()

                        Button(action: { store.showSettingsSheet = true }) {
                            Image(systemName: "gearshape.fill")
                                .font(.system(size: 15.5, weight: .semibold))
                                .foregroundColor(textCol)
                                .frame(width: 37, height: 37)
                                .background(cardCol)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(strokeCol, lineWidth: 1))
                        }
                    }
                }
                .padding(.top, 4)

                // Hero Server Banner Card
                HStack(spacing: 14) {
                    if let iconStr = store.guild?.icon, let url = URL(string: iconStr), !iconStr.isEmpty {
                        AsyncImage(url: url) { img in
                            img.resizable().scaledToFill()
                        } placeholder: {
                            Image("DenzelLogo").resizable().scaledToFill()
                        }
                        .frame(width: 56, height: 56)
                        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 15, style: .continuous)
                                .stroke(Color(red: 0.92, green: 0.16, blue: 0.24).opacity(0.7), lineWidth: 1.4)
                        )
                    } else {
                        Image("DenzelLogo")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 56, height: 56)
                            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 5) {
                            Text(store.guild?.name ?? "Denzel Discord Bot")
                                .font(.system(size: 17, weight: .heavy))
                                .foregroundColor(textCol)
                                .lineLimit(1)
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 13))
                                .foregroundColor(Color(red: 0.35, green: 0.48, blue: 1.0))
                        }
                        Text(store.isConnected ? "\(store.botName) • \(store.botLatencyMs)ms • \(store.lastSyncText)" : "Conecta tu Railway / Host abajo para control real")
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundColor(.secondary)
                        if store.isConnected {
                            Text("Voz: \(store.guild?.voice_connected == true ? (store.guild?.voice_channel_name ?? "Conectado") : "Desconectado") • Up \(store.botUptime)")
                                .font(.system(size: 10.5, weight: .semibold))
                                .foregroundColor(Color(red: 0.22, green: 0.85, blue: 0.48))
                        }
                    }

                    Spacer()
                }
                .padding(15)
                .background(cardCol)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color(red: 0.92, green: 0.16, blue: 0.24).opacity(0.32), lineWidth: 1))

                // Bot URL Connection Bar
                VStack(alignment: .leading, spacing: 9) {
                    HStack {
                        Text("Conexión en Tiempo Real (Railway / Host)")
                            .font(.system(size: 13.5, weight: .bold))
                            .foregroundColor(textCol)
                        Spacer()
                        if store.isBusy {
                            ProgressView().scaleEffect(0.8)
                        }
                    }

                    TextField("https://tu-bot.up.railway.app", text: $store.botBaseUrl)
                        .textInputAutocapitalization(.never)
                        .disableAutocorrection(true)
                        .font(.system(size: 12, design: .monospaced))
                        .padding(10)
                        .background(subBgCol)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    if !store.connectionError.isEmpty {
                        Text("Error: \(store.connectionError) (Usa /panel_url en Discord para ver tu link exacto de Railway)")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(Color(red: 0.96, green: 0.30, blue: 0.35))
                    }

                    HStack(spacing: 10) {
                        Button(action: { Task { await store.refreshOverview() } }) {
                            HStack(spacing: 6) {
                                Image(systemName: "bolt.horizontal.circle.fill")
                                Text("Sincronizar 100% Real")
                            }
                            .font(.system(size: 13, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color(red: 0.92, green: 0.16, blue: 0.24))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                        }

                        Button(action: {
                            store.botBaseUrl = "http://127.0.0.1:8080"
                            Task { await store.refreshOverview() }
                        }) {
                            Text("Local")
                                .font(.system(size: 12.5, weight: .bold))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(subBgCol)
                                .foregroundColor(textCol)
                                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                        }
                    }
                }
                .padding(14)
                .background(cardCol)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(strokeCol, lineWidth: 1))

                // Real Server Stats Grid
                LazyVGrid(columns: gridColumns, spacing: 11) {
                    statTile(
                        title: "Miembros Online",
                        subtitle: "\(store.guild?.online_count ?? 0) de \(store.guild?.member_count ?? store.members.count)",
                        icon: "person.2.fill",
                        tint: Color(red: 0.16, green: 0.80, blue: 0.45),
                        bg: Color(red: 0.16, green: 0.80, blue: 0.45).opacity(0.14)
                    ) { store.selectedTab = 2 }

                    statTile(
                        title: "Roles & Colores",
                        subtitle: "\(store.guild?.role_count ?? store.roles.count) roles",
                        icon: "tag.fill",
                        tint: Color(red: 0.26, green: 0.56, blue: 1.0),
                        bg: Color(red: 0.26, green: 0.56, blue: 1.0).opacity(0.15)
                    ) { store.selectedTab = 1 }

                    statTile(
                        title: "Canales & Categorías",
                        subtitle: "\(store.categories.count) cat • \(store.guild?.channel_count ?? store.channels.count) ch",
                        icon: "folder.fill",
                        tint: Color(red: 0.98, green: 0.52, blue: 0.16),
                        bg: Color(red: 0.98, green: 0.52, blue: 0.16).opacity(0.15)
                    ) { store.selectedTab = 3 }

                    statTile(
                        title: "Notify Lives",
                        subtitle: "\(store.liveStreamers.count) creadores • #\(store.livesChannelName)",
                        icon: "dot.radiowaves.left.and.right",
                        tint: Color(red: 0.99, green: 0.17, blue: 0.33),
                        bg: Color(red: 0.99, green: 0.17, blue: 0.33).opacity(0.15)
                    ) { store.selectedTab = 4 }
                }

                // Permanent Server Invite Link Card (Channel 1521338694441631855)
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Image(systemName: "link.badge.plus")
                            .foregroundColor(Color(red: 0.35, green: 0.68, blue: 1.0))
                        Text("Link Permanente del DC (#\(store.linkChannelName))")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(textCol)
                    }

                    Text("Canal ID: \(store.linkChannelId)")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(.secondary)

                    HStack(spacing: 8) {
                        Text(store.permanentInviteUrl)
                            .font(.system(size: 12.5, weight: .semibold, design: .monospaced))
                            .foregroundColor(Color(red: 0.35, green: 0.72, blue: 1.0))
                            .lineLimit(1)
                        Spacer()
                        Button(action: {
                            UIPasteboard.general.string = store.permanentInviteUrl
                            store.showBanner("Link copiado al portapapeles")
                        }) {
                            Label("Copiar", systemImage: "doc.on.doc.fill")
                                .font(.system(size: 11.5, weight: .bold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(subBgCol)
                                .foregroundColor(textCol)
                                .clipShape(Capsule())
                        }
                    }
                    .padding(10)
                    .background(subBgCol)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    TextField("Link personalizado opcional (vacío = automático)", text: $customInviteUrl)
                        .textInputAutocapitalization(.never)
                        .disableAutocorrection(true)
                        .font(.system(size: 12))
                        .padding(9)
                        .background(subBgCol)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                    TextField("Mensaje al compartir...", text: $inviteNote)
                        .font(.system(size: 12))
                        .padding(9)
                        .background(subBgCol)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                    Toggle("Mencionar @everyone al mandar link", isOn: $mentionOnInvite)
                        .font(.system(size: 12.5, weight: .medium))
                        .tint(Color(red: 0.92, green: 0.16, blue: 0.24))

                    HStack(spacing: 10) {
                        Button(action: {
                            Task {
                                await store.publishPermanentInvite(
                                    note: inviteNote,
                                    mentionEveryone: mentionOnInvite,
                                    customUrl: customInviteUrl,
                                    regenerate: false,
                                    sendToChannel: true
                                )
                            }
                        }) {
                            Label("Mandar a #\(store.linkChannelName)", systemImage: "paperplane.fill")
                                .font(.system(size: 12.5, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(Color(red: 0.24, green: 0.56, blue: 1.0))
                                .foregroundColor(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }

                        Button(action: {
                            Task {
                                await store.publishPermanentInvite(
                                    note: inviteNote,
                                    mentionEveryone: mentionOnInvite,
                                    customUrl: "",
                                    regenerate: true,
                                    sendToChannel: true
                                )
                            }
                        }) {
                            Text("Regenerar")
                                .font(.system(size: 12.5, weight: .bold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .background(subBgCol)
                                .foregroundColor(textCol)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                    }
                }
                .padding(14)
                .background(cardCol)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(strokeCol, lineWidth: 1))

                // Quick Server Controls
                VStack(alignment: .leading, spacing: 12) {
                    Text("Control Total del Servidor")
                        .font(.system(size: 14.5, weight: .bold))
                        .foregroundColor(textCol)

                    HStack(spacing: 8) {
                        TextField("Nuevo nombre del servidor...", text: $newServerName)
                            .font(.system(size: 13))
                            .padding(10)
                            .background(subBgCol)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                        Button("Renombrar") {
                            let target = newServerName.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !target.isEmpty else { return }
                            Task {
                                await store.postAction("/api/mobile/server/edit", payload: [
                                    "action": "rename", "name": target
                                ], successMsg: "Servidor renombrado")
                            }
                        }
                        .font(.system(size: 12.5, weight: .bold))
                        .padding(.horizontal, 13)
                        .padding(.vertical, 10)
                        .background(Color(red: 0.22, green: 0.56, blue: 1.0))
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }

                    HStack(spacing: 8) {
                        Picker("Estado", selection: $selectedBotStatus) {
                            Text("Online").tag("online")
                            Text("No Molestar").tag("dnd")
                            Text("Ausente").tag("idle")
                        }
                        .pickerStyle(.segmented)
                    }

                    HStack(spacing: 8) {
                        TextField("Actividad del bot...", text: $botActivityText)
                            .font(.system(size: 12.5))
                            .padding(9)
                            .background(subBgCol)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                        Button("Aplicar") {
                            Task {
                                await store.postAction("/api/mobile/server/edit", payload: [
                                    "action": "bot_status",
                                    "status": selectedBotStatus,
                                    "activity_text": botActivityText
                                ], successMsg: "Estado del bot actualizado")
                            }
                        }
                        .font(.system(size: 12.5, weight: .bold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(Color(red: 0.92, green: 0.16, blue: 0.24))
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }

                    HStack(spacing: 8) {
                        Picker("Seguridad Verificación", selection: $verifyLevel) {
                            Text("Ninguna").tag("none")
                            Text("Baja").tag("low")
                            Text("Media").tag("medium")
                            Text("Alta").tag("high")
                        }
                        .pickerStyle(.menu)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(subBgCol)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                        Button("Guardar Nivel") {
                            Task {
                                await store.postAction("/api/mobile/server/edit", payload: [
                                    "action": "verification", "level": verifyLevel
                                ], successMsg: "Verificación actualizada")
                            }
                        }
                        .font(.system(size: 12, weight: .bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(subBgCol)
                        .foregroundColor(textCol)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    }

                    HStack(spacing: 8) {
                        Button(action: {
                            let targetLock = !store.lockdownActive
                            store.lockdownActive = targetLock
                            Task {
                                await store.postAction("/api/mobile/server/edit", payload: [
                                    "action": "lockdown", "locked": targetLock
                                ], successMsg: targetLock ? "Servidor en Lockdown" : "Servidor Desbloqueado")
                            }
                        }) {
                            Label(store.lockdownActive ? "Quitar Lockdown" : "Lockdown Global", systemImage: "lock.shield.fill")
                                .font(.system(size: 12, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(store.lockdownActive ? Color.green.opacity(0.2) : Color(red: 0.92, green: 0.16, blue: 0.24).opacity(0.18))
                                .foregroundColor(store.lockdownActive ? .green : Color(red: 0.98, green: 0.35, blue: 0.40))
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }

                        Button(action: {
                            Task {
                                await store.postAction("/api/mobile/server/edit", payload: ["action": "voice_reconnect"], successMsg: "Reconectando bot a Voz 24/7")
                            }
                        }) {
                            Label("Voz 24/7", systemImage: "waveform")
                                .font(.system(size: 12, weight: .bold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .background(subBgCol)
                                .foregroundColor(textCol)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }

                        Button(action: {
                            Task {
                                await store.postAction("/api/mobile/server/edit", payload: ["action": "refresh_panels"], successMsg: "Paneles refrescados")
                            }
                        }) {
                            Image(systemName: "arrow.triangle.2.circlepath")
                                .font(.system(size: 13, weight: .bold))
                                .padding(10)
                                .background(subBgCol)
                                .foregroundColor(textCol)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                    }
                }
                .padding(14)
                .background(cardCol)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(strokeCol, lineWidth: 1))

                Spacer(minLength: 96)
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
        }
        .background(bgCol.ignoresSafeArea())
    }

    private func statTile(title: String, subtitle: String, icon: String, tint: Color, bg: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(tint)
                    .frame(width: 34, height: 34)
                    .background(bg)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 13.5, weight: .bold))
                        .foregroundColor(textCol)
                    Text(subtitle)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(13)
            .background(cardCol)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(strokeCol, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}
