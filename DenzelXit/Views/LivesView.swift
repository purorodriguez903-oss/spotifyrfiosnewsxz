import SwiftUI

struct LivesView: View {
    @EnvironmentObject private var store: DenzelStore

    @State private var platform: String = "tiktok"
    @State private var creatorInput: String = ""
    @State private var displayName: String = ""
    @State private var mentionTarget: String = "@everyone"
    @State private var customMessage: String = "¡Ya prendió live! Entren todos a apoyar 🔥"

    // Quick manual live alert
    @State private var manualLink: String = ""
    @State private var manualTitle: String = "¡Estamos en directo ahora mismo!"

    private var isDark: Bool { store.darkNeonTheme }
    private var bgCol: Color { isDark ? Color(red: 0.035, green: 0.039, blue: 0.055) : Color(red: 0.955, green: 0.957, blue: 0.969) }
    private var cardCol: Color { isDark ? Color(red: 0.075, green: 0.082, blue: 0.114) : Color.white }
    private var subBgCol: Color { isDark ? Color(red: 0.11, green: 0.12, blue: 0.165) : Color(red: 0.94, green: 0.95, blue: 0.97) }
    private var strokeCol: Color { isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.05) }
    private var textCol: Color { isDark ? .white : Color(red: 0.08, green: 0.08, blue: 0.10) }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 15) {
                HStack {
                    Text("NOTIFICADOR DE LIVES")
                        .font(.system(size: 16.5, weight: .heavy, design: .rounded))
                        .foregroundColor(textCol)
                    Spacer()
                    Button(action: {
                        Task {
                            await store.postAction("/api/mobile/lives/check", payload: ["force_notify": false], successMsg: "Lives revisados en tiempo real")
                        }
                    }) {
                        Label("Revisar Ya", systemImage: "arrow.clockwise")
                            .font(.system(size: 12, weight: .bold))
                            .padding(.horizontal, 11)
                            .padding(.vertical, 6)
                            .background(Color(red: 0.92, green: 0.16, blue: 0.24).opacity(0.18))
                            .foregroundColor(Color(red: 0.99, green: 0.30, blue: 0.38))
                            .clipShape(Capsule())
                    }
                }
                .padding(.top, 4)

                // Target Channel Info Card (1552827664136540211)
                HStack(spacing: 12) {
                    Image(systemName: "dot.radiowaves.left.and.right")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color(red: 0.99, green: 0.17, blue: 0.33))
                        .frame(width: 44, height: 44)
                        .background(Color(red: 0.99, green: 0.17, blue: 0.33).opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Canal Automático: #\(store.livesChannelName)")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(textCol)
                        Text("ID: \(store.livesChannelId) • Monitor cada 45s 24/7")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .padding(14)
                .background(cardCol)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(strokeCol, lineWidth: 1))

                // Add Streamer Auto-Notify Card
                VStack(alignment: .leading, spacing: 10) {
                    Text("Agregar Creador Auto-Notify (TikTok / Kick / Twitch / YT)")
                        .font(.system(size: 13.5, weight: .bold))
                        .foregroundColor(textCol)

                    Picker("Plataforma", selection: $platform) {
                        Text("TikTok").tag("tiktok")
                        Text("Kick").tag("kick")
                        Text("Twitch").tag("twitch")
                        Text("YouTube").tag("youtube")
                    }
                    .pickerStyle(.segmented)

                    TextField("@usuario o link completo (ej. tiktok.com/@rafa)", text: $creatorInput)
                        .textInputAutocapitalization(.never)
                        .disableAutocorrection(true)
                        .font(.system(size: 13))
                        .padding(10)
                        .background(subBgCol)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    TextField("Nombre visible (opcional)", text: $displayName)
                        .font(.system(size: 12.5))
                        .padding(10)
                        .background(subBgCol)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    TextField("Mensaje personalizado al prender live", text: $customMessage)
                        .font(.system(size: 12.5))
                        .padding(10)
                        .background(subBgCol)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    HStack {
                        Text("Mencionar:")
                            .font(.system(size: 12.5, weight: .semibold))
                            .foregroundColor(.secondary)
                        Spacer()
                        Picker("Ping", selection: $mentionTarget) {
                            Text("@everyone").tag("@everyone")
                            Text("@here").tag("@here")
                            Text("Sin mención").tag("none")
                            ForEach(store.roles) { r in
                                Text("@\(r.name)").tag("<@&\(r.id)>")
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(subBgCol)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    Button(action: {
                        let raw = creatorInput.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !raw.isEmpty else { return }
                        creatorInput = ""
                        let dName = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
                        displayName = ""
                        Task {
                            await store.postAction("/api/mobile/lives/add", payload: [
                                "platform": platform,
                                "username": raw,
                                "display_name": dName,
                                "mention": mentionTarget,
                                "custom_message": customMessage,
                                "channel_id": store.livesChannelId,
                                "notify_if_live": true
                            ], successMsg: "Creador agregado al monitor 24/7")
                        }
                    }) {
                        Label("Agregar y Monitorear 24/7", systemImage: "plus.circle.fill")
                            .font(.system(size: 13.5, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                            .background(Color(red: 0.99, green: 0.17, blue: 0.33))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    }
                }
                .padding(14)
                .background(cardCol)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(strokeCol, lineWidth: 1))

                // Tracked Streamers List
                VStack(alignment: .leading, spacing: 8) {
                    Text("Creadores Monitoreados (\(store.liveStreamers.count))")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(textCol)

                    if store.liveStreamers.isEmpty {
                        Text(store.isConnected ? "Aún no agregas cuentas. Agrega una arriba y cuando prenda live caerá la notificación en #\(store.livesChannelName)." : "Conecta el bot en Inicio para ver los creadores seguidos.")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(cardCol)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    } else {
                        ForEach(store.liveStreamers) { s in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack(spacing: 11) {
                                    Text(platformEmoji(s.platform))
                                        .font(.system(size: 22))

                                    VStack(alignment: .leading, spacing: 2) {
                                        HStack(spacing: 6) {
                                            Text(s.display_name)
                                                .font(.system(size: 14.5, weight: .bold))
                                                .foregroundColor(textCol)
                                            Text(s.is_live ? "EN VIVO" : (s.enabled ? "VIGILANDO" : "PAUSADO"))
                                                .font(.system(size: 9, weight: .heavy))
                                                .foregroundColor(.white)
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(s.is_live ? Color.red : (s.enabled ? Color.green : Color.gray))
                                                .clipShape(Capsule())
                                        }
                                        Text("\(s.platform.uppercased()) • @\(s.username) • \(s.mention)")
                                            .font(.system(size: 11))
                                            .foregroundColor(.secondary)
                                        if let err = s.last_error, !err.isEmpty {
                                            Text("Aviso: \(err)")
                                                .font(.system(size: 10))
                                                .foregroundColor(.orange)
                                        }
                                    }
                                    Spacer()
                                }

                                HStack(spacing: 8) {
                                    Button(s.enabled ? "Pausar" : "Activar") {
                                        Task {
                                            await store.postAction("/api/mobile/lives/toggle", payload: [
                                                "id": s.id, "enabled": !s.enabled
                                            ], successMsg: s.enabled ? "Monitor pausado" : "Monitor activado")
                                        }
                                    }
                                    .font(.system(size: 11.5, weight: .bold))
                                    .buttonStyle(.bordered)

                                    Button("Probar Notificación") {
                                        Task {
                                            await store.postAction("/api/mobile/lives/check", payload: [
                                                "id": s.id, "force_notify": true
                                            ], successMsg: "Alerta enviada a #\(store.livesChannelName)")
                                        }
                                    }
                                    .font(.system(size: 11.5, weight: .bold))
                                    .buttonStyle(.bordered)
                                    .tint(.pink)

                                    Spacer()
                                    Button(role: .destructive) {
                                        Task {
                                            await store.postAction("/api/mobile/lives/remove", payload: ["id": s.id], successMsg: "Creador eliminado")
                                        }
                                    } label: {
                                        Image(systemName: "trash")
                                            .font(.system(size: 13))
                                    }
                                    .buttonStyle(.bordered)
                                    .tint(.red)
                                }
                            }
                            .padding(13)
                            .background(cardCol)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(s.is_live ? Color.red.opacity(0.6) : strokeCol, lineWidth: 1))
                        }
                    }
                }

                // Quick Manual Live Link Send
                VStack(alignment: .leading, spacing: 9) {
                    Text("Enviar Link Manual Ahora a #\(store.livesChannelName)")
                        .font(.system(size: 13.5, weight: .bold))
                        .foregroundColor(textCol)

                    TextField("Link directo del live (TikTok / Kick / Twitch / YT)", text: $manualLink)
                        .textInputAutocapitalization(.never)
                        .disableAutocorrection(true)
                        .font(.system(size: 12.5))
                        .padding(10)
                        .background(subBgCol)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    TextField("Título del directo", text: $manualTitle)
                        .font(.system(size: 12.5))
                        .padding(10)
                        .background(subBgCol)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    Button(action: {
                        let lnk = manualLink.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !lnk.isEmpty else { return }
                        manualLink = ""
                        Task {
                            await store.postAction("/api/mobile/lives/send_manual", payload: [
                                "platform": platform,
                                "url": lnk,
                                "title": manualTitle,
                                "mention": mentionTarget,
                                "channel_id": store.livesChannelId
                            ], successMsg: "Link de live publicado en #\(store.livesChannelName)", reload: false)
                        }
                    }) {
                        Label("Publicar Live Ahora", systemImage: "paperplane.fill")
                            .font(.system(size: 13, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color(red: 0.24, green: 0.56, blue: 1.0))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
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

    private func platformEmoji(_ p: String) -> String {
        switch p.lowercased() {
        case "tiktok": return "🎵"
        case "kick": return "🟢"
        case "twitch": return "🟣"
        case "youtube": return "🔴"
        default: return "📡"
        }
    }
}
