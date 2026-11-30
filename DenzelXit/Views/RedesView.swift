import SwiftUI
import UIKit

struct RedesView: View {
    @EnvironmentObject private var store: DenzelStore
    @Environment(\.openURL) private var openURL
    @State private var copiedBadge: String = ""

    private let discordInvite = "https://discord.gg/2NTFjRqemq"
    private let contactEmail  = "binancedenzelxt@gmail.com"

    private var isDark: Bool { store.darkNeonTheme }
    private var bgCol: Color { isDark ? Color(red: 0.035, green: 0.039, blue: 0.055) : Color(red: 0.955, green: 0.957, blue: 0.969) }
    private var cardCol: Color { isDark ? Color(red: 0.075, green: 0.082, blue: 0.114) : Color.white }
    private var pillCol: Color { isDark ? Color(red: 0.12, green: 0.13, blue: 0.18) : Color(red: 0.94, green: 0.95, blue: 0.97) }
    private var strokeCol: Color { isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.04) }
    private var textCol: Color { isDark ? .white : Color(red: 0.08, green: 0.08, blue: 0.10) }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                ZStack {
                    Text("INFO & REDES")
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
                    HStack(spacing: 14) {
                        Image("DenzelLogo")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 58, height: 58)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(Color(red: 0.92, green: 0.16, blue: 0.24).opacity(0.65), lineWidth: 1.2)
                            )

                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 6) {
                                Text("Denzel Xit")
                                    .font(.system(size: 19, weight: .bold))
                                    .foregroundColor(textCol)
                                Image(systemName: "checkmark.seal.fill")
                                    .font(.system(size: 15))
                                    .foregroundColor(Color(red: 0.26, green: 0.58, blue: 1.0))
                            }
                            Text("Creador Oficial • iOS & PC Community")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    }

                    Text("Bienvenido a la app oficial de DENZEL XIT para iOS. Gestiona archivos .3105, ejecución en Background, ajustes de sensibilidad y soporte directo.")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 10) {
                        infoPill(icon: "person.badge.key.fill", label: store.loggedUsername)
                        infoPill(icon: "app.badge.checkmark", label: SystemInfo.appVersionLabel)
                    }
                }
                .padding(16)
                .background(cardCol)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(strokeCol, lineWidth: 1))

                Text("Redes y Comunidad")
                    .font(.system(size: 16.5, weight: .bold))
                    .foregroundColor(textCol)

                VStack(spacing: 0) {
                    Button(action: {
                        if let url = URL(string: discordInvite) {
                            openURL(url)
                        }
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "bubble.left.and.bubble.right.fill")
                                .font(.system(size: 16))
                                .foregroundColor(Color(red: 0.42, green: 0.48, blue: 1.0))
                                .frame(width: 34, height: 34)
                                .background(Color(red: 0.42, green: 0.48, blue: 1.0).opacity(0.16))
                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Discord Oficial DENZEL XIT")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(textCol)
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

                    Divider().background(strokeCol).padding(.leading, 62)

                    Button(action: {
                        UIPasteboard.general.string = discordInvite
                        copiedBadge = "Discord copiado ✓"
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { copiedBadge = "" }
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "link")
                                .font(.system(size: 15))
                                .foregroundColor(Color(red: 0.16, green: 0.82, blue: 0.45))
                                .frame(width: 34, height: 34)
                                .background(Color(red: 0.16, green: 0.82, blue: 0.45).opacity(0.16))
                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Copiar invitación de Discord")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(textCol)
                                Text(copiedBadge.isEmpty ? "Toca para copiar enlace" : copiedBadge)
                                    .font(.system(size: 12))
                                    .foregroundColor(copiedBadge.isEmpty ? .secondary : Color(red: 0.16, green: 0.82, blue: 0.45))
                            }
                            Spacer()
                            Image(systemName: "doc.on.doc")
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 13)
                    }
                    .buttonStyle(.plain)

                    Divider().background(strokeCol).padding(.leading, 62)

                    Button(action: {
                        UIPasteboard.general.string = contactEmail
                        copiedBadge = "Correo copiado ✓"
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { copiedBadge = "" }
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "envelope.fill")
                                .font(.system(size: 15))
                                .foregroundColor(Color(red: 0.92, green: 0.16, blue: 0.24))
                                .frame(width: 34, height: 34)
                                .background(Color(red: 0.92, green: 0.16, blue: 0.24).opacity(0.16))
                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Soporte / Contacto Directo")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(textCol)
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
                .background(cardCol)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(strokeCol, lineWidth: 1))

                Text("Detalles del Paquete")
                    .font(.system(size: 16.5, weight: .bold))
                    .foregroundColor(textCol)

                VStack(spacing: 0) {
                    detailRow(title: "Aplicación", value: "DENZEL XIT iOS")
                    Divider().background(strokeCol).padding(.leading, 16)
                    detailRow(title: "Versión", value: SystemInfo.appVersionLabel)
                    Divider().background(strokeCol).padding(.leading, 16)
                    detailRow(title: "Cuenta", value: store.loggedUsername)
                    Divider().background(strokeCol).padding(.leading, 16)
                    detailRow(title: "Sistema", value: "iOS \(SystemInfo.iosVersionDisplay)")
                    Divider().background(strokeCol).padding(.leading, 16)
                    detailRow(title: "Modelo", value: SystemInfo.deviceIdentifier)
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

    private func infoPill(icon: String, label: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
            Text(label)
                .font(.system(size: 11, weight: .semibold))
        }
        .foregroundColor(textCol.opacity(0.85))
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(pillCol)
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
                .foregroundColor(textCol)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}
