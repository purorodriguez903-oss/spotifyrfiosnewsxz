import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var store: DenzelStore

    @State private var username: String = DenzelStore.validUsername
    @State private var password: String = DenzelStore.validPassword
    @State private var rememberSession: Bool = true
    @State private var showPassword: Bool = false
    @State private var errorText: String = ""
    @State private var isLoading: Bool = false

    var body: some View {
        ZStack {
            Color(red: 0.955, green: 0.957, blue: 0.969)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    Spacer(minLength: 34)

                    // Brand Logo & Title
                    VStack(spacing: 12) {
                        Image("DenzelLogo")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 82, height: 82)
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .stroke(Color.black.opacity(0.08), lineWidth: 1)
                            )
                            .shadow(color: Color.black.opacity(0.10), radius: 12, x: 0, y: 6)

                        Text("DENZEL XIT")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundColor(Color(red: 0.09, green: 0.09, blue: 0.11))

                        HStack(spacing: 6) {
                            Circle()
                                .fill(Color(red: 0.16, green: 0.72, blue: 0.39))
                                .frame(width: 7, height: 7)
                            Text("iOS Edition • Licencia Activa")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(Color(red: 0.45, green: 0.46, blue: 0.50))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(Color.white)
                        .clipShape(Capsule())
                        .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
                    }

                    // Login Card
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Acceso al Panel")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.12))

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Usuario")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.secondary)

                            HStack(spacing: 10) {
                                Image(systemName: "person.fill")
                                    .foregroundColor(.secondary)
                                    .frame(width: 18)
                                TextField("denzel negro", text: $username)
                                    .textInputAutocapitalization(.never)
                                    .disableAutocorrection(true)
                                    .font(.system(size: 15, weight: .medium))
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(Color(red: 0.96, green: 0.96, blue: 0.97))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Contraseña")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.secondary)

                            HStack(spacing: 10) {
                                Image(systemName: "lock.fill")
                                    .foregroundColor(.secondary)
                                    .frame(width: 18)

                                if showPassword {
                                    TextField("anal", text: $password)
                                        .textInputAutocapitalization(.never)
                                        .disableAutocorrection(true)
                                        .font(.system(size: 15, weight: .medium))
                                } else {
                                    SecureField("anal", text: $password)
                                        .textInputAutocapitalization(.never)
                                        .disableAutocorrection(true)
                                        .font(.system(size: 15, weight: .medium))
                                }

                                Button(action: { showPassword.toggle() }) {
                                    Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                        .foregroundColor(.secondary)
                                        .font(.system(size: 14))
                                }
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(Color(red: 0.96, green: 0.96, blue: 0.97))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }

                        Toggle(isOn: $rememberSession) {
                            Text("Recordar acceso en este iPhone")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                        .tint(Color(red: 0.85, green: 0.16, blue: 0.20))

                        if !errorText.isEmpty {
                            HStack(spacing: 6) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .font(.system(size: 12))
                                Text(errorText)
                                    .font(.system(size: 12, weight: .semibold))
                            }
                            .foregroundColor(Color(red: 0.84, green: 0.15, blue: 0.18))
                        }

                        Button(action: handleLogin) {
                            HStack(spacing: 8) {
                                if isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Text("Iniciar Sesión")
                                        .font(.system(size: 16, weight: .bold))
                                    Image(systemName: "arrow.right")
                                        .font(.system(size: 14, weight: .bold))
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                LinearGradient(
                                    colors: [
                                        Color(red: 0.11, green: 0.11, blue: 0.13),
                                        Color(red: 0.18, green: 0.18, blue: 0.22)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .disabled(isLoading)
                    }
                    .padding(20)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .shadow(color: Color.black.opacity(0.05), radius: 14, x: 0, y: 6)
                    .padding(.horizontal, 18)

                    // Denzel Info Card Preview on Login
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "info.circle.fill")
                                .foregroundColor(Color(red: 0.85, green: 0.16, blue: 0.20))
                            Text("Info Oficial • DENZEL XIT")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.12))
                            Spacer()
                            Text(SystemInfo.appVersionLabel)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(.secondary)
                        }

                        Text("Panel optimizado para Free Fire iOS (\(SystemInfo.deviceIdentifier) • iOS \(UIDevice.current.systemVersion)). Inicia sesión con las credenciales ya cargadas arriba para acceder al menú, funciones y redes de Denzel.")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(16)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)
                    .padding(.horizontal, 18)

                    Spacer(minLength: 30)
                }
            }
        }
    }

    private func handleLogin() {
        errorText = ""
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            isLoading = false
            if !store.attemptLogin(username: username, password: password, remember: rememberSession) {
                errorText = "Usuario o contraseña incorrectos"
            }
        }
    }
}
