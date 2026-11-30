import SwiftUI

struct RootTabView: View {
    @EnvironmentObject private var store: DenzelStore

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch store.selectedTab {
                case 0:
                    HomeView()
                case 1:
                    RedesView()
                default:
                    FuncionesView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Floating Frosted Capsule Tab Bar matching screenshot bottom nav
            HStack(spacing: 4) {
                tabButton(index: 0, icon: "house.fill", title: "Inicio")
                tabButton(index: 1, icon: "globe", title: "Redes")
                tabButton(index: 2, icon: "slider.horizontal.3", title: "Funciones")
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial)
            .background(Color.white.opacity(0.65))
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(Color.black.opacity(0.08), lineWidth: 0.8)
            )
            .shadow(color: Color.black.opacity(0.10), radius: 14, x: 0, y: 6)
            .padding(.horizontal, 24)
            .padding(.bottom, 10)
        }
        .sheet(isPresented: $store.showSettingsSheet) {
            SettingsSheet()
                .environmentObject(store)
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
                    .font(.system(size: 16, weight: isSelected ? .bold : .medium))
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
                            .fill(Color.black.opacity(0.06))
                    }
                }
            )
        }
        .buttonStyle(.plain)
    }
}
