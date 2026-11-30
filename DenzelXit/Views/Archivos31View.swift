import SwiftUI
import UniformTypeIdentifiers

struct Archivos31View: View {
    @EnvironmentObject private var store: DenzelStore
    @State private var editingRoute: Bool = false

    private let routePresets = [
        "/Documents/DenzelXit/3105/",
        "/var/mobile/Media/Downloads/31/",
        "/iCloudDrive/DENZEL_XIT/3105/"
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                // Header
                ZStack {
                    Text("ARCHIVOS .3105")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color(red: 0.08, green: 0.08, blue: 0.10))

                    HStack {
                        Spacer()
                        Button(action: { store.showSettingsSheet = true }) {
                            Image(systemName: "gearshape")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(Color(red: 0.12, green: 0.12, blue: 0.15))
                                .frame(width: 38, height: 38)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 2)
                        }
                    }
                }
                .padding(.top, 4)

                // Route & Picker Hero Card
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        HStack(spacing: 10) {
                            Image(systemName: "folder.fill.badge.gearshape")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 40, height: 40)
                                .background(
                                    LinearGradient(
                                        colors: [Color(red: 0.16, green: 0.42, blue: 0.96), Color(red: 0.34, green: 0.24, blue: 0.92)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Ruta & Cargador .31 / .3105")
                                    .font(.system(size: 16, weight: .bold))
                                Text("\(store.activeFilesCount) de \(store.importedFiles.count) archivos activos")
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                            }
                        }
                        Spacer()
                    }

                    // Active Route Box
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Ruta destino en iPhone:")
                                .font(.system(size: 11.5, weight: .semibold))
                                .foregroundColor(.secondary)
                            Spacer()
                            Button(action: { editingRoute.toggle() }) {
                                Text(editingRoute ? "Listo" : "Cambiar ruta")
                                    .font(.system(size: 11.5, weight: .bold))
                                    .foregroundColor(Color(red: 0.18, green: 0.44, blue: 0.96))
                            }
                        }

                        if editingRoute {
                            TextField("/Documents/DenzelXit/3105/", text: $store.customRoutePath)
                                .font(.system(size: 12.5, weight: .medium, design: .monospaced))
                                .padding(10)
                                .background(Color(red: 0.95, green: 0.96, blue: 0.98))
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        } else {
                            Text(store.customRoutePath)
                                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                                .foregroundColor(Color(red: 0.12, green: 0.14, blue: 0.20))
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(red: 0.95, green: 0.96, blue: 0.98))
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(routePresets, id: \.self) { preset in
                                    Button(action: { store.customRoutePath = preset }) {
                                        Text(preset.replacingOccurrences(of: "/Documents/DenzelXit", with: "Documents"))
                                            .font(.system(size: 10.5, weight: .semibold))
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 5)
                                            .background(store.customRoutePath == preset ? Color.black : Color(red: 0.93, green: 0.94, blue: 0.96))
                                            .foregroundColor(store.customRoutePath == preset ? .white : .primary)
                                            .clipShape(Capsule())
                                    }
                                }
                            }
                        }
                    }

                    // Action Buttons
                    HStack(spacing: 10) {
                        Button(action: { store.showFileImporter = true }) {
                            HStack(spacing: 6) {
                                Image(systemName: "plus.circle.fill")
                                Text("Cargar Archivo (.31 / .3105)")
                            }
                            .font(.system(size: 13, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color(red: 0.10, green: 0.10, blue: 0.13))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }

                        Button(action: { store.startAllFiles() }) {
                            HStack(spacing: 5) {
                                Image(systemName: "play.fill")
                                Text("Iniciar")
                            }
                            .font(.system(size: 13, weight: .bold))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color(red: 0.14, green: 0.70, blue: 0.37))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                }
                .padding(16)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .shadow(color: Color.black.opacity(0.035), radius: 10, x: 0, y: 4)

                // Background Status Card
                HStack(spacing: 12) {
                    Image(systemName: "waveform.path.ecg")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(store.backgroundModeEnabled ? Color(red: 0.14, green: 0.70, blue: 0.37) : .secondary)
                        .frame(width: 38, height: 38)
                        .background(store.backgroundModeEnabled ? Color(red: 0.90, green: 0.98, blue: 0.93) : Color(red: 0.94, green: 0.94, blue: 0.96))
                        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Ejecución en Background")
                            .font(.system(size: 14.5, weight: .bold))
                        Text(store.backgroundModeEnabled ? "Activo al minimizar la app" : "Pausado al salir")
                            .font(.system(size: 11.5))
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Toggle("", isOn: $store.backgroundModeEnabled)
                        .labelsHidden()
                        .tint(Color(red: 0.14, green: 0.70, blue: 0.37))
                }
                .padding(14)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)

                // Loaded Files List
                HStack {
                    Text("Archivos Cargados")
                        .font(.system(size: 17, weight: .bold))
                    Spacer()
                    Button(action: { store.stopAllFiles() }) {
                        Text("Detener todos")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.secondary)
                    }
                }

                VStack(spacing: 0) {
                    ForEach(Array(store.importedFiles.enumerated()), id: \.element.id) { idx, file in
                        HStack(spacing: 12) {
                            Image(systemName: "doc.fill")
                                .font(.system(size: 18))
                                .foregroundColor(Color(red: 0.25, green: 0.48, blue: 0.98))
                                .frame(width: 38, height: 38)
                                .background(Color(red: 0.92, green: 0.95, blue: 1.0))
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                            VStack(alignment: .leading, spacing: 3) {
                                HStack(spacing: 6) {
                                    Text(file.fileName)
                                        .font(.system(size: 14, weight: .bold))
                                        .lineLimit(1)
                                    Text(file.fileExtension)
                                        .font(.system(size: 10, weight: .bold))
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.black.opacity(0.06))
                                        .clipShape(Capsule())
                                }
                                Text("\(file.sizeText) • \(file.routePath)")
                                    .font(.system(size: 11))
                                    .foregroundColor(.secondary)
                                    .lineLimit(1)
                            }

                            Spacer()

                            Button(action: { store.toggleFileRunning(id: file.id) }) {
                                HStack(spacing: 4) {
                                    Image(systemName: file.isRunning ? "stop.fill" : "play.fill")
                                        .font(.system(size: 10))
                                    Text(file.isRunning ? "Activo" : "Iniciar")
                                        .font(.system(size: 11.5, weight: .bold))
                                }
                                .padding(.horizontal, 11)
                                .padding(.vertical, 6)
                                .background(file.isRunning ? Color(red: 0.90, green: 0.98, blue: 0.93) : Color(red: 0.11, green: 0.11, blue: 0.14))
                                .foregroundColor(file.isRunning ? Color(red: 0.12, green: 0.58, blue: 0.31) : .white)
                                .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 13)

                        if idx < store.importedFiles.count - 1 {
                            Divider().padding(.leading, 64)
                        }
                    }
                }
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)

                Spacer(minLength: 96)
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
        }
        .background(Color(red: 0.955, green: 0.957, blue: 0.969).ignoresSafeArea())
    }
}
