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

    private var isDark: Bool { store.darkNeonTheme }
    private var bgCol: Color { isDark ? Color(red: 0.035, green: 0.039, blue: 0.055) : Color(red: 0.955, green: 0.957, blue: 0.969) }
    private var cardCol: Color { isDark ? Color(red: 0.075, green: 0.082, blue: 0.114) : Color.white }
    private var subBgCol: Color { isDark ? Color(red: 0.11, green: 0.12, blue: 0.165) : Color(red: 0.95, green: 0.96, blue: 0.98) }
    private var strokeCol: Color { isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.04) }
    private var textCol: Color { isDark ? .white : Color(red: 0.08, green: 0.08, blue: 0.10) }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                ZStack {
                    Text("ARCHIVOS .3105")
                        .font(.system(size: 17, weight: .heavy, design: .rounded))
                        .foregroundColor(textCol)

                    HStack {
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

                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 12) {
                        Image(systemName: "folder.fill.badge.gearshape")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 42, height: 42)
                            .background(
                                LinearGradient(
                                    colors: [Color(red: 0.22, green: 0.50, blue: 1.0), Color(red: 0.38, green: 0.24, blue: 0.96)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Ruta & Cargador .31 / .3105")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(textCol)
                            Text("\(store.activeFilesCount) de \(store.importedFiles.count) archivos activos")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                        }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Ruta destino en iPhone:")
                                .font(.system(size: 11.5, weight: .semibold))
                                .foregroundColor(.secondary)
                            Spacer()
                            Button(action: { editingRoute.toggle() }) {
                                Text(editingRoute ? "Listo" : "Cambiar ruta")
                                    .font(.system(size: 11.5, weight: .bold))
                                    .foregroundColor(Color(red: 0.35, green: 0.65, blue: 1.0))
                            }
                        }

                        if editingRoute {
                            TextField("/Documents/DenzelXit/3105/", text: $store.customRoutePath)
                                .font(.system(size: 12.5, weight: .medium, design: .monospaced))
                                .foregroundColor(textCol)
                                .padding(10)
                                .background(subBgCol)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        } else {
                            Text(store.customRoutePath)
                                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                                .foregroundColor(textCol)
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(subBgCol)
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
                                            .background(store.customRoutePath == preset ? Color(red: 0.92, green: 0.16, blue: 0.24) : subBgCol)
                                            .foregroundColor(store.customRoutePath == preset ? .white : textCol)
                                            .clipShape(Capsule())
                                    }
                                }
                            }
                        }
                    }

                    HStack(spacing: 10) {
                        Button(action: { store.showFileImporter = true }) {
                            HStack(spacing: 6) {
                                Image(systemName: "plus.circle.fill")
                                Text("Cargar Archivo (.3105)")
                            }
                            .font(.system(size: 13, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color(red: 0.92, green: 0.16, blue: 0.24))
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
                            .background(Color(red: 0.16, green: 0.80, blue: 0.44))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                }
                .padding(16)
                .background(cardCol)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(strokeCol, lineWidth: 1))

                HStack(spacing: 12) {
                    Image(systemName: "waveform.path.ecg")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(store.backgroundModeEnabled ? Color(red: 0.16, green: 0.82, blue: 0.45) : .secondary)
                        .frame(width: 38, height: 38)
                        .background(store.backgroundModeEnabled ? Color(red: 0.16, green: 0.82, blue: 0.45).opacity(0.16) : subBgCol)
                        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Ejecución en Background")
                            .font(.system(size: 14.5, weight: .bold))
                            .foregroundColor(textCol)
                        Text(store.backgroundModeEnabled ? "Activo al minimizar la app" : "Pausado al salir")
                            .font(.system(size: 11.5))
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Toggle("", isOn: $store.backgroundModeEnabled)
                        .labelsHidden()
                        .tint(Color(red: 0.16, green: 0.82, blue: 0.45))
                }
                .padding(14)
                .background(cardCol)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(strokeCol, lineWidth: 1))

                HStack {
                    Text("Archivos Cargados")
                        .font(.system(size: 16.5, weight: .bold))
                        .foregroundColor(textCol)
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
                                .foregroundColor(Color(red: 0.26, green: 0.58, blue: 1.0))
                                .frame(width: 38, height: 38)
                                .background(Color(red: 0.26, green: 0.58, blue: 1.0).opacity(0.15))
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                            VStack(alignment: .leading, spacing: 3) {
                                HStack(spacing: 6) {
                                    Text(file.fileName)
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(textCol)
                                        .lineLimit(1)
                                    Text(file.fileExtension)
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(textCol)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(subBgCol)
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
                                .background(file.isRunning ? Color(red: 0.16, green: 0.82, blue: 0.45).opacity(0.18) : Color(red: 0.92, green: 0.16, blue: 0.24))
                                .foregroundColor(file.isRunning ? Color(red: 0.16, green: 0.82, blue: 0.45) : .white)
                                .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 13)

                        if idx < store.importedFiles.count - 1 {
                            Divider().background(strokeCol).padding(.leading, 64)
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
    }
}
