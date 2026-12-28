#if DEBUG
import Foundation

/// Debug-only autopilot for recording App Store previews on the simulator.
/// Turned on with the launch argument `-previewDemo YES`; never compiled into Release.
enum PreviewDemo {
    static var isOn: Bool { UserDefaults.standard.bool(forKey: "previewDemo") }
    static var pageSeconds: Double {
        let value = UserDefaults.standard.double(forKey: "previewPageSeconds")
        return value > 0 ? value : 2.6
    }
    static var pages: Int {
        let value = UserDefaults.standard.integer(forKey: "previewPages")
        return value > 0 ? value : 5
    }
}
#endif
