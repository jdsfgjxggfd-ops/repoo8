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
        case .battery: return "Sạc pin / Pin yếu"
        case .airpods: return "AirPods (vòng tròn pin)"
        case .airdrop: return "AirDrop (vòng tròn tiến trình)"
        case .recording: return "Ghi âm / Ghi màn hình"
        case .maps: return "Bản đồ chỉ đường"
        case .status: return "Hệ thống (Định vị / Đèn pin / Face ID)"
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

        init(
            style: IslandStyle = .hotspot,
            title: String = "Điểm truy cập cá nhân",
            subtitle: String = "",
            compactTrailing: String = "",
            iconName: String = "personalhotspot",
            tint: IslandTint = .green,
            useLiveTimer: Bool = false,
            isCountdown: Bool = false,
            timerStartDate: Date = Date(),
            timerEndDate: Date = Date().addingTimeInterval(900),
            showProgress: Bool = false,
            progress: Double = 0.5
        ) {
            self.style = style
            self.title = title
            self.subtitle = subtitle
            self.compactTrailing = compactTrailing
            self.iconName = iconName
            self.tint = tint
            self.useLiveTimer = useLiveTimer
            self.isCountdown = isCountdown
            self.timerStartDate = timerStartDate
            self.timerEndDate = timerEndDate
            self.showProgress = showProgress
            self.progress = progress
        }

        enum CodingKeys: String, CodingKey {
            case style, title, subtitle, compactTrailing, iconName, tint
            case useLiveTimer, isCountdown, timerStartDate, timerEndDate
            case showProgress, progress
        }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            style = (try? c.decode(IslandStyle.self, forKey: .style)) ?? .hotspot
            title = (try? c.decode(String.self, forKey: .title)) ?? "Trạng thái"
            subtitle = (try? c.decode(String.self, forKey: .subtitle)) ?? ""
            compactTrailing = (try? c.decode(String.self, forKey: .compactTrailing)) ?? ""
            iconName = (try? c.decode(String.self, forKey: .iconName)) ?? "personalhotspot"
            tint = (try? c.decode(IslandTint.self, forKey: .tint)) ?? .green
            useLiveTimer = (try? c.decode(Bool.self, forKey: .useLiveTimer)) ?? false
            isCountdown = (try? c.decode(Bool.self, forKey: .isCountdown)) ?? false
            timerStartDate = (try? c.decode(Date.self, forKey: .timerStartDate)) ?? Date()
            timerEndDate = (try? c.decode(Date.self, forKey: .timerEndDate)) ?? Date().addingTimeInterval(900)
            showProgress = (try? c.decode(Bool.self, forKey: .showProgress)) ?? false
            progress = (try? c.decode(Double.self, forKey: .progress)) ?? 0.5
        }
    }

    var sessionTag: String
}
