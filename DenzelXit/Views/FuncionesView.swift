import SwiftUI

struct FuncionesView: View {
    @EnvironmentObject private var store: DenzelStore

    private var isDark: Bool { store.darkNeonTheme }
    private var bgCol: Color { isDark ? Color(red: 0.035, green: 0.039, blue: 0.055) : Color(red: 0.955, green: 0.957, blue: 0.969) }
    private var cardCol: Color { isDark ? Color(red: 0.075, green: 0.082, blue: 0.114) : Color.white }
    private var subBgCol: Color { isDark ? Color(red: 0.12, green: 0.13, blue: 0.18) : Color(red: 0.93, green: 0.93, blue: 0.95) }
    private var strokeCol: Color { isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.04) }
    private var textCol: Color { isDark ? .white : Color(red: 0.08, green: 0.08, blue: 0.10) }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                ZStack {
                    Text("FUNCIONES FF")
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

                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(store.activeFeaturesCount) de \(store.features.count) activas")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(textCol)
                        Text("Perfil iOS • DENZEL XIT")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    Spacer()

                    Button(action: { store.setAllFeatures(enabled: true) }) {
                        Text("Activar Todo")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(Color(red: 0.16, green: 0.80, blue: 0.44))
                            .clipShape(Capsule())
                    }

                    Button(action: { store.setAllFeatures(enabled: false) }) {
                        Text("Apagar")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(isDark ? .white : Color(red: 0.35, green: 0.36, blue: 0.40))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(subBgCol)
                            .clipShape(Capsule())
                    }
                }
                .padding(14)
                .background(cardCol)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(strokeCol, lineWidth: 1))

                VStack(alignment: .leading, spacing: 14) {
                    Text("Calibración iOS")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(textCol)

                    sliderRow(title: "Sensibilidad General", value: $store.sensiGeneral, range: 50...200, unit: "")
                    sliderRow(title: "Mira Punto Rojo", value: $store.sensiRedDot, range: 50...200, unit: "")
                    sliderRow(title: "Respuesta Táctil", value: $store.dpiTarget, range: 60...120, unit: " Hz")
                }
                .padding(16)
                .background(cardCol)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(strokeCol, lineWidth: 1))

                Text("Módulos y Packs")
                    .font(.system(size: 16.5, weight: .bold))
                    .foregroundColor(textCol)

                VStack(spacing: 0) {
                    ForEach(Array(store.features.enumerated()), id: \.element.id) { idx, item in
                        Button(action: { store.toggleFeature(id: item.id) }) {
                            HStack(spacing: 12) {
                                Image(systemName: item.iconName)
                                    .font(.system(size: 15))
                                    .foregroundColor(item.isEnabled ? Color(red: 0.92, green: 0.16, blue: 0.24) : .secondary)
                                    .frame(width: 30, height: 30)
                                    .background(item.isEnabled ? Color(red: 0.92, green: 0.16, blue: 0.24).opacity(0.15) : subBgCol)
                                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.title)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(textCol)
                                    Text("\(item.category) • \(item.subtitle)")
                                        .font(.system(size: 11))
                                        .foregroundColor(.secondary)
                                }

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
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                        }
                        .buttonStyle(.plain)

                        if idx < store.features.count - 1 {
                            Divider().background(strokeCol).padding(.leading, 56)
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

    private func sliderRow(title: String, value: Binding<Double>, range: ClosedRange<Double>, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(textCol.opacity(0.85))
                Spacer()
                Text("\(Int(value.wrappedValue))\(unit)")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color(red: 0.92, green: 0.16, blue: 0.24))
            }
            Slider(value: value, in: range, step: 1)
                .tint(Color(red: 0.92, green: 0.16, blue: 0.24))
        }
    }
}
