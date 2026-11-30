import SwiftUI
import UIKit

struct RedesView: View {
    @EnvironmentObject private var store: DenzelStore
    @Environment(\.openURL) private var openURL
    @State private var copiedBadge: String = ""

    private let discordInvite = "https://discord.gg/2NTFjRqemq"
    private let contactEmail  = "binancedenzelxt@gmail.com"

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                // Header
                ZStack {
                    Text("INFO & REDES")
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

                // Creator Bio Card (Denzel Info)
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 14) {
                        Image("DenzelLogo")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 58, height: 58)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 6) {
                                Text("Denzel Xit")
                                    .font(.system(size: 19, weight: .bold))
                                Image(systemName: "checkmark.seal.fill")
                                    .font(.system(size: 15))
                                    .foregroundColor(Color(red: 0.18, green: 0.52, blue: 0.98))
                            }
                            Text("Creador Oficial • iOS & PC Community")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    }

                    Text("Bienvenido a la app oficial de DENZEL XIT para iOS. Aquí encuentras tus ajustes rápidos, perfiles de sensibilidad, limpieza de caché, estado del dispositivo en tiempo real y acceso directo a la comunidad y soporte.")
                        .font(.system(size: 13))
                        .foregroundColor(Color(red: 0.25, green: 0.26, blue: 0.30))
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 10) {
                        infoPill(icon: "person.badge.key.fill", label: store.loggedUsername)
                        infoPill(icon: "app.badge.checkmark", label: SystemInfo.appVersionLabel)
                    }
                }
                .padding(16)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)

                // Redes & Contacto
                Text("Redes y Comunidad")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(Color(red: 0.08, green: 0.08, blue: 0.10))

                VStack(spacing: 0) {
                    // Discord Button
                    Button(action: {
                        if let url = URL(string: discordInvite) {
                            openURL(url)
                        }
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "bubble.left.and.bubble.right.fill")
                                .font(.system(size: 16))
                                .foregroundColor(Color(red: 0.35, green: 0.40, blue: 0.95))
                                .frame(width: 34, height: 34)
                                .background(Color(red: 0.92, green: 0.93, blue: 1.0))
                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Discord Oficial DENZEL XIT")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(Color(red: 0.09, green: 0.09, blue: 0.11))
                                Text("discord.gg/2NTFjRqemq")
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Text("Unirse")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color(red: 0.35, green: 0.40, blue: 0.95))
                                .clipShape(Capsule())
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 13)
                    }
                    .buttonStyle(.plain)

                    Divider().padding(.leading, 62)

                    // Copy Discord Link
                    Button(action: {
                        UIPasteboard.general.string = discordInvite
                        copiedBadge = "Discord copiado ✓"
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { copiedBadge = "" }
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "link")
                                .font(.system(size: 15))
                                .foregroundColor(Color(red: 0.15, green: 0.65, blue: 0.40))
                                .frame(width: 34, height: 34)
                                .background(Color(red: 0.90, green: 0.98, blue: 0.93))
                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Copiar invitación de Discord")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(Color(red: 0.09, green: 0.09, blue: 0.11))
                                Text(copiedBadge.isEmpty ? "Toca para copiar enlace" : copiedBadge)
                                    .font(.system(size: 12))
                                    .foregroundColor(copiedBadge.isEmpty ? .secondary : Color(red: 0.12, green: 0.60, blue: 0.32))
                            }
                            Spacer()
                            Image(systemName: "doc.on.doc")
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 13)
                    }
                    .buttonStyle(.plain)

                    Divider().padding(.leading, 62)

                    // Contact Email
                    Button(action: {
                        UIPasteboard.general.string = contactEmail
                        copiedBadge = "Correo copiado ✓"
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { copiedBadge = "" }
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "envelope.fill")
                                .font(.system(size: 15))
                                .foregroundColor(Color(red: 0.90, green: 0.35, blue: 0.25))
                                .frame(width: 34, height: 34)
                                .background(Color(red: 1.0, green: 0.92, blue: 0.91))
                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Soporte / Contacto Directo")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(Color(red: 0.09, green: 0.09, blue: 0.11))
                                Text(contactEmail)
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Image(systemName: "doc.on.doc")
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 13)
                    }
                    .buttonStyle(.plain)
                }
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)

                // Información Técnica
                Text("Detalles del Paquete")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(Color(red: 0.08, green: 0.08, blue: 0.10))

                VStack(spacing: 0) {
                    detailRow(title: "Aplicación", value: "DENZEL XIT iOS")
                    Divider().padding(.leading, 16)
                    detailRow(title: "Versión", value: SystemInfo.appVersionLabel)
                    Divider().padding(.leading, 16)
                    detailRow(title: "Cuenta", value: store.loggedUsername)
                    Divider().padding(.leading, 16)
                    detailRow(title: "Sistema", value: "iOS \(SystemInfo.iosVersionDisplay)")
                    Divider().padding(.leading, 16)
                    detailRow(title: "Modelo", value: SystemInfo.deviceIdentifier)
                }
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)

                Spacer(minLength: 92)
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
        }
        .background(Color(red: 0.955, green: 0.957, blue: 0.969).ignoresSafeArea())
    }

    private func infoPill(icon: String, label: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
            Text(label)
                .font(.system(size: 11, weight: .semibold))
        }
        .foregroundColor(Color(red: 0.25, green: 0.26, blue: 0.30))
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color(red: 0.95, green: 0.95, blue: 0.97))
        .clipShape(Capsule())
    }

    private func detailRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.12))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}
