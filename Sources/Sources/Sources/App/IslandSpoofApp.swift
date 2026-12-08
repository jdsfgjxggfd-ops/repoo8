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

struct IslandPreset: Identifiable {
    let id = UUID()
    let name: String
    let title: String
    let subtitle: String
    let compactTrailing: String
    let iconName: String
    let tint: IslandTint
    let useLiveTimer: Bool
    let showProgress: Bool
    let progress: Double
}

@MainActor
final class IslandController: ObservableObject {
    @Published var title: String = "Đang gọi"
    @Published var subtitle: String = "Di động • HD"
    @Published var compactTrailing: String = "LIVE"
    @Published var iconName: String = "phone.fill"
    @Published var tint: IslandTint = .green
    @Published var useLiveTimer: Bool = true
    @Published var showProgress: Bool = false
    @Published var progress: Double = 0.65
    @Published var isActive: Bool = false
    @Published var statusNote: String = "Chưa kích hoạt"

    private var currentActivity: Activity<IslandAttributes>?

    let presets: [IslandPreset] = [
        IslandPreset(name: "Cuộc gọi", title: "Đang gọi", subtitle: "Di động • HD", compactTrailing: "", iconName: "phone.fill", tint: .green, useLiveTimer: true, showProgress: false, progress: 0),
        IslandPreset(name: "Ghi âm", title: "Đang ghi âm", subtitle: "Âm thanh hệ thống", compactTrailing: "REC", iconName: "waveform", tint: .red, useLiveTimer: true, showProgress: false, progress: 0),
        IslandPreset(name: "Tải xuống", title: "AirDrop", subtitle: "Đang nhận tệp...", compactTrailing: "72%", iconName: "arrow.down.circle.fill", tint: .blue, useLiveTimer: false, showProgress: true, progress: 0.72),
        IslandPreset(name: "Sạc nhanh", title: "Đang sạc", subtitle: "Tối ưu hóa pin", compactTrailing: "98%", iconName: "bolt.fill", tint: .green, useLiveTimer: false, showProgress: true, progress: 0.98),
        IslandPreset(name: "Chỉ đường", title: "Rẽ phải 200m", subtitle: "Apple Park Way", compactTrailing: "200m", iconName: "arrow.turn.up.right", tint: .mono, useLiveTimer: false, showProgress: false, progress: 0),
        IslandPreset(name: "Phát nhạc", title: "Midnight City", subtitle: "M83 • Lossless", compactTrailing: "3:14", iconName: "music.note", tint: .purple, useLiveTimer: false, showProgress: true, progress: 0.45)
    ]

    let quickIcons = [
        "phone.fill", "waveform", "bolt.fill", "arrow.down.circle.fill",
        "location.fill", "music.note", "lock.shield.fill", "wifi",
        "airplane", "eye.fill", "gamecontroller.fill", "sparkles"
    ]

    init() {
        if let existing = Activity<IslandAttributes>.activities.first {
            currentActivity = existing
            isActive = true
            let s = existing.content.state
            title = s.title
            subtitle = s.subtitle
            compactTrailing = s.compactTrailing
            iconName = s.iconName
            tint = s.tint
            useLiveTimer = s.useLiveTimer
            showProgress = s.showProgress
            progress = s.progress
            statusNote = "Đang chạy trên Dynamic Island"
        }
    }

    func applyPreset(_ preset: IslandPreset) {
        title = preset.title
        subtitle = preset.subtitle
        compactTrailing = preset.compactTrailing
        iconName = preset.iconName
        tint = preset.tint
        useLiveTimer = preset.useLiveTimer
        showProgress = preset.showProgress
        progress = preset.progress
        if isActive {
            Task { await update() }
        }
    }

    func startOrUpdate() {
        Task {
            if isActive { await update() } else { await start() }
        }
    }

    func start() async {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            statusNote = "Hãy bật Hoạt động trực tiếp trong Cài đặt iPhone"
            return
        }

        await stopAll()

        let attributes = IslandAttributes(sessionTag: UUID().uuidString)
        let content = ActivityContent(state: buildState(), staleDate: nil)

        do {
            currentActivity = try Activity<IslandAttributes>.request(
                attributes: attributes,
                content: content,
                pushType: nil
            )
            isActive = true
            statusNote = "Đã bật trên Dynamic Island"
        } catch {
            isActive = false
            statusNote = "Lỗi: \(error.localizedDescription)"
        }
    }

    func update() async {
        guard let activity = currentActivity ?? Activity<IslandAttributes>.activities.first else {
            await start()
            return
        }
        let content = ActivityContent(state: buildState(), staleDate: nil)
        await activity.update(content)
        statusNote = "Đã cập nhật tức thì"
    }

    func stopAll() async {
        let emptyContent: ActivityContent<IslandAttributes.ContentState>? = nil
        for activity in Activity<IslandAttributes>.activities {
            await activity.end(emptyContent, dismissalPolicy: .immediate)
        }
        currentActivity = nil
        isActive = false
        statusNote = "Đã tắt Dynamic Island"
    }

    private func buildState() -> IslandAttributes.ContentState {
        let trailing = showProgress && !useLiveTimer && compactTrailing.isEmpty
            ? "\(Int(progress * 100))%"
            : compactTrailing

        return IslandAttributes.ContentState(
            title: title.isEmpty ? "Trạng thái" : title,
            subtitle: subtitle,
            compactTrailing: trailing,
            iconName: iconName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "sparkles" : iconName,
            tint: tint,
            useLiveTimer: useLiveTimer,
            timerStartDate: Date(),
            showProgress: showProgress,
            progress: progress
        )
    }
}

struct ContentView: View {
    @StateObject private var controller = IslandController()

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent("Trạng thái") {
                        Text(controller.isActive ? "Đang bật" : "Đang tắt")
                            .foregroundStyle(controller.isActive ? .green : .secondary)
                    }

                    Button {
                        haptic(.medium)
                        controller.startOrUpdate()
                    } label: {
                        Label(
                            controller.isActive ? "Cập nhật Dynamic Island" : "Bật Dynamic Island",
                            systemImage: controller.isActive ? "arrow.triangle.2.circlepath" : "play.fill"
                        )
                    }

                    if controller.isActive {
                        Button(role: .destructive) {
                            haptic(.light)
                            Task { await controller.stopAll() }
                        } label: {
                            Label("Tắt Dynamic Island", systemImage: "stop.fill")
                        }
                    }
                } footer: {
                    Text(controller.statusNote)
                }

                Section("Mẫu nhanh") {
                    ForEach(controller.presets) { preset in
                        Button {
                            haptic(.light)
                            controller.applyPreset(preset)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: preset.iconName)
                                    .foregroundStyle(preset.tint.displayColor)
                                    .frame(width: 24)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(preset.name)
                                        .foregroundStyle(.primary)
                                    Text(preset.title)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                if controller.title == preset.title && controller.iconName == preset.iconName {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.tint)
                                }
                            }
                        }
                    }
                }

                Section("Nội dung hiển thị") {
                    TextField("Tiêu đề (khi mở rộng)", text: $controller.title)
                    TextField("Phụ đề", text: $controller.subtitle)
                    TextField("Chữ góc phải khi thu gọn", text: $controller.compactTrailing)
                    TextField("Tên SF Symbol (vd: phone.fill)", text: $controller.iconName)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                Section("Biểu tượng & Màu sắc") {
                    LabeledContent("Chọn nhanh icon") {
                        Menu {
                            ForEach(controller.quickIcons, id: \.self) { symbol in
                                Button {
                                    haptic(.light)
                                    controller.iconName = symbol
                                } label: {
                                    Label(symbol, systemImage: symbol)
                                }
                            }
                        } label: {
                            Label(controller.iconName, systemImage: controller.iconName)
                        }
                    }

                    Picker("Màu nhấn", selection: $controller.tint) {
                        ForEach(IslandTint.allCases) { item in
                            Text(item.displayName).tag(item)
                        }
                    }
                }

                Section("Tùy chọn") {
                    Toggle("Đếm giờ chạy thật (Live Timer)", isOn: $controller.useLiveTimer)
                    Toggle("Hiện thanh tiến trình", isOn: $controller.showProgress)

                    if controller.showProgress {
                        VStack(alignment: .leading, spacing: 6) {
                            LabeledContent("Tiến trình", value: "\(Int(controller.progress * 100))%")
                            Slider(value: $controller.progress, in: 0...1)
                        }
                    }
                }
            }
            .navigationTitle("IslandSpoof")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(controller.isActive ? "Cập nhật" : "Bật") {
                        haptic(.medium)
                        controller.startOrUpdate()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private func haptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }
}
