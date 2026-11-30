import SwiftUI

struct ChannelsView: View {
    @EnvironmentObject private var store: DenzelStore

    @State private var showCreateChannel: Bool = false
    @State private var newChName: String = ""
    @State private var newChType: String = "text"
    @State private var selectedChannel: DiscordChannelItem?

    // Channel Editor / Message Sender state
    @State private var editChName: String = ""
    @State private var editLocked: Bool = false
    @State private var editSlowmode: Int = 0
    @State private var msgTitle: String = "Anuncio DENZEL XIT"
    @State private var msgBody: String = ""
    @State private var msgMentionAll: Bool = false

    private var isDark: Bool { store.darkNeonTheme }
    private var bgCol: Color { isDark ? Color(red: 0.035, green: 0.039, blue: 0.055) : Color(red: 0.955, green: 0.957, blue: 0.969) }
    private var cardCol: Color { isDark ? Color(red: 0.075, green: 0.082, blue: 0.114) : Color.white }
    private var strokeCol: Color { isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.05) }
    private var textCol: Color { isDark ? .white : Color(red: 0.08, green: 0.08, blue: 0.10) }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 15) {
                ZStack {
                    Text("CANALES & MENSAJES")
                        .font(.system(size: 16.5, weight: .heavy, design: .rounded))
                        .foregroundColor(textCol)

                    HStack {
                        Spacer()
                        Button(action: {
                            newChName = ""
                            newChType = "text"
                            showCreateChannel = true
                        }) {
                            Image(systemName: "plus")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 36, height: 36)
                                .background(Color(red: 0.92, green: 0.16, blue: 0.24))
                                .clipShape(Circle())
                        }
                    }
                }
                .padding(.top, 4)

                VStack(spacing: 0) {
                    if store.channels.isEmpty {
                        Text(store.isConnected ? "No hay canales." : "Conecta el bot en Inicio para administrar canales y enviar anuncios.")
                            .font(.system(size: 13.5))
                            .foregroundColor(.secondary)
                            .padding(20)
                    } else {
                        ForEach(Array(store.channels.enumerated()), id: \.element.id) { idx, ch in
                            Button(action: {
                                editChName = ch.name
                                editLocked = ch.locked
                                editSlowmode = ch.slowmode
                                selectedChannel = ch
                            }) {
                                HStack(spacing: 12) {
                                    Image(systemName: ch.type == "voice" ? "speaker.wave.2.fill" : (ch.type == "category" ? "folder.fill" : (ch.locked ? "lock.fill" : "number")))
                                        .font(.system(size: 15))
                                        .foregroundColor(ch.locked ? Color(red: 0.92, green: 0.16, blue: 0.24) : Color(red: 0.26, green: 0.58, blue: 1.0))
                                        .frame(width: 24)

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(ch.name)
                                            .font(.system(size: 14.5, weight: .bold))
                                            .foregroundColor(textCol)
                                        Text("\(ch.type.uppercased())\(ch.category.isEmpty ? "" : " • \(ch.category)")\(ch.slowmode > 0 ? " • Slow \(ch.slowmode)s" : "")")
                                            .font(.system(size: 11))
                                            .foregroundColor(.secondary)
                                    }

                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12))
                                        .foregroundColor(.secondary)
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                            }
                            .buttonStyle(.plain)

                            if idx < store.channels.count - 1 {
                                Divider().background(strokeCol).padding(.leading, 48)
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
            .padding(.top, 10)
        }
        .background(bgCol.ignoresSafeArea())
        .sheet(isPresented: $showCreateChannel) {
            NavigationView {
                Form {
                    TextField("Nombre del canal", text: $newChName)
                    Picker("Tipo", selection: $newChType) {
                        Text("Canal de Texto").tag("text")
                        Text("Canal de Voz").tag("voice")
                        Text("Categoría").tag("category")
                    }
                    Button("Crear Canal") {
                        let name = newChName.isEmpty ? "nuevo-canal" : newChName
                        showCreateChannel = false
                        Task {
                            await store.postAction("/api/mobile/channels/create", payload: [
                                "name": name, "type": newChType
                            ], successMsg: "Canal '\(name)' creado")
                        }
                    }
                }
                .navigationTitle("Nuevo Canal")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Cerrar") { showCreateChannel = false }
                    }
                }
            }
        }
        .sheet(item: $selectedChannel) { ch in
            NavigationView {
                Form {
                    if ch.type == "text" {
                        Section(header: Text("Enviar Anuncio / Mensaje")) {
                            TextField("Título (opcional para Embed)", text: $msgTitle)
                            TextField("Escribe el mensaje...", text: $msgBody)
                            Toggle("Mencionar @everyone", isOn: $msgMentionAll)
                            Button("Enviar al Canal #\(ch.name)") {
                                let b = msgBody
                                guard !b.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                                msgBody = ""
                                Task {
                                    await store.postAction("/api/mobile/messages/send", payload: [
                                        "channel_id": ch.id,
                                        "title": msgTitle,
                                        "content": b,
                                        "mention_everyone": msgMentionAll
                                    ], successMsg: "Mensaje enviado a #\(ch.name)")
                                }
                            }
                        }

                        Section(header: Text("Limpiar Mensajes (Purge)")) {
                            HStack {
                                ForEach([10, 25, 50, 100], id: \.self) { count in
                                    Button("\(count)") {
                                        Task {
                                            await store.postAction("/api/mobile/messages/purge", payload: [
                                                "channel_id": ch.id, "limit": count
                                            ], successMsg: "\(count) mensajes borrados")
                                        }
                                    }
                                    .buttonStyle(.bordered)
                                }
                            }
                        }
                    }

                    Section(header: Text("Ajustes del Canal")) {
                        TextField("Nombre", text: $editChName)
                        if ch.type == "text" {
                            Toggle("Bloquear escritura (@everyone)", isOn: $editLocked)
                            Stepper("Slowmode: \(editSlowmode)s", value: $editSlowmode, in: 0...120, step: 5)
                        }
                        Button("Guardar Cambios del Canal") {
                            let target = ch
                            selectedChannel = nil
                            var payload: [String: Any] = ["channel_id": target.id, "name": editChName]
                            if target.type == "text" {
                                payload["locked"] = editLocked
                                payload["slowmode"] = editSlowmode
                            }
                            Task {
                                await store.postAction("/api/mobile/channels/edit", payload: payload, successMsg: "Canal actualizado")
                            }
                        }
                        Button("Eliminar Canal", role: .destructive) {
                            let target = ch
                            selectedChannel = nil
                            Task {
                                await store.postAction("/api/mobile/channels/delete", payload: ["channel_id": target.id], successMsg: "Canal eliminado")
                            }
                        }
                    }
                }
                .navigationTitle("#\(ch.name)")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Cerrar") { selectedChannel = nil }
                    }
                }
            }
        }
    }
}
