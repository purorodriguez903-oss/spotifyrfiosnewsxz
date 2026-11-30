import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: DenzelStore
    @State private var showProtectionSheet: Bool = false

    private let gridColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private var isDark: Bool { store.darkNeonTheme }
    private var bgCol: Color { isDark ? Color(red: 0.035, green: 0.039, blue: 0.055) : Color(red: 0.955, green: 0.957, blue: 0.969) }
    private var cardCol: Color { isDark ? Color(red: 0.075, green: 0.082, blue: 0.114) : Color.white }
    private var strokeCol: Color { isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.04) }
    private var textCol: Color { isDark ? .white : Color(red: 0.08, green: 0.08, blue: 0.10) }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 17) {
                // Header
                ZStack {
                    Text("DENZEL XIT")
                        .font(.system(size: 17, weight: .heavy, design: .rounded))
                        .foregroundColor(textCol)

                    HStack {
                        Button(action: {
                            store.backgroundModeEnabled.toggle()
                            store.showBanner(store.backgroundModeEnabled ? "Modo Background Activado" : "Modo Background Pausado")
                        }) {
                            HStack(spacing: 5) {
                                Circle()
                                    .fill(store.backgroundModeEnabled ? Color(red: 0.16, green: 0.82, blue: 0.45) : .gray)
                                    .frame(width: 6.5, height: 6.5)
                                Text("BG")
                                    .font(.system(size: 11, weight: .bold))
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

                // Hero Card (Neon Crimson + Obsidian)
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
                            Text("DENZEL XIT")
                                .font(.system(size: 18, weight: .heavy))
                                .foregroundColor(textCol)
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 13))
                                .foregroundColor(Color(red: 0.92, green: 0.16, blue: 0.24))
                        }
                        Text("iOS Panel • v1.2 Neon Edition")
                            .font(.system(size: 12.2, weight: .medium))
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    HStack(spacing: 5) {
                        Circle()
                            .fill(Color(red: 0.16, green: 0.82, blue: 0.45))
                            .frame(width: 7, height: 7)
                        Text("Activo")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(Color(red: 0.16, green: 0.82, blue: 0.45))
                    }
                    .padding(.horizontal, 11)
                    .padding(.vertical, 6)
                    .background(Color(red: 0.16, green: 0.82, blue: 0.45).opacity(0.14))
                    .clipShape(Capsule())
                }
                .padding(16)
                .background(
                    LinearGradient(
                        colors: isDark
                            ? [Color(red: 0.12, green: 0.08, blue: 0.12), Color(red: 0.075, green: 0.085, blue: 0.12)]
                            : [Color.white, Color.white],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(Color(red: 0.92, green: 0.16, blue: 0.24).opacity(isDark ? 0.34 : 0.12), lineWidth: 1)
                )

                // Estado del sistema
                Text("Estado del sistema")
                    .font(.system(size: 16.5, weight: .bold))
                    .foregroundColor(textCol)

                VStack(spacing: 0) {
                    systemRow(icon: "cpu.fill", label: "iOS", value: SystemInfo.iosVersionDisplay, valueColor: Color(red: 0.16, green: 0.82, blue: 0.45))
                    Divider().background(strokeCol).padding(.leading, 50)
                    systemRow(icon: "iphone", label: "Dispositivo", value: SystemInfo.deviceIdentifier, valueColor: textCol)
                    Divider().background(strokeCol).padding(.leading, 50)
                    HStack(spacing: 12) {
                        Image(systemName: "waveform.path.ecg")
                            .font(.system(size: 15))
                            .foregroundColor(Color(red: 0.25, green: 0.58, blue: 0.98))
                            .frame(width: 22)
                        Text("Background")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(textCol)
                        Spacer()
                        Toggle("", isOn: $store.backgroundModeEnabled)
                            .labelsHidden()
                            .tint(Color(red: 0.16, green: 0.82, blue: 0.45))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
                .background(cardCol)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(strokeCol, lineWidth: 1))

                // 2x2 Panel Grid
                Text("Módulos del Panel")
                    .font(.system(size: 16.5, weight: .bold))
                    .foregroundColor(textCol)

                LazyVGrid(columns: gridColumns, spacing: 12) {
                    Button(action: { store.selectedTab = 2 }) {
                        featureCard(
                            icon: "flame.fill",
                            iconColor: Color(red: 0.98, green: 0.36, blue: 0.28),
                            iconBg: Color(red: 0.98, green: 0.36, blue: 0.28).opacity(0.16),
                            title: "Funciones FF",
                            subtitle: "\(store.activeFeaturesCount) activas",
                            badgeText: "Hot",
                            badgeColor: Color(red: 0.92, green: 0.16, blue: 0.24)
                        )
                    }
                    .buttonStyle(.plain)

                    Button(action: { store.selectedTab = 1 }) {
                        featureCard(
                            icon: "doc.badge.gearshape.fill",
                            iconColor: Color(red: 0.26, green: 0.58, blue: 1.0),
                            iconBg: Color(red: 0.26, green: 0.58, blue: 1.0).opacity(0.16),
                            title: "Archivos .3105",
                            subtitle: "\(store.activeFilesCount) iniciados",
                            badgeText: "Ruta",
                            badgeColor: Color(red: 0.20, green: 0.48, blue: 0.96)
                        )
                    }
                    .buttonStyle(.plain)

                    Button(action: { showProtectionSheet = true }) {
                        featureCard(
                            icon: "checkmark.shield.fill",
                            iconColor: Color(red: 0.16, green: 0.82, blue: 0.45),
                            iconBg: Color(red: 0.16, green: 0.82, blue: 0.45).opacity(0.16),
                            title: "Protección",
                            subtitle: "Licencia activa",
                            badgeText: nil,
                            badgeColor: .clear
                        )
                    }
                    .buttonStyle(.plain)

                    Button(action: { store.runCleaner() }) {
                        featureCard(
                            icon: "sparkles",
                            iconColor: Color(red: 0.78, green: 0.44, blue: 1.0),
                            iconBg: Color(red: 0.78, green: 0.44, blue: 1.0).opacity(0.16),
                            title: "Cleaner",
                            subtitle: store.cleanerStatus,
                            subtitleColor: store.isCleaned ? Color(red: 0.16, green: 0.82, blue: 0.45) : .secondary,
                            badgeText: nil,
                            badgeColor: .clear
                        )
                    }
                    .buttonStyle(.plain)
                }

                // Ruta rápida (.31 / .3105)
                HStack {
                    Text("Ruta rápida (.31 / .3105)")
                        .font(.system(size: 16.5, weight: .bold))
                        .foregroundColor(textCol)
                    Spacer()
                    Button(action: { store.selectedTab = 1 }) {
                        Text("Abrir gestor")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color(red: 0.35, green: 0.65, blue: 1.0))
                    }
                }

                VStack(spacing: 12) {
                    HStack(spacing: 10) {
                        Image(systemName: "folder.fill")
                            .foregroundColor(Color(red: 0.26, green: 0.58, blue: 1.0))
                        Text(store.customRoutePath)
                            .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                        Spacer()
                        Button(action: { store.showFileImporter = true }) {
                            Text("+ Cargar")
                                .font(.system(size: 11.5, weight: .bold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Color(red: 0.92, green: 0.16, blue: 0.24))
                                .foregroundColor(.white)
                                .clipShape(Capsule())
                        }
                    }

                    if let first = store.importedFiles.first {
                        Divider().background(strokeCol)
                        HStack(spacing: 10) {
                            Image(systemName: "doc.fill")
                                .foregroundColor(Color(red: 0.26, green: 0.58, blue: 1.0))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(first.fileName)
                                    .font(.system(size: 13.5, weight: .bold))
                                    .foregroundColor(textCol)
                                Text("\(first.sizeText) • \(first.isRunning ? "En ejecución" : "Listo para iniciar")")
                                    .font(.system(size: 11))
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Button(action: { store.toggleFileRunning(id: first.id) }) {
                                Text(first.isRunning ? "Activo" : "Iniciar")
                                    .font(.system(size: 12, weight: .bold))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(first.isRunning ? Color(red: 0.16, green: 0.82, blue: 0.45).opacity(0.18) : Color(red: 0.92, green: 0.16, blue: 0.24))
                                    .foregroundColor(first.isRunning ? Color(red: 0.16, green: 0.82, blue: 0.45) : .white)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
                .padding(14)
                .background(cardCol)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(strokeCol, lineWidth: 1))

                // Funciones instaladas
                HStack {
                    Text("Funciones instaladas")
                        .font(.system(size: 16.5, weight: .bold))
                        .foregroundColor(textCol)
                    Spacer()
                    Button(action: { store.selectedTab = 2 }) {
                        Text("Ver todas")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color(red: 0.35, green: 0.65, blue: 1.0))
                    }
                }

                VStack(spacing: 0) {
                    ForEach(Array(store.installedPreviewFeatures.enumerated()), id: \.element.id) { idx, item in
                        Button(action: { store.toggleFeature(id: item.id) }) {
                            HStack(spacing: 12) {
                                Image(systemName: item.iconName)
                                    .font(.system(size: 15))
                                    .foregroundColor(item.isEnabled ? Color(red: 0.92, green: 0.16, blue: 0.24) : .secondary)
                                    .frame(width: 22)

                                Text(item.title)
                                    .font(.system(size: 14.5, weight: .semibold))
                                    .foregroundColor(textCol)

                                Spacer()

                                HStack(spacing: 5) {
                                    Circle()
                                        .fill(item.isEnabled ? Color(red: 0.16, green: 0.82, blue: 0.45) : Color.gray.opacity(0.6))
                                        .frame(width: 6, height: 6)
                                    Text(item.isEnabled ? "ON" : "OFF")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(item.isEnabled ? Color(red: 0.16, green: 0.82, blue: 0.45) : .secondary)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                        }
                        .buttonStyle(.plain)

                        if idx < store.installedPreviewFeatures.count - 1 {
                            Divider().background(strokeCol).padding(.leading, 50)
                        }
                    }
                }
                .background(cardCol)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(strokeCol, lineWidth: 1))

                Spacer(minLength: 98)
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
        }
        .background(bgCol.ignoresSafeArea())
        .alert("Protección DENZEL XIT", isPresented: $showProtectionSheet) {
            Button("Cerrar", role: .cancel) {}
        } message: {
            Text("Licencia activa para '\(store.loggedUsername)'. Dispositivo \(SystemInfo.deviceIdentifier) (iOS \(SystemInfo.iosVersionDisplay)).")
        }
    }

    private func systemRow(icon: String, label: String, value: String, valueColor: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15))
                .foregroundColor(.secondary)
                .frame(width: 22)
            Text(label)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(textCol)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(valueColor)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    @ViewBuilder
    private func featureCard(
        icon: String,
        iconColor: Color,
        iconBg: Color,
        title: String,
        subtitle: String,
        subtitleColor: Color = .secondary,
        badgeText: String?,
        badgeColor: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(iconColor)
                    .frame(width: 36, height: 36)
                    .background(iconBg)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                Spacer()

                if let badge = badgeText {
                    Text(badge)
                        .font(.system(size: 10.5, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(badgeColor)
                        .clipShape(Capsule())
                }
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(textCol)
                Text(subtitle)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(subtitleColor)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(cardCol)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(strokeCol, lineWidth: 1))
    }
}
