import ActivityKit
import Foundation
import SwiftUI

enum IslandTint: String, Codable, Hashable, CaseIterable, Identifiable {
    case mono
    case green
    case red
    case blue
    case orange
    case purple
    case yellow
    case pink
    case cyan

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .mono: return .white
        case .green: return .green
        case .red: return .red
        case .blue: return .blue
        case .orange: return .orange
        case .purple: return .purple
        case .yellow: return .yellow
        case .pink: return .pink
        case .cyan: return .cyan
        }
    }

    var displayColor: Color {
        self == .mono ? .primary : color
    }

    var displayName: String {
        switch self {
        case .mono: return "Trắng mặc định"
        case .green: return "Xanh lá"
        case .red: return "Đỏ"
        case .blue: return "Xanh dương"
        case .orange: return "Cam"
        case .purple: return "Tím"
        case .yellow: return "Vàng"
        case .pink: return "Hồng"
        case .cyan: return "Xanh ngọc"
        }
    }
}

enum IslandStyle: String, Codable, Hashable, CaseIterable, Identifiable {
    case call
    case music
    case timer
    case maps
    case recording
    case battery
    case transfer
    case system

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .call: return "Cuộc gọi (nút Nghe/Tắt)"
        case .music: return "Phát nhạc (sóng + nút phát)"
        case .timer: return "Hẹn giờ / Bấm giờ"
        case .maps: return "Bản đồ chỉ đường"
        case .recording: return "Ghi âm / Ghi màn hình"
        case .battery: return "Pin / Sạc / AirPods"
        case .transfer: return "Tiến trình (AirDrop / Đèn pin / Đơn)"
        case .system: return "Trạng thái hệ thống"
        }
    }
}

struct IslandAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var style: IslandStyle
        var title: String
        var subtitle: String
        var compactTrailing: String
        var iconName: String
        var tint: IslandTint
        var useLiveTimer: Bool
        var isCountdown: Bool
        var timerStartDate: Date
        var timerEndDate: Date
        var showProgress: Bool
        var progress: Double
    }

    var sessionTag: String
}
