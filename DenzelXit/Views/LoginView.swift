import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var store: DenzelStore

    @State private var username: String = DenzelStore.validUsername
    @State private var password: String = DenzelStore.validPassword
    @State private var rememberSession: Bool = true
    @State private var showPassword: Bool = false
    @State private var errorText: String = ""
    @State private var isLoading: Bool = false

    private var isDark: Bool { store.darkNeonTheme }
    private var bgColor: Color { isDark ? Color(red: 0.035, green: 0.039, blue: 0.055) : Color(red: 0.955, green: 0.957, blue: 0.969) }
    private var cardBg: Color { isDark ? Color(red: 0.075, green: 0.082, blue: 0.114) : Color.white }
    private var inputBg: Color { isDark ? Color(red: 0.11, green: 0.12, blue: 0.165) : Color(red: 0.95, green: 0.955, blue: 0.97) }
    private var borderCol: Color { isDark ? Color(red: 0.92, green: 0.16, blue: 0.24).opacity(0.28) : Color.black.opacity(0.06) }

    var body: some View {
        ZStack {
            bgColor.ignoresSafeArea()

            if isDark {
                RadialGradient(
                    colors: [Color(red: 0.92, green: 0.15, blue: 0.22).opacity(0.22), Color.clear],
                    center: .top,
                    startRadius: 20,
                    endRadius: 360
                )
                .ignoresSafeArea()
            }

            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    Spacer(minLength: 32)

                    VStack(spacing: 12) {
                        Image("DenzelLogo")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 84, height: 84)
                            .clipShape(RoundedRectangle(cornerRadius: 21, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 21, style: .continuous)
                                    .stroke(Color(red: 0.92, green: 0.16, blue: 0.24).opacity(0.75), lineWidth: 1.6)
                            )
                            .shadow(color: Color(red: 0.92, green: 0.16, blue: 0.24).opacity(isDark ? 0.35 : 0.14), radius: 18, x: 0, y: 6)

                        Text("DENZEL XIT")
                            .font(.system(size: 27, weight: .heavy, design: .rounded))
                            .foregroundColor(isDark ? .white : Color(red: 0.08, green: 0.09, blue: 0.11))

                        HStack(spacing: 6) {
                            Circle()
                                .fill(Color(red: 0.16, green: 0.80, blue: 0.45))
                                .frame(width: 7, height: 7)
                            Text("iOS Dark Panel • Background Ready")
                                .font(.system(size: 12.5, weight: .semibold))
                                .foregroundColor(isDark ? Color.white.opacity(0.78) : .secondary)
                        }
                        .padding(.horizontal, 13)
                        .padding(.vertical, 6)
                        .background(cardBg)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(borderCol, lineWidth: 1))
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        Text("Acceso al Panel")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(isDark ? .white : Color(red: 0.09, green: 0.09, blue: 0.12))

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Usuario")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.secondary)

                            HStack(spacing: 10) {
                                Image(systemName: "person.fill")
                                    .foregroundColor(Color(red: 0.92, green: 0.16, blue: 0.24))
                                    .frame(width: 18)
                                TextField("denzel negro", text: $username)
                                    .textInputAutocapitalization(.never)
                                    .disableAutocorrection(true)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(isDark ? .white : .primary)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(inputBg)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Contraseña")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.secondary)

                            HStack(spacing: 10) {
                                Image(systemName: "lock.fill")
                                    .foregroundColor(Color(red: 0.92, green: 0.16, blue: 0.24))
                                    .frame(width: 18)

                                if showPassword {
                                    TextField("anal", text: $password)
                                        .textInputAutocapitalization(.never)
                                        .disableAutocorrection(true)
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(isDark ? .white : .primary)
                                } else {
                                    SecureField("anal", text: $password)
                                        .textInputAutocapitalization(.never)
                                        .disableAutocorrection(true)
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(isDark ? .white : .primary)
                                }

                                Button(action: { showPassword.toggle() }) {
                                    Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                        .foregroundColor(.secondary)
                                        .font(.system(size: 14))
                                }
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(inputBg)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }

                        Toggle(isOn: $rememberSession) {
                            Text("Mantener sesión y Background activo")
                                .font(.system(size: 12.5, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                        .tint(Color(red: 0.92, green: 0.16, blue: 0.24))

                        if !errorText.isEmpty {
                            HStack(spacing: 6) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                Text(errorText)
                            }
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(Color(red: 0.98, green: 0.30, blue: 0.35))
                        }

                        Button(action: handleLogin) {
                            HStack(spacing: 8) {
                                if isLoading {
                                    ProgressView().progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Text("ENTRAR AL PANEL")
                                        .font(.system(size: 15.5, weight: .heavy))
                                    Image(systemName: "arrow.right")
                                        .font(.system(size: 14, weight: .bold))
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                LinearGradient(
                                    colors: [Color(red: 0.90, green: 0.14, blue: 0.22), Color(red: 0.62, green: 0.08, blue: 0.15)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .shadow(color: Color(red: 0.90, green: 0.14, blue: 0.22).opacity(0.35), radius: 12, x: 0, y: 5)
                        }
                        .disabled(isLoading)
                    }
                    .padding(20)
                    .background(cardBg)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(borderCol, lineWidth: 1))
                    .padding(.horizontal, 18)

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Info Oficial • DENZEL XIT")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(isDark ? .white : .primary)
                            Spacer()
                            Text(SystemInfo.appVersionLabel)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(.secondary)
                        }
                        Text("Compatible con \(SystemInfo.deviceIdentifier) (iOS \(UIDevice.current.systemVersion)), cargador .31 / .3105 y ejecución en Background.")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    .padding(16)
                    .background(cardBg)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.white.opacity(isDark ? 0.07 : 0), lineWidth: 1))
                    .padding(.horizontal, 18)

                    Spacer(minLength: 28)
                }
            }
        }
    }

    private func handleLogin() {
        errorText = ""
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            isLoading = false
            if !store.attemptLogin(username: username, password: password, remember: rememberSession) {
                errorText = "Usuario o contraseña incorrectos"
            }
        }
    }
}
