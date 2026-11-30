import SwiftUI
import UniformTypeIdentifiers

struct RootTabView: View {
    @EnvironmentObject private var store: DenzelStore

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch store.selectedTab {
                case 0:
                    HomeView()
                case 1:
                    Archivos31View()
                case 2:
                    FuncionesView()
                default:
                    RedesView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Bottom subtle fade + Floating Frosted Capsule Tab Bar
            VStack(spacing: 0) {
                LinearGradient(
                    colors: [
                        Color(red: 0.955, green: 0.957, blue: 0.969).opacity(0),
                        Color(red: 0.955, green: 0.957, blue: 0.969).opacity(0.92)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 18)
                .allowsHitTesting(false)

                HStack(spacing: 4) {
                    tabButton(index: 0, icon: "house.fill", title: "Inicio")
                    tabButton(index: 1, icon: "folder.fill", title: "Archivos")
                    tabButton(index: 2, icon: "slider.horizontal.3", title: "Funciones")
                    tabButton(index: 3, icon: "globe", title: "Redes")
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial)
                .background(Color.white.opacity(0.75))
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(Color.black.opacity(0.08), lineWidth: 0.8)
                )
                .shadow(color: Color.black.opacity(0.10), radius: 14, x: 0, y: 6)
                .padding(.horizontal, 20)
                .padding(.bottom, 10)
            }

            if !store.bannerToast.isEmpty {
                VStack {
                    Text(store.bannerToast)
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 9)
                        .background(Color.black.opacity(0.88))
                        .clipShape(Capsule())
                        .shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: 4)
                        .padding(.top, 52)
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .sheet(isPresented: $store.showSettingsSheet) {
            SettingsSheet()
                .environmentObject(store)
        }
        .fileImporter(
            isPresented: $store.showFileImporter,
            allowedContentTypes: [.item, .data, .content],
            allowsMultipleSelection: true
        ) { result in
            if case .success(let urls) = result {
                store.importPickedURLs(urls)
            }
        }
    }

    private func tabButton(index: Int, icon: String, title: String) -> some View {
        let isSelected = (store.selectedTab == index)
        return Button(action: {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                store.selectedTab = index
            }
        }) {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: isSelected ? .bold : .medium))
                Text(title)
                    .font(.system(size: 10, weight: isSelected ? .bold : .medium))
            }
            .foregroundColor(isSelected ? Color(red: 0.08, green: 0.08, blue: 0.10) : Color(red: 0.48, green: 0.50, blue: 0.54))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .background(
                Group {
                    if isSelected {
                        Capsule()
                            .fill(Color.black.opacity(0.065))
                    }
                }
            )
        }
        .buttonStyle(.plain)
    }
}
