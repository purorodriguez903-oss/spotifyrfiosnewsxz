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
            VStack(alignment: .leading, spacing: 18) {
                // Top Header Bar ("DENZEL XIT" centered + Gear button on right)
                ZStack {
                    Text("DENZEL XIT")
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

                // Hero Card (Icon + "DENZEL XIT" + "CH3ATS • Free Fire" + "Activo" pill)
                HStack(spacing: 14) {
                    Image("DenzelLogo")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 50, height: 50)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(Color.black.opacity(0.08), lineWidth: 1)
                        )

                    VStack(alignment: .leading, spacing: 3) {
                        Text("DENZEL XIT")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color(red: 0.08, green: 0.08, blue: 0.10))
                        Text("CH3ATS • Free Fire iOS")
                            .font(.system(size: 13, weight: .medium))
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
                .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)

                // Estado del sistema
                Text("Estado del sistema")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(Color(red: 0.08, green: 0.08, blue: 0.10))
                    .padding(.top, 2)

                VStack(spacing: 0) {
                    HStack(spacing: 12) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 15))
                            .foregroundColor(Color(red: 0.62, green: 0.63, blue: 0.67))
                            .frame(width: 22)
                        Text("iOS")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(Color(red: 0.15, green: 0.15, blue: 0.18))
                        Spacer()
                        Text(SystemInfo.iosVersionDisplay)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(red: 0.15, green: 0.72, blue: 0.39))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)

                    Divider()
                        .padding(.leading, 50)

                    HStack(spacing: 12) {
                        Image(systemName: "iphone")
                            .font(.system(size: 15))
                            .foregroundColor(Color(red: 0.62, green: 0.63, blue: 0.67))
                            .frame(width: 22)
                        Text("Dispositivo")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(Color(red: 0.15, green: 0.15, blue: 0.18))
                        Spacer()
                        Text(SystemInfo.deviceIdentifier)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Color(red: 0.12, green: 0.12, blue: 0.15))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                }
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)

                // Features Grid (2x2)
                Text("Features")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(Color(red: 0.08, green: 0.08, blue: 0.10))
                    .padding(.top, 2)

                LazyVGrid(columns: gridColumns, spacing: 12) {
                    // 1. Funciones FF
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

                    // 2. Funciones MAX (Pronto)
                    Button(action: { showMaxSoonAlert = true }) {
                        featureCard(
                            icon: "crown.fill",
                            iconColor: Color(red: 0.20, green: 0.62, blue: 0.98),
                            iconBg: Color(red: 0.90, green: 0.96, blue: 1.0),
                            title: "Funciones MAX",
                            subtitle: "0 activas",
                            badgeText: "Pronto"
                        )
                    }
                    .buttonStyle(.plain)

                    // 3. Protección
                    Button(action: { showProtectionSheet = true }) {
                        featureCard(
                            icon: "shield.fill",
                            iconColor: Color(red: 0.25, green: 0.26, blue: 0.30),
                            iconBg: Color(red: 0.92, green: 0.93, blue: 0.94),
                            title: "Protección",
                            subtitle: "Licencia activa",
                            badgeText: nil
                        )
                    }
                    .buttonStyle(.plain)

                    // 4. Cleaner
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
                .padding(.top, 2)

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
                            Divider()
                                .padding(.leading, 50)
                        }
                    }
                }
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)

                // Mini Info Banner of Denzel Xit
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Sobre DENZEL XIT iOS")
                            .font(.system(size: 14, weight: .bold))
                        Spacer()
                        Button(action: { store.selectedTab = 1 }) {
                            Text("Redes e Info →")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(Color(red: 0.20, green: 0.45, blue: 0.95))
                        }
                    }
                    Text("Desarrollado por Denzel • Usuario: \(store.loggedUsername) • Build \(SystemInfo.appVersionLabel). Soporte directo en Discord oficial.")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                .padding(14)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: Color.black.opacity(0.03), radius: 6, x: 0, y: 2)

                Spacer(minLength: 92)
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
        }
        .background(Color(red: 0.955, green: 0.957, blue: 0.969).ignoresSafeArea())
        .alert("Funciones Free Fire MAX", isPresented: $showMaxSoonAlert) {
            Button("Entendido", role: .cancel) {}
        } message: {
            Text("El módulo dedicado para Free Fire MAX iOS estará disponible en la próxima actualización de DENZEL XIT.")
        }
        .alert("Protección DENZEL XIT", isPresented: $showProtectionSheet) {
            Button("Cerrar", role: .cancel) {}
        } message: {
            Text("Licencia activa para '\(store.loggedUsername)'. Estado del sistema verificado en \(SystemInfo.deviceIdentifier) (iOS \(SystemInfo.iosVersionDisplay)).")
        }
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
