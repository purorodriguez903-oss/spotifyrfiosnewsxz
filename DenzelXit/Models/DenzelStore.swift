import Foundation
import SwiftUI

struct DenzelFeatureItem: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let iconName: String
    let category: String
    var isEnabled: Bool
}

@MainActor
final class DenzelStore: ObservableObject {
    static let validUsername = "denzel negro"
    static let validPassword = "anal"

    @AppStorage("denzel_saved_auth") private var savedAuth: Bool = false
    @AppStorage("denzel_saved_user") var loggedUsername: String = "denzel negro"
    @AppStorage("denzel_features_json") private var storedFeaturesJson: String = ""
    @AppStorage("denzel_sensi_general") var sensiGeneral: Double = 185
    @AppStorage("denzel_sensi_reddot") var sensiRedDot: Double = 178
    @AppStorage("denzel_dpi_level") var dpiTarget: Double = 120

    @Published var isAuthenticated: Bool = false
    @Published var selectedTab: Int = 0
    @Published var showSettingsSheet: Bool = false
    @Published var cleanerStatus: String = "Listo"
    @Published var isCleaned: Bool = false
    @Published var statusMessage: String = ""

    @Published var features: [DenzelFeatureItem] = [] {
        didSet {
            saveFeatures()
        }
    }

    init() {
        self.isAuthenticated = savedAuth
        loadFeatures()
    }

    var activeFeaturesCount: Int {
        features.filter { $0.isEnabled }.count
    }

    var installedPreviewFeatures: [DenzelFeatureItem] {
        Array(features.prefix(4))
    }

    func attemptLogin(username: String, password: String, remember: Bool) -> Bool {
        let u = username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let p = password.trimmingCharacters(in: .whitespacesAndNewlines)
        if u == Self.validUsername && p == Self.validPassword {
            loggedUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)
            savedAuth = remember
            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                isAuthenticated = true
            }
            return true
        }
        return false
    }

    func logout() {
        savedAuth = false
        withAnimation(.easeInOut(duration: 0.25)) {
            isAuthenticated = false
        }
    }

    func toggleFeature(id: String) {
        guard let idx = features.firstIndex(where: { $0.id == id }) else { return }
        features[idx].isEnabled.toggle()
    }

    func setAllFeatures(enabled: Bool) {
        for i in features.indices {
            features[i].isEnabled = enabled
        }
    }

    func runCleaner() {
        URLCache.shared.removeAllCachedResponses()
        isCleaned = true
        cleanerStatus = "Limpio ✓"
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak self] in
            self?.cleanerStatus = "Listo"
            self?.isCleaned = false
        }
    }

    private func loadFeatures() {
        if !storedFeaturesJson.isEmpty,
           let data = storedFeaturesJson.data(using: .utf8),
           let decoded = try? JSONDecoder().decode([DenzelFeatureItem].self, from: data),
           !decoded.isEmpty {
            features = decoded
            return
        }
        features = Self.defaultFeatures
    }

    private func saveFeatures() {
        guard !features.isEmpty,
              let data = try? JSONEncoder().encode(features),
              let json = String(data: data, encoding: .utf8) else { return }
        storedFeaturesJson = json
    }

    static let defaultFeatures: [DenzelFeatureItem] = [
        DenzelFeatureItem(id: "tex_1",      title: "Pack Texturas 1",       subtitle: "Visual & Skins",       iconName: "cube.fill",                   category: "Texturas", isEnabled: false),
        DenzelFeatureItem(id: "tex_mord",   title: "Texturas Mordecai",     subtitle: "Pack Clasico",         iconName: "cube.fill",                   category: "Texturas", isEnabled: false),
        DenzelFeatureItem(id: "sensi_pro",  title: "Perfil Sensi Pro iOS",  subtitle: "Ajuste mira suave",    iconName: "scope",                       category: "Sensibilidad", isEnabled: true),
        DenzelFeatureItem(id: "touch_120",  title: "Respuesta Tactil 120Hz",subtitle: "ProMotion optimizado", iconName: "hand.tap.fill",               category: "Sistema", isEnabled: true),
        DenzelFeatureItem(id: "dpi_macro",  title: "Curva DPI Precisa",     subtitle: "Control horizontal",   iconName: "dial.high.fill",              category: "Sensibilidad", isEnabled: true),
        DenzelFeatureItem(id: "fps_stab",   title: "Estabilidad 120 FPS",   subtitle: "Thermal balance iOS",  iconName: "gauge.with.needle.fill",      category: "Rendimiento", isEnabled: true),
        DenzelFeatureItem(id: "net_ping",   title: "Optimizador Red",       subtitle: "Prioridad paquetes",   iconName: "antenna.radiowaves.left.and.right", category: "Red", isEnabled: true),
        DenzelFeatureItem(id: "rec_ctrl",   title: "Control Retroceso UI",  subtitle: "Preset calibrado",     iconName: "target",                      category: "Sensibilidad", isEnabled: true),
        DenzelFeatureItem(id: "head_cal",   title: "Calibracion Eje Y",     subtitle: "Deslizamiento fino",   iconName: "arrow.up.and.down",           category: "Sensibilidad", isEnabled: true),
        DenzelFeatureItem(id: "hud_clean",  title: "HUD Minimal Denzel",    subtitle: "Guia visual iOS",      iconName: "square.grid.2x2.fill",        category: "Visual", isEnabled: true),
        DenzelFeatureItem(id: "tex_sakura", title: "Pack Texturas Retro",   subtitle: "Coleccion S1-S2",      iconName: "sparkles",                    category: "Texturas", isEnabled: true),
        DenzelFeatureItem(id: "ram_boost",  title: "Liberar RAM Fondo",     subtitle: "Cache iOS ligero",     iconName: "memorychip.fill",             category: "Sistema", isEnabled: true),
        DenzelFeatureItem(id: "gfx_smooth", title: "Gráficos Ultra Fluidez",subtitle: "Metal shader preset",  iconName: "bolt.fill",                   category: "Rendimiento", isEnabled: true),
        DenzelFeatureItem(id: "audio_3d",   title: "Perfil Audio Pasos",    subtitle: "Claridad direccional", iconName: "waveform",                    category: "Sistema", isEnabled: true),
        DenzelFeatureItem(id: "aim_assist", title: "Suavizado Tactil+",     subtitle: "Micro ajuste dedo",    iconName: "circle.dashed",               category: "Sensibilidad", isEnabled: true),
        DenzelFeatureItem(id: "bat_cool",   title: "Modo Baja Temperatura", subtitle: "Menos throttling",     iconName: "thermometer.low",             category: "Rendimiento", isEnabled: true),
        DenzelFeatureItem(id: "anti_lag",   title: "Estabilizador Frame",   subtitle: "0 tirones en squad",   iconName: "speedometer",                 category: "Rendimiento", isEnabled: true),
        DenzelFeatureItem(id: "sec_guard",  title: "Proteccion Sesion",     subtitle: "Estado seguro iOS",    iconName: "checkmark.shield.fill",       category: "Sistema", isEnabled: true),
        DenzelFeatureItem(id: "info_sync",  title: "Sync Info Denzel",      subtitle: "Discord y updates",    iconName: "icloud.fill",                 category: "Info", isEnabled: true)
    ]
}
