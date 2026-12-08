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

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .mono: return .white
        case .green: return .green
        case .red: return .red
        case .blue: return .blue
        case .orange: return .orange
        case .purple: return .purple
        }
    }

    var displayColor: Color {
        self == .mono ? .primary : color
    }

    var displayName: String {
        switch self {
        case .mono: return "Mặc định"
        case .green: return "Xanh lá"
        case .red: return "Đỏ"
        case .blue: return "Xanh dương"
        case .orange: return "Cam"
        case .purple: return "Tím"
        }
    }
}

struct IslandAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var title: String
        var subtitle: String
        var compactTrailing: String
        var iconName: String
        var tint: IslandTint
        var useLiveTimer: Bool
        var timerStartDate: Date
        var showProgress: Bool
        var progress: Double
    }

    var sessionTag: String
}
