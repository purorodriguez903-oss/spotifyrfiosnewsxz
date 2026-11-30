import SwiftUI

struct RootTabView: View {
    @EnvironmentObject private var store: DenzelStore

    private var isDark: Bool { store.darkNeonTheme }
    private var bgCol: Color { isDark ? Color(red: 0.035, green: 0.039, blue: 0.055) : Color(red: 0.955, green: 0.957, blue: 0.969) }

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch store.selectedTab {
                case 0:
                    HomeView()
                case 1:
                    RolesView()
                case 2:
                    MembersView()
                case 3:
                    ChannelsView()
                default:
                    LivesView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            VStack(spacing: 0) {
                LinearGradient(
                    colors: [bgCol.opacity(0), bgCol.opacity(0.95)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 20)
                .allowsHitTesting(false)

                HStack(spacing: 2) {
                    tabButton(index: 0, icon: "house.fill", title: "Inicio")
                    tabButton(index: 1, icon: "tag.fill", title: "Roles")
                    tabButton(index: 2, icon: "person.3.fill", title: "Miembros")
                    tabButton(index: 3, icon: "number.square.fill", title: "Canales")
                    tabButton(index: 4, icon: "dot.radiowaves.left.and.right", title: "Lives")
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial)
                .background(isDark ? Color(red: 0.09, green: 0.10, blue: 0.14).opacity(0.85) : Color.white.opacity(0.82))
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(isDark ? Color(red: 0.92, green: 0.16, blue: 0.24).opacity(0.32) : Color.black.opacity(0.08), lineWidth: 0.9)
                )
                .shadow(color: Color.black.opacity(isDark ? 0.45 : 0.10), radius: 16, x: 0, y: 6)
                .padding(.horizontal, 14)
                .padding(.bottom, 10)
            }

            if !store.bannerToast.isEmpty {
                VStack {
                    Text(store.bannerToast)
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 9)
                        .background(Color(red: 0.92, green: 0.16, blue: 0.24).opacity(0.95))
                        .clipShape(Capsule())
                        .shadow(color: Color.black.opacity(0.25), radius: 8, x: 0, y: 4)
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
        .task {
            if store.isAuthenticated {
                store.startAutoSync()
                await store.refreshOverview()
            }
        }
    }

    private func tabButton(index: Int, icon: String, title: String) -> some View {
        let isSelected = (store.selectedTab == index)
        let activeFg = isDark ? Color(red: 0.98, green: 0.28, blue: 0.34) : Color(red: 0.08, green: 0.08, blue: 0.10)
        let idleFg = isDark ? Color.white.opacity(0.55) : Color(red: 0.48, green: 0.50, blue: 0.54)
        let activeBg = isDark ? Color(red: 0.92, green: 0.16, blue: 0.24).opacity(0.16) : Color.black.opacity(0.065)

        return Button(action: {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                store.selectedTab = index
            }
        }) {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 14.5, weight: isSelected ? .bold : .medium))
                Text(title)
                    .font(.system(size: 9.5, weight: isSelected ? .bold : .medium))
            }
            .foregroundColor(isSelected ? activeFg : idleFg)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .background(
                Group {
                    if isSelected {
                        Capsule().fill(activeBg)
                    }
                }
            )
        }
        .buttonStyle(.plain)
    }
}
