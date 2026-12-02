import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

enum AppTab: Int, Hashable {
    case inicio = 0
    case servicios = 1
    case colaborar = 2
    case ayuda = 3
}

enum CollaborateSection {
    case voluntariado
    case donaciones
}

struct AppTabView: View {
    @Environment(SpeechService.self) private var speech: SpeechService?

    @State private var selectedTab: AppTab = .inicio
    @State private var collaborateSection: CollaborateSection = .voluntariado
    @State private var servicesPath: [ServicesRoute] = []
    @State private var collaboratePath: [CollaborateRoute] = []
    /// Pestaña y profundidad de la ruta de Servicios desde las que se abrió un recorrido
    /// (Donaciones o Ayuda). Solo existe mientras ese recorrido siga vigente.
    @State private var servicesReturn: ServicesReturn?
    /// Identifica la sesión vigente del orientador; al cambiar, el cuestionario empieza de cero.
    @State private var orientationSession = UUID()

    init() {
        #if canImport(UIKit)
        Self.configureTabBarAppearance()
        #endif
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab(value: AppTab.inicio) {
                NavigationStack {
                    HomeView(
                        onNecesitoAyuda: {
                            servicesPath = []
                            selectedTab = .servicios
                        },
                        onUnirmeAlEquipo: {
                            collaborateSection = .voluntariado
                            collaboratePath = []
                            selectedTab = .colaborar
                        },
                        onQuieroDonar: {
                            collaborateSection = .donaciones
                            collaboratePath = []
                            selectedTab = .colaborar
                        }
                    )
                }
                .withHiddenNavigationBar()
            } label: {
                tabLabel("Inicio", symbol: selectedTab == .inicio ? "house.fill" : "house")
            }

            Tab(value: AppTab.servicios) {
                ServicesFlowView(
                    path: $servicesPath,
                    servicesReturn: $servicesReturn,
                    orientationSession: $orientationSession,
                    onExitToHome: { selectedTab = .inicio },
                    onReturn: { selectedTab = $0 }
                )
            } label: {
                tabLabel("Servicios", symbol: "square.grid.2x2")
            }

            Tab(value: AppTab.colaborar) {
                CollaborateFlowView(
                    path: $collaboratePath,
                    section: $collaborateSection,
                    onExitToHome: { selectedTab = .inicio },
                    onConsultCenters: {
                        openServices(.centers(serviceId: nil, zone: nil), returningTo: .colaborar)
                    }
                )
            } label: {
                tabLabel("Colaborar", symbol: "hands.sparkles")
            }

            Tab(value: AppTab.ayuda) {
                NavigationStack {
                    HelpView(
                        onGuideTap: { openServices(.guide, returningTo: .ayuda) },
                        onViewCentersTap: {
                            openServices(.centers(serviceId: nil, zone: nil), returningTo: .ayuda)
                        },
                        onBack: { selectedTab = .inicio }
                    )
                }
                .withHiddenNavigationBar()
            } label: {
                tabLabel("Ayuda", symbol: selectedTab == .ayuda ? "questionmark.circle.fill" : "questionmark.circle")
            }
        }
        .tint(Color.cariRed)
        // La app solo tiene paleta clara: evita que la barra y su resaltado se vean oscuros.
        .preferredColorScheme(.light)
        #if os(iOS)
        .toolbarColorScheme(.light, for: .tabBar)
        #endif
        .onChange(of: selectedTab) { _, newTab in
            speech?.stop()
            // Al salir de Servicios, el regreso especial hacia otra pestaña deja de ser válido.
            if newTab != .servicios {
                servicesReturn = nil
            }
        }
        .onChange(of: servicesPath) { speech?.stop() }
        .onChange(of: collaboratePath) { speech?.stop() }
        .onChange(of: collaborateSection) { speech?.stop() }
    }

    /// Etiqueta de pestaña con el icono en rojo fijo: la barra del sistema no siempre
    /// respeta los colores de `UITabBarAppearance`.
    private func tabLabel(_ title: String, symbol: String) -> some View {
        Label {
            Text(title)
        } icon: {
            #if canImport(UIKit)
            Image(uiImage: Self.redTabIcon(symbol))
            #else
            Image(systemName: symbol)
            #endif
        }
    }

    /// Abre una ruta de Servicios sobre la ruta actual y recuerda la pestaña de origen,
    /// para que Atrás desde esa primera pantalla regrese a ella.
    private func openServices(_ route: ServicesRoute, returningTo origin: AppTab) {
        if route == .guide {
            if let existing = servicesPath.firstIndex(of: .guide) {
                servicesPath.removeSubrange(existing...)
            }
            orientationSession = UUID()
            servicesPath.append(route)
        } else if servicesPath.last != route {
            servicesPath.append(route)
        }
        servicesReturn = ServicesReturn(tab: origin, depth: servicesPath.count)
        selectedTab = .servicios
    }
}

#if canImport(UIKit)
extension AppTabView {
    /// Icono de pestaña ya dibujado en rojo. Al ser una imagen normal y no un símbolo,
    /// el sistema no lo vuelve a teñir con el color de las pestañas no seleccionadas.
    static func redTabIcon(_ symbol: String) -> UIImage {
        let configuration = UIImage.SymbolConfiguration(pointSize: 22, weight: .regular)
        guard let base = UIImage(systemName: symbol, withConfiguration: configuration) else {
            return UIImage()
        }
        let tinted = base.withTintColor(UIColor(Color.cariRed), renderingMode: .alwaysOriginal)
        let rendered = UIGraphicsImageRenderer(size: tinted.size).image { _ in
            tinted.draw(at: .zero)
        }
        return rendered.withRenderingMode(.alwaysOriginal)
    }

    /// Colores explícitos para todos los estados: los iconos siempre son rojos y las
    /// etiquetas siempre se leen sobre fondo blanco; la pestaña activa se distingue en negrita.
    static func configureTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color.cariBackground)
        appearance.shadowColor = UIColor(Color.cariBorder)

        let red = UIColor(Color.cariRed)
        let navy = UIColor(Color.cariNavy)

        let item = UITabBarItemAppearance()
        item.normal.iconColor = red
        item.normal.titleTextAttributes = [
            .foregroundColor: navy,
            .font: UIFont.systemFont(ofSize: 11, weight: .medium)
        ]
        item.selected.iconColor = red
        item.selected.titleTextAttributes = [
            .foregroundColor: red,
            .font: UIFont.systemFont(ofSize: 11, weight: .bold)
        ]

        appearance.stackedLayoutAppearance = item
        appearance.inlineLayoutAppearance = item
        appearance.compactInlineLayoutAppearance = item

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
        UITabBar.appearance().tintColor = red
        UITabBar.appearance().unselectedItemTintColor = red
    }
}
#endif

extension View {
    @ViewBuilder
    func withHiddenNavigationBar() -> some View {
        #if os(iOS)
        self.toolbar(.hidden, for: .navigationBar)
        #else
        self
        #endif
    }
}
