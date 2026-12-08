import ActivityKit
import SwiftUI
import UIKit

@main
struct IslandSpoofApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct QuickPreset: Identifiable {
    let id = UUID()
    let name: String
    let style: IslandStyle
    let title: String
    let subtitle: String
    let compactTrailing: String
    let iconName: String
    let tint: IslandTint
    let useLiveTimer: Bool
    let isCountdown: Bool
    let progress: Double
}

@MainActor
final class SimpleIslandController: ObservableObject {
    @Published var isActive: Bool = false
    @Published var statusNote: String = "Bấm 1 nút là hiện ngay trên Dynamic Island"

    let presets: [QuickPreset] = [
        QuickPreset(name: "Điểm truy cập cá nhân", style: .hotspot, title: "Điểm truy cập cá nhân", subtitle: "1 thiết bị đang kết nối", compactTrailing: "", iconName: "personalhotspot", tint: .green, useLiveTimer: false, isCountdown: false, progress: 0),
        QuickPreset(name: "Định vị đang chạy", style: .status, title: "Dịch vụ định vị", subtitle: "Đang sử dụng vị trí", compactTrailing: "", iconName: "location.fill", tint: .blue, useLiveTimer: false, isCountdown: false, progress: 0),
        QuickPreset(name: "Ghi màn hình", style: .recording, title: "Ghi màn hình", subtitle: "Đang ghi", compactTrailing: "", iconName: "record.circle", tint: .red, useLiveTimer: false, isCountdown: false, progress: 0),
        QuickPreset(name: "Đang gọi điện", style: .call, title: "Mẹ", subtitle: "Di động • HD", compactTrailing: "", iconName: "phone.fill", tint: .green, useLiveTimer: true, isCountdown: false, progress: 0),
        QuickPreset(name: "Phát nhạc", style: .music, title: "Midnight City", subtitle: "M83 • Apple Music", compactTrailing: "", iconName: "music.note", tint: .pink, useLiveTimer: false, isCountdown: false, progress: 0.45),
        QuickPreset(name: "AirPods Pro", style: .airpods, title: "AirPods Pro", subtitle: "Đã kết nối", compactTrailing: "", iconName: "airpodspro", tint: .green, useLiveTimer: false, isCountdown: false, progress: 0.88),
        QuickPreset(name: "Đang sạc pin", style: .battery, title: "Đang sạc", subtitle: "Sạc pin được tối ưu hóa", compactTrailing: "", iconName: "bolt.fill", tint: .green, useLiveTimer: false, isCountdown: false, progress: 0.96),
        QuickPreset(name: "Hẹn giờ 15 phút", style: .timer, title: "Hẹn giờ", subtitle: "Đang đếm ngược", compactTrailing: "", iconName: "timer", tint: .orange, useLiveTimer: true, isCountdown: true, progress: 0)
    ]

    func start(_ preset: QuickPreset) async {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            statusNote = "Hãy bật Hoạt động trực tiếp trong Cài đặt iPhone"
            return
        }

        await stopAll(silent: true)

        let now = Date()
        let state = IslandAttributes.ContentState(
            style: preset.style,
            title: preset.title,
            subtitle: preset.subtitle,
            compactTrailing: preset.compactTrailing,
            iconName: preset.iconName,
            tint: preset.tint,
            useLiveTimer: preset.useLiveTimer,
            isCountdown: preset.isCountdown,
            timerStartDate: now,
            timerEndDate: now.addingTimeInterval(15 * 60),
            showProgress: preset.style == .music,
            progress: preset.progress
        )

        do {
            _ = try Activity<IslandAttributes>.request(
                attributes: IslandAttributes(sessionTag: UUID().uuidString),
                content: ActivityContent(state: state, staleDate: nil),
                pushType: nil
            )
            isActive = true
            statusNote = "Đang bật: \(preset.name)"
        } catch {
            isActive = false
            statusNote = "Lỗi: \(error.localizedDescription)"
        }
    }

    func stopAll(silent: Bool = false) async {
        let empty: ActivityContent<IslandAttributes.ContentState>? = nil
        for activity in Activity<IslandAttributes>.activities {
            await activity.end(empty, dismissalPolicy: .immediate)
        }
        isActive = false
        if !silent {
            statusNote = "Đã tắt Dynamic Island"
        }
    }
}

struct ContentView: View {
    @StateObject private var controller = SimpleIslandController()

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        if let hotspot = controller.presets.first {
                            Task { await controller.start(hotspot) }
                        }
                    } label: {
                        Label("Bật Điểm truy cập cá nhân", systemImage: "personalhotspot")
                            .font(.headline)
                            .foregroundStyle(.green)
                    }

                    Button(role: .destructive) {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        Task { await controller.stopAll() }
                    } label: {
                        Label("Tắt Dynamic Island", systemImage: "stop.fill")
                    }
                } footer: {
                    Text(controller.statusNote)
                }

                Section("Các mẫu nhanh khác") {
                    ForEach(controller.presets.dropFirst()) { preset in
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            Task { await controller.start(preset) }
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: preset.iconName)
                                    .foregroundStyle(preset.tint.displayColor)
                                    .frame(width: 24)
                                Text(preset.name)
                                    .foregroundStyle(.primary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("IslandSpoof")
        }
    }
}
