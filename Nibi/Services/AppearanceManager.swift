import SwiftUI

enum AppearanceMode: String, CaseIterable, Identifiable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"
    case auto = "Auto (Time)"

    var id: String { rawValue }
}

@Observable
final class AppearanceManager {

    var mode: AppearanceMode {
        didSet {
            UserDefaults.standard.set(mode.rawValue, forKey: "nibi_appearance_mode")
            applyAppearance()
        }
    }

    var resolvedColorScheme: ColorScheme? {
        switch mode {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        case .auto: return isEveningTime ? .dark : .light
        }
    }

    private var timer: Timer?

    var isEveningTime: Bool {
        let hour = Calendar.current.component(.hour, from: Date())
        return hour >= 20 || hour < 6
    }

    init() {
        let saved = UserDefaults.standard.string(forKey: "nibi_appearance_mode") ?? "System"
        self.mode = AppearanceMode(rawValue: saved) ?? .system
        startTimer()
    }

    func applyAppearance() {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return }
        for window in windowScene.windows {
            switch mode {
            case .system:
                window.overrideUserInterfaceStyle = .unspecified
            case .light:
                window.overrideUserInterfaceStyle = .light
            case .dark:
                window.overrideUserInterfaceStyle = .dark
            case .auto:
                window.overrideUserInterfaceStyle = isEveningTime ? .dark : .light
            }
        }
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            guard let self, self.mode == .auto else { return }
            DispatchQueue.main.async {
                self.applyAppearance()
            }
        }
    }
}
