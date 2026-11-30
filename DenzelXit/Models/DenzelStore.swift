import Foundation
import SwiftUI
import UIKit

struct DenzelFeatureItem: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let iconName: String
    let category: String
    var isEnabled: Bool
}

struct LoadedModuleFile: Identifiable, Codable, Hashable {
    let id: String
    let fileName: String
    let fileExtension: String
    let sizeText: String
    let routePath: String
    let addedAt: String
    var isRunning: Bool
}

@MainActor
final class DenzelStore: ObservableObject {
    static let validUsername = "denzel negro"
    static let validPassword = "anal"

    @AppStorage("denzel_saved_auth") private var savedAuth: Bool = false
    @AppStorage("denzel_saved_user") var loggedUsername: String = "denzel negro"
    @AppStorage("denzel_features_json") private var storedFeaturesJson: String = ""
    @AppStorage("denzel_files_json") private var storedFilesJson: String = ""
    @AppStorage("denzel_route_path") var customRoutePath: String = "/Documents/DenzelXit/3105/"
    @AppStorage("denzel_bg_enabled") var backgroundModeEnabled: Bool = true
    @AppStorage("denzel_dark_theme") var darkNeonTheme: Bool = true
    @AppStorage("denzel_sensi_general") var sensiGeneral: Double = 185
    @AppStorage("denzel_sensi_reddot") var sensiRedDot: Double = 178
    @AppStorage("denzel_dpi_level") var dpiTarget: Double = 120

    @Published var isAuthenticated: Bool = false
    @Published var selectedTab: Int = 0
    @Published var showSettingsSheet: Bool = false
    @Published var showFileImporter: Bool = false
    @Published var cleanerStatus: String = "Listo"
    @Published var isCleaned: Bool = false
    @Published var bannerToast: String = ""
    @Published var backgroundHeartbeatSeconds: Int = 0

    @Published var features: [DenzelFeatureItem] = [] {
        didSet { saveFeatures() }
    }

    @Published var importedFiles: [LoadedModuleFile] = [] {
        didSet { saveFiles() }
    }

    private var bgTaskId: UIBackgroundTaskIdentifier = .invalid
    private var bgTimer: Timer?

    init() {
        self.isAuthenticated = savedAuth
        loadFeatures()
        loadFiles()
        ensureDirectoryExists()
    }

    var activeFeaturesCount: Int {
        features.filter { $0.isEnabled }.count
    }

    var activeFilesCount: Int {
        importedFiles.filter { $0.isRunning }.count
    }

    var installedPreviewFeatures: [DenzelFeatureItem] {
        Array(features.prefix(4))
    }

    var localFolderURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return docs.appendingPathComponent("3105", isDirectory: true)
    }

    func ensureDirectoryExists() {
        try? FileManager.default.createDirectory(at: localFolderURL, withIntermediateDirectories: true)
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
        endBackgroundKeepAlive()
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

    func toggleFileRunning(id: String) {
        guard let idx = importedFiles.firstIndex(where: { $0.id == id }) else { return }
        importedFiles[idx].isRunning.toggle()
        let f = importedFiles[idx]
        showBanner(f.isRunning ? "Iniciado: \(f.fileName)" : "Detenido: \(f.fileName)")
    }

    func startAllFiles() {
        for i in importedFiles.indices {
            importedFiles[i].isRunning = true
        }
        showBanner("Todos los archivos iniciados (\(importedFiles.count))")
    }

    func stopAllFiles() {
        for i in importedFiles.indices {
            importedFiles[i].isRunning = false
        }
        showBanner("Archivos detenidos")
    }

    func removeFile(id: String) {
        importedFiles.removeAll { $0.id == id }
    }

    func importPickedURLs(_ urls: [URL]) {
        ensureDirectoryExists()
        for url in urls {
            let scoped = url.startAccessingSecurityScopedResource()
            defer {
                if scoped { url.stopAccessingSecurityScopedResource() }
            }
            let name = url.lastPathComponent
            let ext = url.pathExtension.isEmpty ? "3105" : url.pathExtension
            let dest = localFolderURL.appendingPathComponent(name)
            try? FileManager.default.removeItem(at: dest)
            try? FileManager.default.copyItem(at: url, to: dest)

            let bytes = (try? FileManager.default.attributesOfItem(atPath: dest.path)[.size] as? NSNumber)?.int64Value ?? 0
            let sizeStr = ByteCountFormatter.string(fromByteCount: bytes > 0 ? bytes : 98508, countStyle: .file)

            let formatter = DateFormatter()
            formatter.dateFormat = "HH:mm"
            let nowStr = formatter.string(from: Date())

            let item = LoadedModuleFile(
                id: UUID().uuidString,
                fileName: name,
                fileExtension: ".\(ext)",
                sizeText: sizeStr,
                routePath: "\(customRoutePath)\(name)",
                addedAt: nowStr,
                isRunning: true
            )
            if let existingIdx = importedFiles.firstIndex(where: { $0.fileName == name }) {
                importedFiles[existingIdx] = item
            } else {
                importedFiles.insert(item, at: 0)
            }
            showBanner("Cargado e iniciado: \(name)")
        }
    }

    func runCleaner() {
        URLCache.shared.removeAllCachedResponses()
        isCleaned = true
        cleanerStatus = "Limpio ✓"
        showBanner("Caché de DENZEL XIT limpiada")
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak self] in
            self?.cleanerStatus = "Listo"
            self?.isCleaned = false
        }
    }

    func showBanner(_ message: String) {
        bannerToast = message
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) { [weak self] in
            if self?.bannerToast == message {
                self?.bannerToast = ""
            }
        }
    }

    func handleScenePhaseChange(_ phase: ScenePhase) {
        switch phase {
        case .background:
            if backgroundModeEnabled {
                beginBackgroundKeepAlive()
            }
        case .active:
            endBackgroundKeepAlive()
        default:
            break
        }
    }

    private func beginBackgroundKeepAlive() {
        guard bgTaskId == .invalid else { return }
        bgTaskId = UIApplication.shared.beginBackgroundTask(withName: "DenzelXitBackgroundKeepAlive") { [weak self] in
            Task { @MainActor in
                self?.endBackgroundKeepAlive()
            }
        }
        bgTimer?.invalidate()
        bgTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.backgroundHeartbeatSeconds += 1
            }
        }
    }

    private func endBackgroundKeepAlive() {
        bgTimer?.invalidate()
        bgTimer = nil
        if bgTaskId != .invalid {
            UIApplication.shared.endBackgroundTask(bgTaskId)
            bgTaskId = .invalid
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

    private func loadFiles() {
        if !storedFilesJson.isEmpty,
           let data = storedFilesJson.data(using: .utf8),
           let decoded = try? JSONDecoder().decode([LoadedModuleFile].self, from: data),
           !decoded.isEmpty {
            importedFiles = decoded
            return
        }
        importedFiles = Self.defaultModuleFiles
    }

    private func saveFiles() {
        guard let data = try? JSONEncoder().encode(importedFiles),
              let json = String(data: data, encoding: .utf8) else { return }
        storedFilesJson = json
    }

    static let defaultModuleFiles: [LoadedModuleFile] = [
        LoadedModuleFile(
            id: "edwin_3105",
            fileName: "EdwinModsV4.3105",
            fileExtension: ".3105",
            sizeText: "96.20 KB",
            routePath: "/Documents/DenzelXit/3105/EdwinModsV4.3105",
            addedAt: "Listo",
            isRunning: true
        ),
        LoadedModuleFile(
            id: "denzel_pack_31",
            fileName: "DenzelSensibilidad.31",
            fileExtension: ".31",
            sizeText: "42.80 KB",
            routePath: "/Documents/DenzelXit/3105/DenzelSensibilidad.31",
            addedAt: "Listo",
            isRunning: false
        )
    ]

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
        DenzelFeatureItem(id: "gfx_smooth", title: "Graficos Ultra Fluidez",subtitle: "Metal shader preset",  iconName: "bolt.fill",                   category: "Rendimiento", isEnabled: true),
        DenzelFeatureItem(id: "audio_3d",   title: "Perfil Audio Pasos",    subtitle: "Claridad direccional", iconName: "waveform",                    category: "Sistema", isEnabled: true),
        DenzelFeatureItem(id: "aim_assist", title: "Suavizado Tactil+",     subtitle: "Micro ajuste dedo",    iconName: "circle.dashed",               category: "Sensibilidad", isEnabled: true),
        DenzelFeatureItem(id: "bat_cool",   title: "Modo Baja Temperatura", subtitle: "Menos throttling",     iconName: "thermometer.low",             category: "Rendimiento", isEnabled: true),
        DenzelFeatureItem(id: "anti_lag",   title: "Estabilizador Frame",   subtitle: "0 tirones en squad",   iconName: "speedometer",                 category: "Rendimiento", isEnabled: true),
        DenzelFeatureItem(id: "sec_guard",  title: "Proteccion Sesion",     subtitle: "Estado seguro iOS",    iconName: "checkmark.shield.fill",       category: "Sistema", isEnabled: true),
        DenzelFeatureItem(id: "info_sync",  title: "Sync Info Denzel",      subtitle: "Discord y updates",    iconName: "icloud.fill",                 category: "Info", isEnabled: true)
    ]
}
