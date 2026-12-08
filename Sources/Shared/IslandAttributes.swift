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
        case .green: return Color(red: 0.19, green: 0.82, blue: 0.35)
        case .red: return Color(red: 1.00, green: 0.27, blue: 0.23)
        case .blue: return Color(red: 0.04, green: 0.52, blue: 1.00)
        case .orange: return Color(red: 1.00, green: 0.62, blue: 0.04)
        case .purple: return Color(red: 0.75, green: 0.35, blue: 0.95)
        case .yellow: return Color(red: 1.00, green: 0.84, blue: 0.04)
        case .pink: return Color(red: 1.00, green: 0.22, blue: 0.37)
        case .cyan: return Color(red: 0.39, green: 0.82, blue: 1.00)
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
    case hotspot
    case call
    case music
    case timer
    case battery
    case airpods
    case airdrop
    case recording
    case maps
    case status
    case transfer

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .hotspot: return "Điểm truy cập cá nhân"
        case .call: return "Cuộc gọi (sóng + nút Nghe/Tắt)"
        case .music: return "Phát nhạc (bìa + sóng + điều khiển)"
        case .timer: return "Hẹn giờ / Bấm giờ"
        case .battery: return "Sạc pin / Pin yếu (viên pin ngang)"
        case .airpods: return "AirPods (vòng tròn pin)"
        case .airdrop: return "AirDrop (vòng tròn tiến trình)"
        case .recording: return "Ghi âm / Ghi màn hình"
        case .maps: return "Bản đồ chỉ đường"
        case .status: return "Hệ thống (Im lặng / Đèn pin / Face ID)"
        case .transfer: return "Theo dõi (Chuyến bay / Giao hàng)"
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
