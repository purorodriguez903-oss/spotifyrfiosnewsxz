import SwiftUI

struct SettingsSheet: View {
    @EnvironmentObject private var store: DenzelStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Conexión Bot de Discord")) {
                    TextField("URL del Bot (Railway / Host)", text: $store.botBaseUrl)
                        .textInputAutocapitalization(.never)
                        .disableAutocorrection(true)
                        .font(.system(size: 13, design: .monospaced))
                    TextField("Clave API (X-Panel-Secret)", text: $store.botSecret)
                        .textInputAutocapitalization(.never)
                        .disableAutocorrection(true)
                        .font(.system(size: 13, design: .monospaced))
                    Button("Probar y Sincronizar") {
                        Task { await store.refreshOverview() }
                    }
                }

                Section(header: Text("Apariencia & Sesión")) {
                    Toggle("Tema Dark Neon", isOn: $store.darkNeonTheme)
                    HStack {
                        Text("Usuario")
                        Spacer()
                        Text(store.loggedUsername).foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Bot Conectado")
                        Spacer()
                        Text(store.isConnected ? store.botName : "Desconectado")
                            .foregroundColor(store.isConnected ? .green : .red)
                    }
                }

                Section {
                    Button(role: .destructive, action: {
                        dismiss()
                        store.logout()
                    }) {
                        HStack {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                            Text("Cerrar sesión")
                        }
                    }
                }
            }
            .navigationTitle("Ajustes DENZEL BOT")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Listo") { dismiss() }
                }
            }
        }
    }
}
