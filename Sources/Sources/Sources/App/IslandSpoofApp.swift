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

enum PresetCategory: String, CaseIterable, Identifiable {
    case system = "Hệ thống & Kết nối"
    case comm = "Liên lạc & Giải trí"
    case clock = "Đồng hồ & Ghi hình"
    case travel = "Di chuyển & Theo dõi"

    var id: String { rawValue }
}

struct IslandPreset: Identifiable {
    let id = UUID()
    let category: PresetCategory
    let name: String
    let style: IslandStyle
    let title: String
    let subtitle: String
    let compactTrailing: String
    let iconName: String
    let tint: IslandTint
    let useLiveTimer: Bool
    let isCountdown: Bool
    let countdownMinutes: Double
    let showProgress: Bool
    let progress: Double
}

@MainActor
final class IslandController: ObservableObject {
    @Published var style: IslandStyle = .hotspot
    @Published var title: String = "Điểm truy cập cá nhân"
    @Published var subtitle: String = "1 thiết bị đang kết nối"
    @Published var compactTrailing: String = ""
    @Published var iconName: String = "personalhotspot"
    @Published var tint: IslandTint = .green
    @Published var useLiveTimer: Bool = false
    @Published var isCountdown: Bool = false
    @Published var countdownMinutes: Double = 15
    @Published var showProgress: Bool = false
    @Published var progress: Double = 0.88
    @Published var autoActivateOnPreset: Bool = true
    @Published var isActive: Bool = false
    @Published var statusNote: String = "Chạm bất kỳ mẫu nào để bật ngay"

    private var currentActivity: Activity<IslandAttributes>?
    private var didRestore: Bool = false

    let presets: [IslandPreset] = [
        // Hệ thống & Kết nối
        IslandPreset(category: .system, name: "Điểm truy cập cá nhân", style: .hotspot, title: "Điểm truy cập cá nhân", subtitle: "1 thiết bị đang kết nối", compactTrailing: "", iconName: "personalhotspot", tint: .green, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),
        IslandPreset(category: .system, name: "Định vị đang chạy (GPS)", style: .status, title: "Dịch vụ định vị", subtitle: "Bản đồ đang dùng vị trí", compactTrailing: "", iconName: "location.fill", tint: .blue, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),
        IslandPreset(category: .system, name: "Đèn pin", style: .status, title: "Đèn pin", subtitle: "Đang bật", compactTrailing: "", iconName: "flashlight.on.fill", tint: .mono, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),
        IslandPreset(category: .system, name: "Face ID", style: .status, title: "Face ID", subtitle: "Đã xác thực", compactTrailing: "", iconName: "faceid", tint: .green, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),
        IslandPreset(category: .system, name: "Không làm phiền", style: .status, title: "Không làm phiền", subtitle: "Tập trung • Đang bật", compactTrailing: "", iconName: "moon.fill", tint: .purple, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),
        IslandPreset(category: .system, name: "Chế độ Im lặng", style: .status, title: "Im lặng", subtitle: "Đã tắt tiếng chuông", compactTrailing: "", iconName: "bell.slash.fill", tint: .red, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),
        IslandPreset(category: .system, name: "Chế độ Chuông", style: .status, title: "Chuông", subtitle: "Đã bật âm thanh", compactTrailing: "", iconName: "bell.fill", tint: .mono, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),
        IslandPreset(category: .system, name: "Đang sạc pin", style: .battery, title: "Đang sạc", subtitle: "Sạc pin được tối ưu hóa", compactTrailing: "", iconName: "bolt.fill", tint: .green, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0.96),
        IslandPreset(category: .system, name: "Pin yếu 10%", style: .battery, title: "Pin yếu", subtitle: "Còn lại 10% pin", compactTrailing: "", iconName: "battery.25percent", tint: .red, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0.10),
        IslandPreset(category: .system, name: "AirPods Pro", style: .airpods, title: "AirPods Pro", subtitle: "Đã kết nối", compactTrailing: "", iconName: "airpodspro", tint: .green, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0.88),
        IslandPreset(category: .system, name: "AirDrop", style: .airdrop, title: "AirDrop", subtitle: "Đang nhận 3 ảnh...", compactTrailing: "", iconName: "dot.radiowaves.left.and.right", tint: .blue, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: true, progress: 0.72),

        // Liên lạc & Giải trí
        IslandPreset(category: .comm, name: "Đang gọi điện", style: .call, title: "Mẹ", subtitle: "Di động • HD", compactTrailing: "", iconName: "phone.fill", tint: .green, useLiveTimer: true, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),
        IslandPreset(category: .comm, name: "Cuộc gọi đến", style: .call, title: "Mẹ", subtitle: "iPhone", compactTrailing: "", iconName: "phone.fill", tint: .green, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),
        IslandPreset(category: .comm, name: "Phát nhạc", style: .music, title: "Midnight City", subtitle: "M83 • Apple Music", compactTrailing: "", iconName: "music.note", tint: .pink, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: true, progress: 0.42),
        IslandPreset(category: .comm, name: "SharePlay", style: .call, title: "SharePlay", subtitle: "Đang xem cùng nhau", compactTrailing: "", iconName: "shareplay", tint: .green, useLiveTimer: true, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),

        // Đồng hồ & Ghi hình
        IslandPreset(category: .clock, name: "Ghi màn hình", style: .recording, title: "Ghi màn hình", subtitle: "Đang ghi màn hình", compactTrailing: "", iconName: "record.circle", tint: .red, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),
        IslandPreset(category: .clock, name: "Ghi âm", style: .recording, title: "Bản ghi mới", subtitle: "Ghi âm", compactTrailing: "", iconName: "waveform", tint: .orange, useLiveTimer: true, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),
        IslandPreset(category: .clock, name: "Hẹn giờ đếm ngược", style: .timer, title: "Hẹn giờ", subtitle: "Đang đếm ngược", compactTrailing: "", iconName: "timer", tint: .orange, useLiveTimer: true, isCountdown: true, countdownMinutes: 15, showProgress: false, progress: 0),
        IslandPreset(category: .clock, name: "Bấm giờ", style: .timer, title: "Bấm giờ", subtitle: "Đang chạy", compactTrailing: "", iconName: "stopwatch.fill", tint: .orange, useLiveTimer: true, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),

        // Di chuyển & Theo dõi
        IslandPreset(category: .travel, name: "Chỉ đường Bản đồ", style: .maps, title: "Rẽ phải", subtitle: "Đường Nguyễn Huệ", compactTrailing: "200m", iconName: "arrow.turn.up.right", tint: .mono, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),
        IslandPreset(category: .travel, name: "Chuyến bay", style: .transfer, title: "SGN → HAN", subtitle: "VN242 • Đúng giờ", compactTrailing: "45p", iconName: "airplane", tint: .cyan, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: true, progress: 0.62),
        IslandPreset(category: .travel, name: "Giao đồ ăn", style: .transfer, title: "Tài xế đang tới", subtitle: "Còn khoảng 6 phút", compactTrailing: "6p", iconName: "bag.fill", tint: .green, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: true, progress: 0.78)
    ]

    let quickIcons = [
        "personalhotspot", "location.fill", "record.circle", "flashlight.on.fill",
        "faceid", "moon.fill", "bell.slash.fill", "bell.fill",
        "bolt.fill", "airpodspro", "dot.radiowaves.left.and.right", "phone.fill",
        "music.note", "shareplay", "timer", "stopwatch.fill",
        "waveform", "arrow.turn.up.right", "airplane", "bag.fill"
    ]

    func restoreIfNeeded() {
        guard !didRestore else { return }
        didRestore = true
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }

        if let existing = Activity<IslandAttributes>.activities.first {
            currentActivity = existing
            isActive = true
            let s = existing.content.state
            style = s.style
            title = s.title
            subtitle = s.subtitle
            compactTrailing = s.compactTrailing
            iconName = s.iconName
            tint = s.tint
            useLiveTimer = s.useLiveTimer
            isCountdown = s.isCountdown
            showProgress = s.showProgress
            progress = s.progress
            statusNote = "Đang chạy trên Dynamic Island"
        }
    }

    func presets(in category: PresetCategory) -> [IslandPreset] {
        presets.filter { $0.category == category }
    }

    func applyPreset(_ preset: IslandPreset) {
        style = preset.style
        title = preset.title
        subtitle = preset.subtitle
        compactTrailing = preset.compactTrailing
        iconName = preset.iconName
        tint = preset.tint
        useLiveTimer = preset.useLiveTimer
        isCountdown = preset.isCountdown
        countdownMinutes = preset.countdownMinutes
        showProgress = preset.showProgress
        progress = preset.progress

        if autoActivateOnPreset || isActive {
            startOrUpdate()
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
            statusNote = "Đang hiển thị: \(title)"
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
        statusNote = "Đã đổi sang: \(title)"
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
        let now = Date()
        let end = now.addingTimeInterval(max(1, countdownMinutes) * 60)

        return IslandAttributes.ContentState(
            style: style,
            title: title.isEmpty ? "Trạng thái" : title,
            subtitle: subtitle,
            compactTrailing: compactTrailing,
            iconName: iconName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "sparkles" : iconName,
            tint: tint,
            useLiveTimer: useLiveTimer,
            isCountdown: isCountdown,
            timerStartDate: now,
            timerEndDate: end,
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

                    Toggle("Chạm mẫu là bật ngay", isOn: $controller.autoActivateOnPreset)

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

                ForEach(PresetCategory.allCases) { category in
                    Section(category.rawValue) {
                        ForEach(controller.presets(in: category)) { preset in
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
                                    if controller.title == preset.title && controller.iconName == preset.iconName && controller.style == preset.style {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.tint)
                                    }
                                }
                            }
                        }
                    }
                }

                Section("Tùy chỉnh chi tiết") {
                    Picker("Kiểu bố cục", selection: $controller.style) {
                        ForEach(IslandStyle.allCases) { item in
                            Text(item.displayName).tag(item)
                        }
                    }
                    TextField("Tiêu đề", text: $controller.title)
                    TextField("Phụ đề", text: $controller.subtitle)
                    TextField("Chữ góc phải (để trống = ẩn)", text: $controller.compactTrailing)
                    TextField("Tên SF Symbol", text: $controller.iconName)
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

                Section("Đồng hồ & Tiến trình") {
                    Toggle("Bật đồng hồ chạy thật", isOn: $controller.useLiveTimer)
                    Toggle("Đếm ngược (kiểu Hẹn giờ)", isOn: $controller.isCountdown)

                    if controller.isCountdown {
                        VStack(alignment: .leading, spacing: 6) {
                            LabeledContent("Số phút đếm ngược", value: "\(Int(controller.countdownMinutes)) phút")
                            Slider(value: $controller.countdownMinutes, in: 1...120, step: 1)
                        }
                    }

                    Toggle("Hiện thanh tiến trình", isOn: $controller.showProgress)

                    if controller.showProgress || controller.style == .battery || controller.style == .airpods || controller.style == .airdrop || controller.style == .music {
                        VStack(alignment: .leading, spacing: 6) {
                            LabeledContent("Mức phần trăm", value: "\(Int(controller.progress * 100))%")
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
            .task {
                controller.restoreIfNeeded()
            }
        }
    }

    private func haptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }
}
