import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: DenzelStore
    @State private var newServerName: String = ""
    @State private var botActivityText: String = "DENZEL XIT • iOS Admin"
    @State private var selectedBotStatus: String = "online"

    private let gridColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private var isDark: Bool { store.darkNeonTheme }
    private var bgCol: Color { isDark ? Color(red: 0.035, green: 0.039, blue: 0.055) : Color(red: 0.955, green: 0.957, blue: 0.969) }
    private var cardCol: Color { isDark ? Color(red: 0.075, green: 0.082, blue: 0.114) : Color.white }
    private var subBgCol: Color { isDark ? Color(red: 0.11, green: 0.12, blue: 0.165) : Color(red: 0.94, green: 0.95, blue: 0.97) }
    private var strokeCol: Color { isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.05) }
    private var textCol: Color { isDark ? .white : Color(red: 0.08, green: 0.08, blue: 0.10) }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                // Header
                ZStack {
                    Text("DENZEL BOT")
                        .font(.system(size: 17, weight: .heavy, design: .rounded))
                        .foregroundColor(textCol)

                    HStack {
                        Button(action: { Task { await store.refreshOverview() } }) {
                            HStack(spacing: 5) {
                                Circle()
                                    .fill(store.isConnected ? Color(red: 0.16, green: 0.82, blue: 0.45) : Color(red: 0.92, green: 0.16, blue: 0.24))
                                    .frame(width: 6.5, height: 6.5)
                                Text(store.isConnected ? "ONLINE" : "OFFLINE")
                                    .font(.system(size: 10.5, weight: .bold))
                                    .foregroundColor(textCol)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(cardCol)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(strokeCol, lineWidth: 1))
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
                    Image("DenzelLogo")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 54, height: 54)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(Color(red: 0.92, green: 0.16, blue: 0.24).opacity(0.65), lineWidth: 1.4)
                        )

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
                        Text(store.isConnected ? "\(store.botName) • \(store.botLatencyMs)ms • Up \(store.botUptime)" : "Sin conexión activa al bot")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                    }

                    Spacer()
                }
                .padding(16)
                .background(cardCol)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color(red: 0.92, green: 0.16, blue: 0.24).opacity(0.32), lineWidth: 1))

                // Bot URL Connection Bar
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Conexión Railway / Host del Bot")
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
                        Text("Error: \(store.connectionError)")
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundColor(Color(red: 0.96, green: 0.30, blue: 0.35))
                    }

                    HStack(spacing: 10) {
                        Button(action: { Task { await store.refreshOverview() } }) {
                            HStack(spacing: 6) {
                                Image(systemName: "bolt.horizontal.circle.fill")
                                Text("Conectar / Sincronizar")
                            }
                            .font(.system(size: 13, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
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
                                .padding(.vertical, 11)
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

                // 2x2 Discord Summary Grid
                LazyVGrid(columns: gridColumns, spacing: 12) {
                    Button(action: { store.selectedTab = 1 }) {
                        statCard(
                            icon: "tag.fill",
                            color: Color(red: 0.92, green: 0.16, blue: 0.24),
                            title: "Roles",
                            subtitle: "\(store.roles.count) en servidor"
                        )
                    }.buttonStyle(.plain)

                    Button(action: { store.selectedTab = 2 }) {
                        statCard(
                            icon: "person.3.fill",
                            color: Color(red: 0.26, green: 0.58, blue: 1.0),
                            title: "Miembros",
                            subtitle: "\(store.guild?.online_count ?? 0) online / \(store.guild?.member_count ?? 0)"
                        )
                    }.buttonStyle(.plain)

                    Button(action: { store.selectedTab = 3 }) {
                        statCard(
                            icon: "number.square.fill",
                            color: Color(red: 0.16, green: 0.82, blue: 0.45),
                            title: "Canales",
                            subtitle: "\(store.channels.count) creados"
                        )
                    }.buttonStyle(.plain)

                    Button(action: {
                        store.lockdownActive.toggle()
                        Task {
                            await store.postAction("/api/mobile/server/edit", payload: [
                                "action": "lockdown",
                                "locked": store.lockdownActive
                            ], successMsg: store.lockdownActive ? "Servidor BLOQUEADO 🔒" : "Servidor DESBLOQUEADO 🔓")
                        }
                    }) {
                        statCard(
                            icon: store.lockdownActive ? "lock.shield.fill" : "shield.fill",
                            color: store.lockdownActive ? Color(red: 0.98, green: 0.30, blue: 0.30) : Color(red: 0.72, green: 0.44, blue: 1.0),
                            title: "Lockdown",
                            subtitle: store.lockdownActive ? "Canales Cerrados" : "Protección Normal"
                        )
                    }.buttonStyle(.plain)
                }

                // Server Controls Card (Rename, Bot Activity, Refresh Panels)
                Text("Control Global del Servidor")
                    .font(.system(size: 16.5, weight: .bold))
                    .foregroundColor(textCol)

                VStack(spacing: 12) {
                    HStack(spacing: 8) {
                        TextField("Nuevo nombre del servidor...", text: $newServerName)
                            .font(.system(size: 13.5))
                            .padding(10)
                            .background(subBgCol)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                        Button(action: {
                            guard !newServerName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                            let targetName = newServerName
                            newServerName = ""
                            Task {
                                await store.postAction("/api/mobile/server/edit", payload: [
                                    "action": "rename",
                                    "name": targetName
                                ], successMsg: "Servidor renombrado")
                            }
                        }) {
                            Text("Renombrar")
                                .font(.system(size: 12.5, weight: .bold))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(Color(red: 0.26, green: 0.58, blue: 1.0))
                                .foregroundColor(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                    }

                    Divider().background(strokeCol)

                    HStack(spacing: 8) {
                        TextField("Actividad del Bot...", text: $botActivityText)
                            .font(.system(size: 13.5))
                            .padding(10)
                            .background(subBgCol)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                        Button(action: {
                            Task {
                                await store.postAction("/api/mobile/server/edit", payload: [
                                    "action": "bot_status",
                                    "status": selectedBotStatus,
                                    "activity_text": botActivityText
                                ], successMsg: "Estado del Bot actualizado")
                            }
                        }) {
                            Text("Aplicar")
                                .font(.system(size: 12.5, weight: .bold))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(Color(red: 0.16, green: 0.80, blue: 0.44))
                                .foregroundColor(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                    }

                    HStack(spacing: 8) {
                        ForEach(["online", "idle", "dnd"], id: \.self) { st in
                            Button(action: { selectedBotStatus = st }) {
                                Text(st.uppercased())
                                    .font(.system(size: 11, weight: .bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 7)
                                    .background(selectedBotStatus == st ? Color(red: 0.92, green: 0.16, blue: 0.24) : subBgCol)
                                    .foregroundColor(selectedBotStatus == st ? .white : textCol)
                                    .clipShape(Capsule())
                            }
                        }
                    }

                    Button(action: {
                        Task {
                            await store.postAction("/api/mobile/server/edit", payload: [
                                "action": "refresh_panels"
                            ], successMsg: "Paneles Tickets/Anuncios/Keys actualizados")
                        }
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.clockwise.circle.fill")
                            Text("Actualizar Paneles de Discord (Tickets / Anuncios)")
                        }
                        .font(.system(size: 12.5, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(subBgCol)
                        .foregroundColor(textCol)
                        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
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

    private func statCard(icon: String, color: Color, title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(color)
                .frame(width: 36, height: 36)
                .background(color.opacity(0.16))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(textCol)
                Text(subtitle)
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(cardCol)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(strokeCol, lineWidth: 1))
    }
}
