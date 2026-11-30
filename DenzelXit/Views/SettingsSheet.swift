import SwiftUI

struct SettingsSheet: View {
    @EnvironmentObject private var store: DenzelStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Sesión Actual")) {
                    HStack {
                        Text("Usuario")
                        Spacer()
                        Text(store.loggedUsername)
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Tema Dark Neon")
                        Spacer()
                        Toggle("", isOn: $store.darkNeonTheme)
                            .labelsHidden()
                            .tint(Color(red: 0.92, green: 0.16, blue: 0.24))
                    }
                    HStack {
                        Text("Modo Background")
                        Spacer()
                        Toggle("", isOn: $store.backgroundModeEnabled)
                            .labelsHidden()
                            .tint(Color(red: 0.14, green: 0.70, blue: 0.37))
                    }
                    HStack {
                        Text("Ruta .31 / .3105")
                        Spacer()
                        Text(store.customRoutePath)
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                    HStack {
                        Text("Estado Licencia")
                        Spacer()
                        Text("Activa")
                            .foregroundColor(Color(red: 0.12, green: 0.65, blue: 0.34))
                            .fontWeight(.semibold)
                    }
                }

                Section(header: Text("DENZEL XIT • Información")) {
                    HStack {
                        Text("App")
                        Spacer()
                        Text("DENZEL XIT iOS")
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Versión")
                        Spacer()
                        Text(SystemInfo.appVersionLabel)
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Dispositivo")
                        Spacer()
                        Text(SystemInfo.deviceIdentifier)
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Sistema iOS")
                        Spacer()
                        Text(SystemInfo.iosVersionDisplay)
                            .foregroundColor(.secondary)
                    }
                }

                Section {
                    Button(action: {
                        store.runCleaner()
                    }) {
                        HStack {
                            Image(systemName: "sparkles")
                            Text("Limpiar caché de la app (\(store.cleanerStatus))")
                        }
                    }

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
            .navigationTitle("Ajustes DENZEL XIT")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Listo") { dismiss() }
                }
            }
        }
    }
}
