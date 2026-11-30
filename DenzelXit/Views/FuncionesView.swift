import SwiftUI

struct FuncionesView: View {
    @EnvironmentObject private var store: DenzelStore

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                // Header
                ZStack {
                    Text("FUNCIONES FF")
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

                // Quick Stats + Batch Controls
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(store.activeFeaturesCount) de \(store.features.count) activas")
                            .font(.system(size: 15, weight: .bold))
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
                            .background(Color(red: 0.14, green: 0.68, blue: 0.36))
                            .clipShape(Capsule())
                    }

                    Button(action: { store.setAllFeatures(enabled: false) }) {
                        Text("Apagar")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(Color(red: 0.35, green: 0.36, blue: 0.40))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(Color(red: 0.93, green: 0.93, blue: 0.95))
                            .clipShape(Capsule())
                    }
                }
                .padding(14)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)

                // Sliders Card (Sensibilidad / Táctil)
                VStack(alignment: .leading, spacing: 14) {
                    Text("Calibración iOS")
                        .font(.system(size: 16, weight: .bold))

                    sliderRow(title: "Sensibilidad General", value: $store.sensiGeneral, range: 50...200, unit: "")
                    sliderRow(title: "Mira Punto Rojo", value: $store.sensiRedDot, range: 50...200, unit: "")
                    sliderRow(title: "Respuesta Táctil", value: $store.dpiTarget, range: 60...120, unit: " Hz")
                }
                .padding(16)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)

                // All Features List
                Text("Módulos y Packs")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(Color(red: 0.08, green: 0.08, blue: 0.10))

                VStack(spacing: 0) {
                    ForEach(Array(store.features.enumerated()), id: \.element.id) { idx, item in
                        Button(action: { store.toggleFeature(id: item.id) }) {
                            HStack(spacing: 12) {
                                Image(systemName: item.iconName)
                                    .font(.system(size: 15))
                                    .foregroundColor(item.isEnabled ? Color(red: 0.90, green: 0.40, blue: 0.12) : Color(red: 0.35, green: 0.36, blue: 0.40))
                                    .frame(width: 30, height: 30)
                                    .background(item.isEnabled ? Color(red: 1.0, green: 0.94, blue: 0.89) : Color(red: 0.95, green: 0.95, blue: 0.97))
                                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.title)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(Color(red: 0.10, green: 0.10, blue: 0.12))
                                    Text("\(item.category) • \(item.subtitle)")
                                        .font(.system(size: 11))
                                        .foregroundColor(.secondary)
                                }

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
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                        }
                        .buttonStyle(.plain)

                        if idx < store.features.count - 1 {
                            Divider().padding(.leading, 56)
                        }
                    }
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

    private func sliderRow(title: String, value: Binding<Double>, range: ClosedRange<Double>, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(red: 0.20, green: 0.20, blue: 0.24))
                Spacer()
                Text("\(Int(value.wrappedValue))\(unit)")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color(red: 0.85, green: 0.16, blue: 0.20))
            }
            Slider(value: value, in: range, step: 1)
                .tint(Color(red: 0.85, green: 0.16, blue: 0.20))
        }
    }
}
