import SwiftUI

struct ChannelsView: View {
    @EnvironmentObject private var store: DenzelStore

    @State private var showCreateChannel: Bool = false
    @State private var newChName: String = ""
    @State private var newChType: String = "text"
    @State private var newChCategoryId: String = ""
    @State private var newChTopic: String = ""
    @State private var newChPrivate: Bool = false

    @State private var selectedChannel: DiscordChannelItem?
    @State private var modalTab: Int = 0 // 0 = Chat/Mensajes, 1 = Ajustes Canal

    // Channel Editor / Message Sender state
    @State private var editChName: String = ""
    @State private var editTopic: String = ""
    @State private var editCategoryId: String = ""
    @State private var editLocked: Bool = false
    @State private var editHidden: Bool = false
    @State private var editNsfw: Bool = false
    @State private var editSlowmode: Int = 0

    @State private var msgTitle: String = ""
    @State private var msgBody: String = ""
    @State private var msgColor: Color = Color(hex: "#EB293D")
    @State private var msgMentionAll: Bool = false

    private var isDark: Bool { store.darkNeonTheme }
    private var bgCol: Color { isDark ? Color(red: 0.035, green: 0.039, blue: 0.055) : Color(red: 0.955, green: 0.957, blue: 0.969) }
    private var cardCol: Color { isDark ? Color(red: 0.075, green: 0.082, blue: 0.114) : Color.white }
    private var subBgCol: Color { isDark ? Color(red: 0.11, green: 0.12, blue: 0.165) : Color(red: 0.94, green: 0.95, blue: 0.97) }
    private var strokeCol: Color { isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.05) }
    private var textCol: Color { isDark ? .white : Color(red: 0.08, green: 0.08, blue: 0.10) }

    private var uncategorizedChannels: [DiscordChannelItem] {
        store.channels.filter { $0.type != "category" && ($0.category_id ?? "").isEmpty }
    }

    private func channels(inCategory catId: String) -> [DiscordChannelItem] {
        store.channels.filter { $0.type != "category" && ($0.category_id ?? "") == catId }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 15) {
                ZStack {
                    Text("CANALES & CATEGORÍAS")
                        .font(.system(size: 16.5, weight: .heavy, design: .rounded))
                        .foregroundColor(textCol)

                    HStack {
                        Spacer()
                        Button(action: {
                            newChName = ""
                            newChType = "text"
                            newChCategoryId = store.categories.first?.id ?? ""
                            newChTopic = ""
                            newChPrivate = false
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

                HStack {
                    Text("\(store.categories.count) categorías • \(store.channels.filter { $0.type != "category" }.count) canales reales")
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundColor(.secondary)
                    Spacer()
                    Button("Actualizar") { Task { await store.refreshOverview() } }
                        .font(.system(size: 12.5, weight: .bold))
                        .foregroundColor(Color(red: 0.35, green: 0.65, blue: 1.0))
                }

                if store.channels.isEmpty {
                    Text(store.isConnected ? "No hay canales." : "Conecta el bot en Inicio para ver todas las categorías, canales y mensajes reales.")
                        .font(.system(size: 13.5))
                        .foregroundColor(.secondary)
                        .padding(20)
                        .frame(maxWidth: .infinity)
                        .background(cardCol)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                } else {
                    if !uncategorizedChannels.isEmpty {
                        categorySection(title: "SIN CATEGORÍA", categoryObj: nil, items: uncategorizedChannels)
                    }

                    ForEach(store.categories) { cat in
                        let catObj = store.channels.first(where: { $0.id == cat.id })
                        categorySection(title: cat.name.uppercased(), categoryObj: catObj, items: channels(inCategory: cat.id))
                    }
                }

                Spacer(minLength: 96)
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
        }
        .background(bgCol.ignoresSafeArea())
        .sheet(isPresented: $showCreateChannel) {
            NavigationView {
                Form {
                    TextField("Nombre del canal o categoría", text: $newChName)
                    Picker("Tipo", selection: $newChType) {
                        Text("Canal de Texto").tag("text")
                        Text("Canal de Voz").tag("voice")
                        Text("Categoría").tag("category")
                    }
                    if newChType != "category" {
                        Picker("Categoría", selection: $newChCategoryId) {
                            Text("Sin categoría").tag("")
                            ForEach(store.categories) { cat in
                                Text(cat.name).tag(cat.id)
                            }
                        }
                    }
                    if newChType == "text" {
                        TextField("Tema / descripción (opcional)", text: $newChTopic)
                    }
                    Toggle("Canal Privado (oculto a @everyone)", isOn: $newChPrivate)

                    Button("Crear en Discord") {
                        let name = newChName.trimmingCharacters(in: .whitespacesAndNewlines)
                        let finalName = name.isEmpty ? "nuevo-canal" : name
                        showCreateChannel = false
                        Task {
                            await store.postAction("/api/mobile/channels/create", payload: [
                                "name": finalName,
                                "type": newChType,
                                "category_id": newChCategoryId,
                                "topic": newChTopic,
                                "private_hidden": newChPrivate
                            ], successMsg: "Canal '\(finalName)' creado")
                        }
                    }
                    .font(.headline)
                }
                .navigationTitle("Nuevo Canal / Categoría")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Cerrar") { showCreateChannel = false }
                    }
                }
            }
        }
        .sheet(item: $selectedChannel) { ch in
            channelDetailSheet(ch)
        }
    }

    private func categorySection(title: String, categoryObj: DiscordChannelItem?, items: [DiscordChannelItem]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.system(size: 11.5, weight: .heavy))
                    .foregroundColor(.secondary)
                Spacer()
                if let catObj = categoryObj {
                    Button(action: { openChannel(catObj) }) {
                        Image(systemName: "ellipsis.circle")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.horizontal, 4)

            if items.isEmpty {
                Text("Categoría vacía")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(cardCol)
                    .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(strokeCol, lineWidth: 1))
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { idx, ch in
                        Button(action: { openChannel(ch) }) {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(spacing: 11) {
                                    Image(systemName: iconFor(ch))
                                        .font(.system(size: 14.5))
                                        .foregroundColor(ch.locked ? Color(red: 0.92, green: 0.16, blue: 0.24) : (ch.hidden == true ? .orange : Color(red: 0.28, green: 0.60, blue: 1.0)))
                                        .frame(width: 22)

                                    VStack(alignment: .leading, spacing: 2) {
                                        HStack(spacing: 5) {
                                            Text(ch.name)
                                                .font(.system(size: 14, weight: .bold))
                                                .foregroundColor(textCol)
                                            if ch.hidden == true {
                                                Text("OCULTO")
                                                    .font(.system(size: 8.5, weight: .heavy))
                                                    .padding(.horizontal, 5)
                                                    .padding(.vertical, 1.5)
                                                    .background(Color.orange.opacity(0.22))
                                                    .foregroundColor(.orange)
                                                    .clipShape(Capsule())
                                            }
                                            if ch.locked {
                                                Text("CERRADO")
                                                    .font(.system(size: 8.5, weight: .heavy))
                                                    .padding(.horizontal, 5)
                                                    .padding(.vertical, 1.5)
                                                    .background(Color.red.opacity(0.22))
                                                    .foregroundColor(Color(red: 0.96, green: 0.35, blue: 0.40))
                                                    .clipShape(Capsule())
                                            }
                                        }
                                        if ch.slowmode > 0 || !ch.topic.isEmpty {
                                            Text("\(ch.slowmode > 0 ? "Slow \(ch.slowmode)s" : "")\(ch.slowmode > 0 && !ch.topic.isEmpty ? " • " : "")\(ch.topic)")
                                                .font(.system(size: 10.5))
                                                .foregroundColor(.secondary)
                                                .lineLimit(1)
                                        }
                                    }

                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 11.5))
                                        .foregroundColor(.secondary)
                                }

                                if let vms = ch.voice_members, !vms.isEmpty {
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 6) {
                                            ForEach(vms) { vm in
                                                HStack(spacing: 4) {
                                                    Circle().fill(vm.muted ? Color.red : Color.green).frame(width: 6, height: 6)
                                                    Text(vm.display_name)
                                                        .font(.system(size: 10.5, weight: .semibold))
                                                        .foregroundColor(textCol)
                                                }
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 3)
                                                .background(subBgCol)
                                                .clipShape(Capsule())
                                            }
                                        }
                                        .padding(.leading, 32)
                                    }
                                }
                            }
                            .padding(.horizontal, 13)
                            .padding(.vertical, 11)
                        }
                        .buttonStyle(.plain)

                        if idx < items.count - 1 {
                            Divider().background(strokeCol).padding(.leading, 46)
                        }
                    }
                }
                .background(cardCol)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(strokeCol, lineWidth: 1))
            }
        }
    }

    private func iconFor(_ ch: DiscordChannelItem) -> String {
        switch ch.type {
        case "voice": return "speaker.wave.2.fill"
        case "stage": return "mic.fill"
        case "news": return "megaphone.fill"
        case "forum": return "bubble.left.and.bubble.right.fill"
        case "category": return "folder.fill"
        default: return ch.locked ? "lock.fill" : "number"
        }
    }

    private func openChannel(_ ch: DiscordChannelItem) {
        editChName = ch.name
        editTopic = ch.topic
        editCategoryId = ch.category_id ?? ""
        editLocked = ch.locked
        editHidden = ch.hidden ?? false
        editNsfw = ch.nsfw ?? false
        editSlowmode = ch.slowmode
        modalTab = (ch.type == "text" || ch.type == "news") ? 0 : 1
        selectedChannel = ch
        if ch.type == "text" || ch.type == "news" {
            Task { await store.fetchMessages(channelId: ch.id) }
        }
    }

    private func channelDetailSheet(_ ch: DiscordChannelItem) -> some View {
        NavigationView {
            VStack(spacing: 0) {
                if ch.type == "text" || ch.type == "news" {
                    Picker("Vista", selection: $modalTab) {
                        Text("Chat en Vivo & Envíos").tag(0)
                        Text("Ajustes del Canal").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }

                if modalTab == 0 && (ch.type == "text" || ch.type == "news") {
                    Form {
                        Section(header: HStack {
                            Text("Mensajes Reales en #\(ch.name)")
                            Spacer()
                            Button("Refrescar") { Task { await store.fetchMessages(channelId: ch.id) } }
                                .font(.caption)
                        }) {
                            if store.loadingMessages {
                                HStack { Spacer(); ProgressView(); Spacer() }
                            } else if store.channelMessages.isEmpty {
                                Text("Sin mensajes recientes.")
                                    .foregroundColor(.secondary)
                            } else {
                                ForEach(store.channelMessages) { msg in
                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack {
                                            Text(msg.author)
                                                .font(.system(size: 13, weight: .bold))
                                                .foregroundColor(msg.bot ? .blue : .primary)
                                            if msg.pinned {
                                                Text("FIJADO")
                                                    .font(.system(size: 8.5, weight: .heavy))
                                                    .padding(.horizontal, 5)
                                                    .padding(.vertical, 1)
                                                    .background(Color.yellow.opacity(0.25))
                                                    .clipShape(Capsule())
                                            }
                                            Spacer()
                                            Text(msg.timestamp)
                                                .font(.system(size: 10))
                                                .foregroundColor(.secondary)
                                        }
                                        Text(msg.content)
                                            .font(.system(size: 12.5))
                                        HStack(spacing: 14) {
                                            Button(msg.pinned ? "Desfijar" : "Fijar") {
                                                Task {
                                                    let ok = await store.postAction("/api/mobile/messages/pin", payload: [
                                                        "channel_id": ch.id, "message_id": msg.id, "pin": !msg.pinned
                                                    ], successMsg: msg.pinned ? "Desfijado" : "Fijado", reload: false)
                                                    if ok { await store.fetchMessages(channelId: ch.id) }
                                                }
                                            }
                                            .font(.caption.bold())
                                            .foregroundColor(.orange)

                                            Button("Borrar") {
                                                Task {
                                                    let ok = await store.postAction("/api/mobile/messages/delete", payload: [
                                                        "channel_id": ch.id, "message_id": msg.id
                                                    ], successMsg: "Mensaje eliminado", reload: false)
                                                    if ok { await store.fetchMessages(channelId: ch.id) }
                                                }
                                            }
                                            .font(.caption.bold())
                                            .foregroundColor(.red)
                                        }
                                        .padding(.top, 2)
                                    }
                                    .padding(.vertical, 3)
                                }
                            }
                        }

                        Section(header: Text("Enviar Mensaje o Embed Real")) {
                            TextField("Título del Embed (vacío = texto normal)", text: $msgTitle)
                            TextField("Escribe el mensaje...", text: $msgBody)
                            if !msgTitle.trimmingCharacters(in: .whitespaces).isEmpty {
                                ColorPicker("Color del Embed", selection: $msgColor, supportsOpacity: false)
                            }
                            Toggle("Mencionar @everyone", isOn: $msgMentionAll)
                            Button("Enviar a #\(ch.name)") {
                                let b = msgBody.trimmingCharacters(in: .whitespacesAndNewlines)
                                guard !b.isEmpty else { return }
                                msgBody = ""
                                Task {
                                    let ok = await store.postAction("/api/mobile/messages/send", payload: [
                                        "channel_id": ch.id,
                                        "title": msgTitle,
                                        "content": b,
                                        "color": msgColor.toHexString(),
                                        "mention_everyone": msgMentionAll
                                    ], successMsg: "Enviado a #\(ch.name)", reload: false)
                                    if ok { await store.fetchMessages(channelId: ch.id) }
                                }
                            }
                            .font(.headline)
                        }

                        Section(header: Text("Limpieza Masiva (Purge)")) {
                            HStack(spacing: 10) {
                                ForEach([10, 25, 50, 100], id: \.self) { count in
                                    Button("\(count)") {
                                        Task {
                                            let ok = await store.postAction("/api/mobile/messages/purge", payload: [
                                                "channel_id": ch.id, "limit": count
                                            ], successMsg: "Limpiados \(count) mensajes", reload: false)
                                            if ok { await store.fetchMessages(channelId: ch.id) }
                                        }
                                    }
                                    .buttonStyle(.bordered)
                                }
                            }
                        }
                    }
                } else {
                    Form {
                        Section(header: Text("Configuración del Canal")) {
                            TextField("Nombre", text: $editChName)
                            if ch.type != "category" {
                                Picker("Categoría", selection: $editCategoryId) {
                                    Text("Sin categoría").tag("")
                                    ForEach(store.categories) { cat in
                                        Text(cat.name).tag(cat.id)
                                    }
                                }
                            }
                            if ch.type == "text" || ch.type == "news" {
                                TextField("Tema / Descripción", text: $editTopic)
                                Picker("Modo lento", selection: $editSlowmode) {
                                    Text("Sin slowmode").tag(0)
                                    Text("5 seg").tag(5)
                                    Text("15 seg").tag(15)
                                    Text("30 seg").tag(30)
                                    Text("1 min").tag(60)
                                    Text("5 min").tag(300)
                                }
                                Toggle("Canal NSFW (+18)", isOn: $editNsfw)
                            }
                            Toggle(ch.type == "voice" ? "Bloquear entrada (@everyone)" : "Bloquear escritura (@everyone)", isOn: $editLocked)
                            Toggle("Ocultar canal a @everyone", isOn: $editHidden)

                            Button("Guardar Cambios en Discord") {
                                selectedChannel = nil
                                Task {
                                    await store.postAction("/api/mobile/channels/edit", payload: [
                                        "channel_id": ch.id,
                                        "name": editChName,
                                        "category_id": editCategoryId,
                                        "topic": editTopic,
                                        "slowmode": editSlowmode,
                                        "locked": editLocked,
                                        "hidden": editHidden,
                                        "nsfw": editNsfw
                                    ], successMsg: "Canal actualizado")
                                }
                            }
                            .font(.headline)
                        }

                        Section {
                            Button("Eliminar Canal / Categoría", role: .destructive) {
                                selectedChannel = nil
                                Task {
                                    await store.postAction("/api/mobile/channels/delete", payload: [
                                        "channel_id": ch.id
                                    ], successMsg: "Canal eliminado")
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle(ch.type == "category" ? "📁 \(ch.name)" : "#\(ch.name)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") { selectedChannel = nil }
                }
            }
        }
    }
}
