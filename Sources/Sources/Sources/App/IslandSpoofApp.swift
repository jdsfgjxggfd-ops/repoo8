import ActivityKit
import AVFoundation
import CallKit
import CoreLocation
import MediaPlayer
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

// MARK: - Native Apple System Indicators (CoreLocation / Audio / Now Playing / CallKit)

final class NativeIslandManager: NSObject, ObservableObject, CLLocationManagerDelegate, CXProviderDelegate {
    @Published var isLocationActive: Bool = false
    @Published var isMusicActive: Bool = false
    @Published var isMicActive: Bool = false
    @Published var isCallActive: Bool = false
    @Published var musicTitle: String = "Midnight City"
    @Published var musicArtist: String = "M83"
    @Published var callerName: String = "Mẹ"
    @Published var nativeNote: String = "Bật rồi vuốt ra Màn hình chính để thấy hàng gốc Apple"

    private var locationManager: CLLocationManager?
    private var pendingLocationStart: Bool = false
    private var audioPlayer: AVAudioPlayer?
    private var audioRecorder: AVAudioRecorder?
    private var callProvider: CXProvider?
    private let callController = CXCallController()
    private var activeCallUUID: UUID?
    private var remoteCommandsConfigured: Bool = false

    // 1. Mũi tên xanh Định vị (giữ nguyên vạch sóng SIM)
    func toggleNativeLocation() {
        if isLocationActive {
            stopNativeLocation()
        } else {
            startNativeLocation()
        }
    }

    private func startNativeLocation() {
        let manager = locationManager ?? CLLocationManager()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyThreeKilometers
        manager.distanceFilter = 1000
        manager.pausesLocationUpdatesAutomatically = false
        locationManager = manager

        let status = manager.authorizationStatus
        switch status {
        case .notDetermined:
            pendingLocationStart = true
            manager.requestWhenInUseAuthorization()
            nativeNote = "Hãy chọn 'Cho phép khi dùng ứng dụng' rồi vuốt ra Màn hình chính"
        case .authorizedWhenInUse, .authorizedAlways:
            beginLocationIndicator(manager)
        default:
            nativeNote = "Vào Cài đặt → IslandSpoof → Vị trí → chọn 'Khi dùng ứng dụng'"
        }
    }

    private func beginLocationIndicator(_ manager: CLLocationManager) {
        let bgModes = Bundle.main.object(forInfoDictionaryKey: "UIBackgroundModes") as? [String] ?? []
        if bgModes.contains("location") {
            manager.allowsBackgroundLocationUpdates = true
            manager.showsBackgroundLocationIndicator = true
        }
        manager.startUpdatingLocation()
        DispatchQueue.main.async {
            self.isLocationActive = true
            self.nativeNote = "Đang bật Định vị xanh — vuốt ra Màn hình chính để xem"
        }
    }

    func stopNativeLocation() {
        pendingLocationStart = false
        locationManager?.stopUpdatingLocation()
        locationManager?.allowsBackgroundLocationUpdates = false
        locationManager?.showsBackgroundLocationIndicator = false
        DispatchQueue.main.async {
            self.isLocationActive = false
            self.nativeNote = "Đã tắt Định vị xanh"
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        if pendingLocationStart && (status == .authorizedWhenInUse || status == .authorizedAlways) {
            pendingLocationStart = false
            beginLocationIndicator(manager)
        } else if pendingLocationStart && (status == .denied || status == .restricted) {
            pendingLocationStart = false
            DispatchQueue.main.async {
                self.nativeNote = "Chưa cấp quyền Vị trí — hãy bật trong Cài đặt iPhone"
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {}

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}

    // 2. Phát nhạc gốc Apple (Now Playing)
    func toggleNativeMusic() {
        if isMusicActive {
            stopNativeMusic()
        } else {
            startNativeMusic()
        }
    }

    private func startNativeMusic() {
        if isMicActive { stopNativeMic() }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)

            let url = try makeSilentWavURL()
            let player = try AVAudioPlayer(contentsOf: url)
            player.numberOfLoops = -1
            player.volume = 1.0
            player.prepareToPlay()
            player.play()
            audioPlayer = player

            setupRemoteCommandsIfNeeded()
            updateNowPlayingInfo()

            DispatchQueue.main.async {
                self.isMusicActive = true
                self.nativeNote = "Đang bật Phát nhạc gốc — vuốt ra Màn hình chính để xem"
            }
        } catch {
            DispatchQueue.main.async {
                self.nativeNote = "Lỗi phát nhạc nền: \(error.localizedDescription)"
            }
        }
    }

    func updateNowPlayingInfo() {
        let artwork = MPMediaItemArtwork(boundsSize: CGSize(width: 300, height: 300)) { size in
            UIGraphicsImageRenderer(size: size).image { ctx in
                let colors = [
                    UIColor(red: 1.0, green: 0.22, blue: 0.37, alpha: 1).cgColor,
                    UIColor(red: 0.45, green: 0.18, blue: 0.90, alpha: 1).cgColor
                ] as CFArray
                if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1]) {
                    ctx.cgContext.drawLinearGradient(
                        gradient,
                        start: .zero,
                        end: CGPoint(x: size.width, y: size.height),
                        options: []
                    )
                }
                let config = UIImage.SymbolConfiguration(pointSize: 120, weight: .semibold)
                if let note = UIImage(systemName: "music.note", withConfiguration: config)?.withTintColor(.white, renderingMode: .alwaysOriginal) {
                    let rect = CGRect(
                        x: (size.width - note.size.width) / 2,
                        y: (size.height - note.size.height) / 2,
                        width: note.size.width,
                        height: note.size.height
                    )
                    note.draw(in: rect)
                }
            }
        }

        MPNowPlayingInfoCenter.default().nowPlayingInfo = [
            MPMediaItemPropertyTitle: musicTitle.isEmpty ? "Midnight City" : musicTitle,
            MPMediaItemPropertyArtist: musicArtist.isEmpty ? "M83" : musicArtist,
            MPMediaItemPropertyPlaybackDuration: 243.0,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: 64.0,
            MPNowPlayingInfoPropertyPlaybackRate: 1.0,
            MPMediaItemPropertyArtwork: artwork
        ]
    }

    func stopNativeMusic() {
        audioPlayer?.stop()
        audioPlayer = nil
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        DispatchQueue.main.async {
            self.isMusicActive = false
            self.nativeNote = "Đã tắt Phát nhạc gốc"
        }
    }

    private func setupRemoteCommandsIfNeeded() {
        guard !remoteCommandsConfigured else { return }
        remoteCommandsConfigured = true
        let center = MPRemoteCommandCenter.shared()
        center.playCommand.isEnabled = true
        center.pauseCommand.isEnabled = true
        center.nextTrackCommand.isEnabled = true
        center.previousTrackCommand.isEnabled = true
        center.playCommand.addTarget { [weak self] _ in
            self?.audioPlayer?.play()
            return .success
        }
        center.pauseCommand.addTarget { [weak self] _ in
            self?.audioPlayer?.pause()
            return .success
        }
        center.nextTrackCommand.addTarget { _ in .success }
        center.previousTrackCommand.addTarget { _ in .success }
    }

    private func makeSilentWavURL() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("island_silence.wav")
        if FileManager.default.fileExists(atPath: url.path) {
            return url
        }
        let sampleRate: UInt32 = 8000
        let dataSize: UInt32 = sampleRate * 2 // 1 giây PCM 16-bit mono toàn 0
        var data = Data()
        func appendLE<T: FixedWidthInteger>(_ value: T) {
            var v = value.littleEndian
            withUnsafeBytes(of: &v) { data.append(contentsOf: $0) }
        }
        data.append(contentsOf: "RIFF".utf8)
        appendLE(UInt32(36) + dataSize)
        data.append(contentsOf: "WAVE".utf8)
        data.append(contentsOf: "fmt ".utf8)
        appendLE(UInt32(16))
        appendLE(UInt16(1))
        appendLE(UInt16(1))
        appendLE(sampleRate)
        appendLE(sampleRate * 2)
        appendLE(UInt16(2))
        appendLE(UInt16(16))
        data.append(contentsOf: "data".utf8)
        appendLE(dataSize)
        data.append(Data(count: Int(dataSize)))
        try data.write(to: url, options: .atomic)
        return url
    }

    // 3. Ghi âm / Mic gốc Apple
    func toggleNativeMic() {
        if isMicActive {
            stopNativeMic()
        } else {
            startNativeMic()
        }
    }

    private func startNativeMic() {
        if isMusicActive { stopNativeMusic() }
        Task {
            let granted = await AVAudioApplication.requestRecordPermission()
            guard granted else {
                await MainActor.run {
                    self.nativeNote = "Hãy cấp quyền Micro trong Cài đặt → IslandSpoof"
                }
                return
            }
            do {
                let session = AVAudioSession.sharedInstance()
                try session.setCategory(.playAndRecord, mode: .default, options: [.mixWithOthers, .defaultToSpeaker])
                try session.setActive(true)

                let recURL = FileManager.default.temporaryDirectory.appendingPathComponent("island_mic.m4a")
                let settings: [String: Any] = [
                    AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                    AVSampleRateKey: 12000,
                    AVNumberOfChannelsKey: 1,
                    AVEncoderAudioQualityKey: AVAudioQuality.min.rawValue
                ]
                let recorder = try AVAudioRecorder(url: recURL, settings: settings)
                recorder.record()

                await MainActor.run {
                    self.audioRecorder = recorder
                    self.isMicActive = true
                    self.nativeNote = "Đang bật Ghi âm gốc — vuốt ra Màn hình chính để xem"
                }
            } catch {
                await MainActor.run {
                    self.nativeNote = "Lỗi bật micro: \(error.localizedDescription)"
                }
            }
        }
    }

    func stopNativeMic() {
        let url = audioRecorder?.url
        audioRecorder?.stop()
        audioRecorder = nil
        if let url { try? FileManager.default.removeItem(at: url) }
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        DispatchQueue.main.async {
            self.isMicActive = false
            self.nativeNote = "Đã tắt Ghi âm gốc"
        }
    }

    // 4. Cuộc gọi thật (CallKit)
    func toggleNativeCall() {
        if isCallActive {
            stopNativeCall()
        } else {
            startNativeCall()
        }
    }

    private func ensureCallProvider() -> CXProvider {
        if let existing = callProvider { return existing }
        let config = CXProviderConfiguration()
        config.supportsVideo = false
        config.maximumCallsPerCallGroup = 1
        config.supportedHandleTypes = [.generic]
        let provider = CXProvider(configuration: config)
        provider.setDelegate(self, queue: nil)
        callProvider = provider
        return provider
    }

    private func startNativeCall() {
        let provider = ensureCallProvider()
        let uuid = UUID()
        let update = CXCallUpdate()
        let name = callerName.isEmpty ? "Mẹ" : callerName
        update.remoteHandle = CXHandle(type: .generic, value: name)
        update.localizedCallerName = name
        update.hasVideo = false

        activeCallUUID = uuid
        provider.reportNewIncomingCall(with: uuid, update: update) { [weak self] error in
            DispatchQueue.main.async {
                if let error {
                    self?.activeCallUUID = nil
                    self?.isCallActive = false
                    self?.nativeNote = "Lỗi CallKit: \(error.localizedDescription)"
                } else {
                    self?.isCallActive = true
                    self?.nativeNote = "Bấm nghe cuộc gọi rồi vuốt ra Màn hình chính"
                }
            }
        }
    }

    func stopNativeCall() {
        guard let uuid = activeCallUUID else {
            DispatchQueue.main.async { self.isCallActive = false }
            return
        }
        let endAction = CXEndCallAction(call: uuid)
        let transaction = CXTransaction(action: endAction)
        callController.request(transaction) { [weak self] _ in
            DispatchQueue.main.async {
                self?.activeCallUUID = nil
                self?.isCallActive = false
                self?.nativeNote = "Đã tắt Cuộc gọi gốc"
            }
        }
    }

    func providerDidReset(_ provider: CXProvider) {
        DispatchQueue.main.async {
            self.activeCallUUID = nil
            self.isCallActive = false
        }
    }

    func provider(_ provider: CXProvider, perform action: CXAnswerCallAction) {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playAndRecord, mode: .voiceChat, options: [.allowBluetoothHFP])
        try? session.setActive(true)
        action.fulfill()
    }

    func provider(_ provider: CXProvider, perform action: CXEndCallAction) {
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        DispatchQueue.main.async {
            self.activeCallUUID = nil
            self.isCallActive = false
            self.nativeNote = "Đã kết thúc cuộc gọi"
        }
        action.fulfill()
    }

    func stopAllNative() {
        if isLocationActive { stopNativeLocation() }
        if isMusicActive { stopNativeMusic() }
        if isMicActive { stopNativeMic() }
        if isCallActive { stopNativeCall() }
    }
}

// MARK: - ActivityKit Live Activity Controller

enum PresetCategory: String, CaseIterable, Identifiable {
    case system = "Hệ thống & Kết nối (Live Activity)"
    case comm = "Liên lạc & Giải trí (Live Activity)"
    case clock = "Đồng hồ & Ghi hình (Live Activity)"
    case travel = "Di chuyển & Theo dõi (Live Activity)"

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
        IslandPreset(category: .system, name: "Điểm truy cập cá nhân", style: .hotspot, title: "Điểm truy cập cá nhân", subtitle: "1 thiết bị đang kết nối", compactTrailing: "", iconName: "personalhotspot", tint: .green, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),
        IslandPreset(category: .system, name: "Đèn pin", style: .status, title: "Đèn pin", subtitle: "Đang bật", compactTrailing: "", iconName: "flashlight.on.fill", tint: .mono, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),
        IslandPreset(category: .system, name: "Face ID", style: .status, title: "Face ID", subtitle: "Đã xác thực", compactTrailing: "", iconName: "faceid", tint: .green, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),
        IslandPreset(category: .system, name: "Không làm phiền", style: .status, title: "Không làm phiền", subtitle: "Tập trung • Đang bật", compactTrailing: "", iconName: "moon.fill", tint: .purple, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),
        IslandPreset(category: .system, name: "Chế độ Im lặng", style: .status, title: "Im lặng", subtitle: "Đã tắt tiếng chuông", compactTrailing: "", iconName: "bell.slash.fill", tint: .red, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),
        IslandPreset(category: .system, name: "Đang sạc pin", style: .battery, title: "Đang sạc", subtitle: "Sạc pin được tối ưu hóa", compactTrailing: "", iconName: "bolt.fill", tint: .green, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0.96),
        IslandPreset(category: .system, name: "Pin yếu 10%", style: .battery, title: "Pin yếu", subtitle: "Còn lại 10% pin", compactTrailing: "", iconName: "battery.25percent", tint: .red, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0.10),
        IslandPreset(category: .system, name: "AirPods Pro", style: .airpods, title: "AirPods Pro", subtitle: "Đã kết nối", compactTrailing: "", iconName: "airpodspro", tint: .green, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0.88),
        IslandPreset(category: .system, name: "AirDrop", style: .airdrop, title: "AirDrop", subtitle: "Đang nhận 3 ảnh...", compactTrailing: "", iconName: "dot.radiowaves.left.and.right", tint: .blue, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: true, progress: 0.72),

        IslandPreset(category: .comm, name: "Đang gọi điện", style: .call, title: "Mẹ", subtitle: "Di động • HD", compactTrailing: "", iconName: "phone.fill", tint: .green, useLiveTimer: true, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),
        IslandPreset(category: .comm, name: "Phát nhạc", style: .music, title: "Midnight City", subtitle: "M83 • Apple Music", compactTrailing: "", iconName: "music.note", tint: .pink, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: true, progress: 0.42),
        IslandPreset(category: .comm, name: "SharePlay", style: .call, title: "SharePlay", subtitle: "Đang xem cùng nhau", compactTrailing: "", iconName: "shareplay", tint: .green, useLiveTimer: true, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),

        IslandPreset(category: .clock, name: "Ghi màn hình", style: .recording, title: "Ghi màn hình", subtitle: "Đang ghi màn hình", compactTrailing: "", iconName: "record.circle", tint: .red, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),
        IslandPreset(category: .clock, name: "Hẹn giờ đếm ngược", style: .timer, title: "Hẹn giờ", subtitle: "Đang đếm ngược", compactTrailing: "", iconName: "timer", tint: .orange, useLiveTimer: true, isCountdown: true, countdownMinutes: 15, showProgress: false, progress: 0),
        IslandPreset(category: .clock, name: "Bấm giờ", style: .timer, title: "Bấm giờ", subtitle: "Đang chạy", compactTrailing: "", iconName: "stopwatch.fill", tint: .orange, useLiveTimer: true, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),

        IslandPreset(category: .travel, name: "Chỉ đường Bản đồ", style: .maps, title: "Rẽ phải", subtitle: "Đường Nguyễn Huệ", compactTrailing: "200m", iconName: "arrow.turn.up.right", tint: .mono, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: false, progress: 0),
        IslandPreset(category: .travel, name: "Chuyến bay", style: .transfer, title: "SGN → HAN", subtitle: "VN242 • Đúng giờ", compactTrailing: "45p", iconName: "airplane", tint: .cyan, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: true, progress: 0.62),
        IslandPreset(category: .travel, name: "Giao đồ ăn", style: .transfer, title: "Tài xế đang tới", subtitle: "Còn khoảng 6 phút", compactTrailing: "6p", iconName: "bag.fill", tint: .green, useLiveTimer: false, isCountdown: false, countdownMinutes: 15, showProgress: true, progress: 0.78)
    ]

    let quickIcons = [
        "personalhotspot", "location.fill", "record.circle", "flashlight.on.fill",
        "faceid", "moon.fill", "bell.slash.fill", "bolt.fill",
        "airpodspro", "dot.radiowaves.left.and.right", "phone.fill", "music.note",
        "shareplay", "timer", "stopwatch.fill", "waveform",
        "arrow.turn.up.right", "airplane", "bag.fill"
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
        statusNote = "Đã tắt Live Activity"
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

// MARK: - Main UI

struct ContentView: View {
    @StateObject private var native = NativeIslandManager()
    @StateObject private var controller = IslandController()

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Button {
                        haptic(.medium)
                        native.toggleNativeLocation()
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "location.fill")
                                .foregroundStyle(.blue)
                                .frame(width: 24)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Định vị xanh (giữ sóng SIM)")
                                    .foregroundStyle(.primary)
                                Text("API gốc CoreLocation • lệch trái")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(native.isLocationActive ? "Đang bật" : "Tắt")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(native.isLocationActive ? .green : .secondary)
                        }
                    }

                    Button {
                        haptic(.medium)
                        native.toggleNativeMic()
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "waveform")
                                .foregroundStyle(.orange)
                                .frame(width: 24)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Ghi âm / Mic gốc")
                                    .foregroundStyle(.primary)
                                Text("API gốc AVAudioSession")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(native.isMicActive ? "Đang bật" : "Tắt")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(native.isMicActive ? .green : .secondary)
                        }
                    }

                    Button {
                        haptic(.medium)
                        native.toggleNativeMusic()
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "music.note")
                                .foregroundStyle(.pink)
                                .frame(width: 24)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Phát nhạc gốc Apple")
                                    .foregroundStyle(.primary)
                                Text("\(native.musicTitle) • \(native.musicArtist)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(native.isMusicActive ? "Đang bật" : "Tắt")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(native.isMusicActive ? .green : .secondary)
                        }
                    }

                    Button {
                        haptic(.medium)
                        native.toggleNativeCall()
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "phone.fill")
                                .foregroundStyle(.green)
                                .frame(width: 24)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Cuộc gọi thật (CallKit)")
                                    .foregroundStyle(.primary)
                                Text("Người gọi: \(native.callerName)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(native.isCallActive ? "Đang gọi" : "Gọi")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(native.isCallActive ? .green : .secondary)
                        }
                    }
                } header: {
                    Text("Hàng gốc Apple (API hệ thống thật)")
                } footer: {
                    Text(native.nativeNote)
                }

                Section("Tùy chỉnh Nhạc & Cuộc gọi gốc") {
                    TextField("Tên bài hát", text: $native.musicTitle)
                        .onChange(of: native.musicTitle) { _, _ in
                            if native.isMusicActive { native.updateNowPlayingInfo() }
                        }
                    TextField("Ca sĩ", text: $native.musicArtist)
                        .onChange(of: native.musicArtist) { _, _ in
                            if native.isMusicActive { native.updateNowPlayingInfo() }
                        }
                    TextField("Tên người gọi (CallKit)", text: $native.callerName)
                }

                Section {
                    LabeledContent("Live Activity") {
                        Text(controller.isActive ? "Đang bật" : "Đang tắt")
                            .foregroundStyle(controller.isActive ? .green : .secondary)
                    }

                    Toggle("Chạm mẫu là bật ngay", isOn: $controller.autoActivateOnPreset)

                    if controller.isActive {
                        Button(role: .destructive) {
                            haptic(.light)
                            Task { await controller.stopAll() }
                        } label: {
                            Label("Tắt Live Activity", systemImage: "stop.fill")
                        }
                    }
                } header: {
                    Text("Các mẫu mở rộng (ActivityKit)")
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

                Section("Tùy chỉnh chi tiết Live Activity") {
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
                    Button("Tắt hết") {
                        haptic(.medium)
                        native.stopAllNative()
                        Task { await controller.stopAll() }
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
