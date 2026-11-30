import SwiftUI

struct RolesView: View {
    @EnvironmentObject private var store: DenzelStore

    @State private var showCreateSheet: Bool = false
    @State private var editingRole: DiscordRoleItem?
    @State private var newName: String = ""
    @State private var newColor: String = "#EB293D"
    @State private var pickedColor: Color = Color(hex: "#EB293D")
    @State private var newHoist: Bool = true
    @State private var newMentionable: Bool = true
    @State private var perms: DiscordRolePerms = .empty

    private let colorPalette = ["#EB293D", "#2764F5", "#26D16E", "#F5A623", "#9B51E0", "#00D2FF", "#FF2EA6", "#FFFFFF"]

    private var isDark: Bool { store.darkNeonTheme }
    private var bgCol: Color { isDark ? Color(red: 0.035, green: 0.039, blue: 0.055) : Color(red: 0.955, green: 0.957, blue: 0.969) }
    private var cardCol: Color { isDark ? Color(red: 0.075, green: 0.082, blue: 0.114) : Color.white }
    private var strokeCol: Color { isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.05) }
    private var textCol: Color { isDark ? .white : Color(red: 0.08, green: 0.08, blue: 0.10) }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 15) {
                ZStack {
                    Text("ROLES & COLORES")
                        .font(.system(size: 16.5, weight: .heavy, design: .rounded))
                        .foregroundColor(textCol)

                    HStack {
                        Spacer()
                        Button(action: {
                            newName = ""
                            newColor = "#EB293D"
                            pickedColor = Color(hex: "#EB293D")
                            newHoist = true
                            newMentionable = true
                            perms = .empty
                            showCreateSheet = true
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
                    Text("\(store.roles.count) roles reales en Discord")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.secondary)
                    Spacer()
                    Button("Actualizar") { Task { await store.refreshOverview() } }
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(Color(red: 0.35, green: 0.65, blue: 1.0))
                }

                VStack(spacing: 0) {
                    if store.roles.isEmpty {
                        Text(store.isConnected ? "No hay roles." : "Conecta el bot en Inicio para ver y editar los roles reales.")
                            .font(.system(size: 13.5))
                            .foregroundColor(.secondary)
                            .padding(20)
                    } else {
                        ForEach(Array(store.roles.enumerated()), id: \.element.id) { idx, role in
                            HStack(spacing: 10) {
                                Button(action: {
                                    newName = role.name
                                    newColor = role.color
                                    pickedColor = Color(hex: role.color)
                                    newHoist = role.hoist
                                    newMentionable = role.mentionable
                                    perms = role.permissions ?? .empty
                                    editingRole = role
                                }) {
                                    HStack(spacing: 12) {
                                        RoundedRectangle(cornerRadius: 5)
                                            .fill(Color(hex: role.color))
                                            .frame(width: 16, height: 28)

                                        VStack(alignment: .leading, spacing: 2) {
                                            HStack(spacing: 6) {
                                                Text(role.name)
                                                    .font(.system(size: 14.5, weight: .bold))
                                                    .foregroundColor(Color(hex: role.color == "#8B90A0" ? (isDark ? "#FFFFFF" : "#141418") : role.color))
                                                if role.is_admin {
                                                    Text("ADMIN")
                                                        .font(.system(size: 9, weight: .heavy))
                                                        .foregroundColor(.white)
                                                        .padding(.horizontal, 6)
                                                        .padding(.vertical, 2)
                                                        .background(Color(red: 0.92, green: 0.16, blue: 0.24))
                                                        .clipShape(Capsule())
                                                }
                                            }
                                            Text("\(role.member_count) miembros • \(role.color) • Pos #\(role.position)")
                                                .font(.system(size: 11))
                                                .foregroundColor(.secondary)
                                        }
                                        Spacer()
                                    }
                                }
                                .buttonStyle(.plain)

                                if !role.managed {
                                    VStack(spacing: 4) {
                                        Button(action: {
                                            Task {
                                                await store.postAction("/api/mobile/roles/move", payload: ["role_id": role.id, "direction": "up"], successMsg: "Subió \(role.name)")
                                            }
                                        }) {
                                            Image(systemName: "chevron.up")
                                                .font(.system(size: 11, weight: .bold))
                                                .foregroundColor(.secondary)
                                        }
                                        Button(action: {
                                            Task {
                                                await store.postAction("/api/mobile/roles/move", payload: ["role_id": role.id, "direction": "down"], successMsg: "Bajó \(role.name)")
                                            }
                                        }) {
                                            Image(systemName: "chevron.down")
                                                .font(.system(size: 11, weight: .bold))
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    .padding(.horizontal, 6)
                                }
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 11)

                            if idx < store.roles.count - 1 {
                                Divider().background(strokeCol).padding(.leading, 40)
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
        .sheet(isPresented: $showCreateSheet) {
            roleEditorModal(title: "Crear Nuevo Rol", existing: nil)
        }
        .sheet(item: $editingRole) { role in
            roleEditorModal(title: "Editar Rol: \(role.name)", existing: role)
        }
    }

    private func roleEditorModal(title: String, existing: DiscordRoleItem?) -> some View {
        NavigationView {
            Form {
                Section(header: Text("Nombre & Color Real")) {
                    TextField("Nombre del rol", text: $newName)
                    ColorPicker("Color Personalizado", selection: $pickedColor, supportsOpacity: false)
                        .onChange(of: pickedColor) { c in
                            newColor = c.toHexString()
                        }
                    TextField("HEX (#RRGGBB)", text: $newColor)
                        .textInputAutocapitalization(.characters)
                        .font(.system(size: 13, design: .monospaced))
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(colorPalette, id: \.self) { hex in
                                Button(action: {
                                    newColor = hex
                                    pickedColor = Color(hex: hex)
                                }) {
                                    Circle()
                                        .fill(Color(hex: hex))
                                        .frame(width: 28, height: 28)
                                        .overlay(
                                            Circle().stroke(newColor.uppercased() == hex ? Color.blue : Color.gray.opacity(0.4), lineWidth: newColor.uppercased() == hex ? 3 : 1)
                                        )
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    Toggle("Mostrar por separado (Hoist)", isOn: $newHoist)
                    Toggle("Permitir mencionar (@rol)", isOn: $newMentionable)
                }

                Section(header: Text("Presets Rápidos")) {
                    HStack(spacing: 8) {
                        presetBtn("Miembro") {
                            perms = .empty
                        }
                        presetBtn("VIP") {
                            perms = .empty
                            perms.mention_everyone = false
                            perms.send_messages = true
                        }
                        presetBtn("Mod") {
                            perms.administrator = false
                            perms.kick_members = true
                            perms.ban_members = true
                            perms.moderate_members = true
                            perms.manage_messages = true
                            perms.manage_channels = true
                            perms.mute_members = true
                            perms.move_members = true
                        }
                        presetBtn("Admin") {
                            perms.administrator = true
                        }
                    }
                }

                Section(header: Text("Permisos Detallados de Discord")) {
                    Toggle("Administrador (Todo)", isOn: $perms.administrator)
                    Toggle("Gestionar Servidor", isOn: $perms.manage_guild)
                    Toggle("Gestionar Roles", isOn: $perms.manage_roles)
                    Toggle("Gestionar Canales", isOn: $perms.manage_channels)
                    Toggle("Expulsar (Kick)", isOn: $perms.kick_members)
                    Toggle("Banear Miembros", isOn: $perms.ban_members)
                    Toggle("Aislar / Timeout", isOn: $perms.moderate_members)
                    Toggle("Borrar / Gestionar Mensajes", isOn: $perms.manage_messages)
                    Toggle("Mencionar @everyone", isOn: $perms.mention_everyone)
                    Toggle("Silenciar / Ensordecer Voz", isOn: $perms.mute_members)
                    Toggle("Mover Miembros en Voz", isOn: $perms.move_members)
                    Toggle("Ver Canales", isOn: $perms.view_channel)
                    Toggle("Enviar Mensajes", isOn: $perms.send_messages)
                }

                Section {
                    Button(existing == nil ? "Crear Rol en Discord" : "Guardar Cambios en Discord") {
                        let nameVal = newName.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !nameVal.isEmpty else { return }
                        var payload: [String: Any] = [
                            "name": nameVal,
                            "color": newColor,
                            "hoist": newHoist,
                            "mentionable": newMentionable,
                            "permissions": perms.toDict()
                        ]
                        if let existing {
                            payload["role_id"] = existing.id
                            editingRole = nil
                            Task { await store.postAction("/api/mobile/roles/edit", payload: payload, successMsg: "Rol '\(nameVal)' guardado") }
                        } else {
                            showCreateSheet = false
                            Task { await store.postAction("/api/mobile/roles/create", payload: payload, successMsg: "Rol '\(nameVal)' creado") }
                        }
                    }
                    .foregroundColor(.blue)
                    .font(.headline)

                    if let existing, !existing.managed {
                        Button("Eliminar Rol Permanentemente", role: .destructive) {
                            editingRole = nil
                            Task {
                                await store.postAction("/api/mobile/roles/delete", payload: ["role_id": existing.id], successMsg: "Rol eliminado")
                            }
                        }
                    }
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") {
                        showCreateSheet = false
                        editingRole = nil
                    }
                }
            }
        }
    }

    private func presetBtn(_ label: String, action: @escaping () -> Void) -> some View {
        Button(label, action: action)
            .font(.system(size: 12, weight: .bold))
            .buttonStyle(.bordered)
    }
}
