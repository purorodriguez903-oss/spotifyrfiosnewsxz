import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: DenzelStore
    @State private var showMaxSoonAlert: Bool = false
    @State private var showProtectionSheet: Bool = false

    private let gridColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 17) {
                // Top Header Bar ("DENZEL XIT" centered + Gear button on right)
                ZStack {
                    Text("DENZEL XIT")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color(red: 0.08, green: 0.08, blue: 0.10))

                    HStack {
                        // Left Background Badge Pill
                        Button(action: {
                            store.backgroundModeEnabled.toggle()
                            store.showBanner(store.backgroundModeEnabled ? "Modo Background Activado" : "Modo Background Pausado")
                        }) {
                            HStack(spacing: 4) {
                                Circle()
                                    .fill(store.backgroundModeEnabled ? Color(red: 0.15, green: 0.72, blue: 0.39) : .gray)
                                    .frame(width: 6, height: 6)
                                Text("BG")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(Color(red: 0.15, green: 0.16, blue: 0.20))
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.white)
                            .clipShape(Capsule())
                            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                        }

                        Spacer()

                        Button(action: { store.showSettingsSheet = true }) {
                            Image(systemName: "gearshape.fill")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(red: 0.12, green: 0.12, blue: 0.15))
                                .frame(width: 38, height: 38)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 2)
                        }
                    }
                }
                .padding(.top, 4)

                // Hero Card
                HStack(spacing: 14) {
                    Image("DenzelLogo")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 52, height: 52)
                        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                .stroke(Color(red: 0.85, green: 0.16, blue: 0.20).opacity(0.28), lineWidth: 1.2)
                        )

                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 5) {
                            Text("DENZEL XIT")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(Color(red: 0.08, green: 0.08, blue: 0.10))
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 13))
                                .foregroundColor(Color(red: 0.85, green: 0.16, blue: 0.20))
                        }
                        Text("CH3ATS • Free Fire iOS")
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    HStack(spacing: 5) {
                        Circle()
                            .fill(Color(red: 0.15, green: 0.72, blue: 0.39))
                            .frame(width: 7, height: 7)
                        Text("Activo")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(Color(red: 0.12, green: 0.58, blue: 0.31))
                    }
                    .padding(.horizontal, 11)
                    .padding(.vertical, 6)
                    .background(Color(red: 0.90, green: 0.98, blue: 0.93))
                    .clipShape(Capsule())
                }
                .padding(16)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .shadow(color: Color.black.opacity(0.035), radius: 10, x: 0, y: 4)

                // Estado del sistema
                Text("Estado del sistema")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(Color(red: 0.08, green: 0.08, blue: 0.10))

                VStack(spacing: 0) {
                    systemRow(icon: "gearshape.fill", label: "iOS", value: SystemInfo.iosVersionDisplay, valueColor: Color(red: 0.15, green: 0.72, blue: 0.39))
                    Divider().padding(.leading, 50)
                    systemRow(icon: "iphone", label: "Dispositivo", value: SystemInfo.deviceIdentifier, valueColor: Color(red: 0.12, green: 0.12, blue: 0.15))
                    Divider().padding(.leading, 50)
                    HStack(spacing: 12) {
                        Image(systemName: "waveform.path.ecg")
                            .font(.system(size: 15))
                            .foregroundColor(Color(red: 0.55, green: 0.56, blue: 0.60))
                            .frame(width: 22)
                        Text("Background")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(Color(red: 0.15, green: 0.15, blue: 0.18))
                        Spacer()
                        Toggle("", isOn: $store.backgroundModeEnabled)
                            .labelsHidden()
                            .tint(Color(red: 0.15, green: 0.72, blue: 0.39))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)

                // Features Grid (2x2)
                Text("Features")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(Color(red: 0.08, green: 0.08, blue: 0.10))

                LazyVGrid(columns: gridColumns, spacing: 12) {
                    Button(action: { store.selectedTab = 2 }) {
                        featureCard(
                            icon: "flame.fill",
                            iconColor: Color(red: 0.96, green: 0.49, blue: 0.14),
                            iconBg: Color(red: 1.0, green: 0.94, blue: 0.89),
                            title: "Funciones FF",
                            subtitle: "\(store.activeFeaturesCount) activas",
                            badgeText: nil
                        )
                    }
                    .buttonStyle(.plain)

                    Button(action: { store.selectedTab = 1 }) {
                        featureCard(
                            icon: "doc.badge.gearshape.fill",
                            iconColor: Color(red: 0.20, green: 0.48, blue: 0.96),
                            iconBg: Color(red: 0.90, green: 0.95, blue: 1.0),
                            title: "Archivos .3105",
                            subtitle: "\(store.activeFilesCount) iniciados",
                            badgeText: "Ruta"
                        )
                    }
                    .buttonStyle(.plain)

                    Button(action: { showProtectionSheet = true }) {
                        featureCard(
                            icon: "checkmark.shield.fill",
                            iconColor: Color(red: 0.14, green: 0.15, blue: 0.18),
                            iconBg: Color(red: 0.92, green: 0.93, blue: 0.95),
                            title: "Protección",
                            subtitle: "Licencia activa",
                            badgeText: nil
                        )
                    }
                    .buttonStyle(.plain)

                    Button(action: { store.runCleaner() }) {
                        featureCard(
                            icon: "sparkles",
                            iconColor: Color(red: 0.82, green: 0.36, blue: 0.88),
                            iconBg: Color(red: 0.98, green: 0.91, blue: 0.99),
                            title: "Cleaner",
                            subtitle: store.cleanerStatus,
                            subtitleColor: store.isCleaned ? Color(red: 0.14, green: 0.68, blue: 0.36) : .secondary,
                            badgeText: nil
                        )
                    }
                    .buttonStyle(.plain)
                }

                // Quick Launch .3105 Card right on Inicio
                HStack {
                    Text("Ruta rápida (.31 / .3105)")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color(red: 0.08, green: 0.08, blue: 0.10))
                    Spacer()
                    Button(action: { store.selectedTab = 1 }) {
                        Text("Abrir gestor")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color(red: 0.20, green: 0.45, blue: 0.95))
                    }
                }

                VStack(spacing: 12) {
                    HStack(spacing: 10) {
                        Image(systemName: "folder.fill")
                            .foregroundColor(Color(red: 0.20, green: 0.48, blue: 0.96))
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
                                .background(Color.black)
                                .foregroundColor(.white)
                                .clipShape(Capsule())
                        }
                    }

                    if let first = store.importedFiles.first {
                        Divider()
                        HStack(spacing: 10) {
                            Image(systemName: "doc.fill")
                                .foregroundColor(Color(red: 0.20, green: 0.48, blue: 0.96))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(first.fileName)
                                    .font(.system(size: 13.5, weight: .bold))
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
                                    .background(first.isRunning ? Color(red: 0.90, green: 0.98, blue: 0.93) : Color(red: 0.85, green: 0.16, blue: 0.20))
                                    .foregroundColor(first.isRunning ? Color(red: 0.12, green: 0.58, blue: 0.31) : .white)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
                .padding(14)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)

                // Funciones instaladas
                HStack {
                    Text("Funciones instaladas")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color(red: 0.08, green: 0.08, blue: 0.10))
                    Spacer()
                    Button(action: { store.selectedTab = 2 }) {
                        Text("Ver todas")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color(red: 0.20, green: 0.45, blue: 0.95))
                    }
                }

                VStack(spacing: 0) {
                    ForEach(Array(store.installedPreviewFeatures.enumerated()), id: \.element.id) { idx, item in
                        Button(action: { store.toggleFeature(id: item.id) }) {
                            HStack(spacing: 12) {
                                Image(systemName: item.iconName)
                                    .font(.system(size: 15))
                                    .foregroundColor(Color(red: 0.14, green: 0.14, blue: 0.17))
                                    .frame(width: 22)

                                Text(item.title)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.12))

                                Spacer()

                                HStack(spacing: 5) {
                                    Circle()
                                        .fill(item.isEnabled ? Color(red: 0.15, green: 0.72, blue: 0.39) : Color(red: 0.72, green: 0.73, blue: 0.76))
                                        .frame(width: 6, height: 6)
                                    Text(item.isEnabled ? "ON" : "OFF")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(item.isEnabled ? Color(red: 0.12, green: 0.58, blue: 0.31) : Color(red: 0.62, green: 0.63, blue: 0.67))
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                        }
                        .buttonStyle(.plain)

                        if idx < store.installedPreviewFeatures.count - 1 {
                            Divider().padding(.leading, 50)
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
        .alert("Funciones Free Fire MAX", isPresented: $showMaxSoonAlert) {
            Button("Entendido", role: .cancel) {}
        } message: {
            Text("El módulo dedicado para Free Fire MAX iOS estará disponible próximamente.")
        }
        .alert("Protección DENZEL XIT", isPresented: $showProtectionSheet) {
            Button("Cerrar", role: .cancel) {}
        } message: {
            Text("Licencia activa para '\(store.loggedUsername)'. Estado del sistema verificado en \(SystemInfo.deviceIdentifier) (iOS \(SystemInfo.iosVersionDisplay)).")
        }
    }

    private func systemRow(icon: String, label: String, value: String, valueColor: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15))
                .foregroundColor(Color(red: 0.55, green: 0.56, blue: 0.60))
                .frame(width: 22)
            Text(label)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(Color(red: 0.15, green: 0.15, blue: 0.18))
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
        badgeText: String?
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
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(Color.black)
                        .clipShape(Capsule())
                }
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(Color(red: 0.08, green: 0.08, blue: 0.10))
                Text(subtitle)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(subtitleColor)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)
    }
}
