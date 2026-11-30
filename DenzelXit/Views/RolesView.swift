import SwiftUI

struct RolesView: View {
    @EnvironmentObject private var store: DenzelStore

    @State private var showCreateSheet: Bool = false
    @State private var editingRole: DiscordRoleItem?
    @State private var newName: String = ""
    @State private var newColor: String = "#EB293D"
    @State private var newPreset: String = "member"
    @State private var newHoist: Bool = true
    @State private var newMentionable: Bool = true

    private let colorPalette = ["#EB293D", "#2764F5", "#26D16E", "#F5A623", "#9B51E0", "#00D2FF", "#FFFFFF"]

    private var isDark: Bool { store.darkNeonTheme }
    private var bgCol: Color { isDark ? Color(red: 0.035, green: 0.039, blue: 0.055) : Color(red: 0.955, green: 0.957, blue: 0.969) }
    private var cardCol: Color { isDark ? Color(red: 0.075, green: 0.082, blue: 0.114) : Color.white }
    private var subBgCol: Color { isDark ? Color(red: 0.12, green: 0.13, blue: 0.18) : Color(red: 0.94, green: 0.95, blue: 0.97) }
    private var strokeCol: Color { isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.05) }
    private var textCol: Color { isDark ? .white : Color(red: 0.08, green: 0.08, blue: 0.10) }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                ZStack {
                    Text("ROLES DEL SERVIDOR")
                        .font(.system(size: 16.5, weight: .heavy, design: .rounded))
                        .foregroundColor(textCol)

                    HStack {
                        Spacer()
                        Button(action: {
                            newName = ""
                            newColor = "#EB293D"
                            newPreset = "member"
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
                    Text("\(store.roles.count) roles configurados")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(.secondary)
                    Spacer()
                    Button("Actualizar") { Task { await store.refreshOverview() } }
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(Color(red: 0.35, green: 0.65, blue: 1.0))
                }

                VStack(spacing: 0) {
                    if store.roles.isEmpty {
                        Text(store.isConnected ? "No hay roles personalizados." : "Conecta el bot en Inicio para ver y modificar los roles.")
                            .font(.system(size: 13.5))
                            .foregroundColor(.secondary)
                            .padding(20)
                    } else {
                        ForEach(Array(store.roles.enumerated()), id: \.element.id) { idx, role in
                            Button(action: {
                                newName = role.name
                                newColor = role.color
                                newHoist = role.hoist
                                newMentionable = role.mentionable
                                newPreset = role.is_admin ? "admin" : ""
                                editingRole = role
                            }) {
                                HStack(spacing: 12) {
                                    Circle()
                                        .fill(Color(hex: role.color))
                                        .frame(width: 14, height: 14)

                                    VStack(alignment: .leading, spacing: 2) {
                                        HStack(spacing: 6) {
                                            Text(role.name)
                                                .font(.system(size: 14.5, weight: .bold))
                                                .foregroundColor(textCol)
                                            if role.is_admin {
                                                Text("ADMIN")
                                                    .font(.system(size: 9.5, weight: .heavy))
                                                    .foregroundColor(.white)
                                                    .padding(.horizontal, 6)
                                                    .padding(.vertical, 2)
                                                    .background(Color(red: 0.92, green: 0.16, blue: 0.24))
                                                    .clipShape(Capsule())
                                            }
                                        }
                                        Text("\(role.member_count) miembros • \(role.color)")
                                            .font(.system(size: 11.5))
                                            .foregroundColor(.secondary)
                                    }

                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(.secondary)
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 13)
                            }
                            .buttonStyle(.plain)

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
                Section(header: Text("Datos del Rol")) {
                    TextField("Nombre del rol", text: $newName)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(colorPalette, id: \.self) { hex in
                                Button(action: { newColor = hex }) {
                                    Circle()
                                        .fill(Color(hex: hex))
                                        .frame(width: 28, height: 28)
                                        .overlay(
                                            Circle().stroke(newColor == hex ? Color.blue : Color.gray.opacity(0.4), lineWidth: newColor == hex ? 3 : 1)
                                        )
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    Toggle("Mostrar separado (Hoist)", isOn: $newHoist)
                    Toggle("Mencionable", isOn: $newMentionable)
                }

                Section(header: Text("Permisos Rápidos")) {
                    Picker("Nivel de Permisos", selection: $newPreset) {
                        if existing != nil { Text("Mantener actuales").tag("") }
                        Text("Miembro Normal").tag("member")
                        Text("VIP / Cliente").tag("vip")
                        Text("Moderador / Staff").tag("mod")
                        Text("Administrador").tag("admin")
                    }
                }

                Section {
                    Button(existing == nil ? "Crear Rol en Discord" : "Guardar Cambios") {
                        let nameCopy = newName.isEmpty ? "Nuevo Rol" : newName
                        if let ex = existing {
                            editingRole = nil
                            var payload: [String: Any] = [
                                "role_id": ex.id,
                                "name": nameCopy,
                                "color": newColor,
                                "hoist": newHoist,
                                "mentionable": newMentionable
                            ]
                            if !newPreset.isEmpty { payload["preset"] = newPreset }
                            Task {
                                await store.postAction("/api/mobile/roles/edit", payload: payload, successMsg: "Rol '\(nameCopy)' actualizado")
                            }
                        } else {
                            showCreateSheet = false
                            Task {
                                await store.postAction("/api/mobile/roles/create", payload: [
                                    "name": nameCopy,
                                    "color": newColor,
                                    "hoist": newHoist,
                                    "mentionable": newMentionable,
                                    "preset": newPreset.isEmpty ? "member" : newPreset
                                ], successMsg: "Rol '\(nameCopy)' creado")
                            }
                        }
                    }
                    .font(.headline)

                    if let ex = existing {
                        Button("Eliminar Rol", role: .destructive) {
                            editingRole = nil
                            Task {
                                await store.postAction("/api/mobile/roles/delete", payload: ["role_id": ex.id], successMsg: "Rol eliminado")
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
}
