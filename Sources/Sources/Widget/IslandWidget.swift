import ActivityKit
import SwiftUI
import WidgetKit

@main
struct IslandSpoofWidgetBundle: WidgetBundle {
    var body: some Widget {
        IslandSpoofLiveActivity()
    }
}

struct IslandSpoofLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: IslandAttributes.self) { context in
            lockScreenBanner(state: context.state)
        } dynamicIsland: { context in
            let state = context.state
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    expandedLeading(state: state)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    expandedTrailing(state: state)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    expandedBottom(state: state)
                }
            } compactLeading: {
                compactLeadingView(state: state)
            } compactTrailing: {
                compactTrailingView(state: state)
            } minimal: {
                minimalView(state: state)
            }
        }
    }

    // MARK: - Minimal

    @ViewBuilder
    private func minimalView(state: IslandAttributes.ContentState) -> some View {
        switch state.style {
        case .music:
            musicArtwork(color: state.tint.color, icon: state.iconName, size: 18, radius: 4)
        case .battery:
            Image(systemName: batterySymbol(for: state))
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(state.tint.color)
        default:
            Image(systemName: state.iconName)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(state.tint.color)
        }
    }

    // MARK: - Compact Leading (chuẩn icon trần trên nền đen giống Apple)

    @ViewBuilder
    private func compactLeadingView(state: IslandAttributes.ContentState) -> some View {
        switch state.style {
        case .hotspot:
            Image(systemName: "personalhotspot")
                .font(.system(size: 19, weight: .medium))
                .foregroundStyle(state.tint.color)
                .padding(.leading, 3)

        case .music:
            musicArtwork(color: state.tint.color, icon: state.iconName, size: 19, radius: 4)
                .padding(.leading, 3)

        case .recording:
            if state.iconName == "record.circle" {
                Image(systemName: "record.circle")
                    .font(.system(size: 19, weight: .medium))
                    .foregroundStyle(state.tint.color)
                    .padding(.leading, 3)
            } else {
                waveformBars(color: state.tint.color, heights: [5, 11, 7, 13, 6], barWidth: 2, spacing: 1.6)
                    .padding(.leading, 4)
            }

        case .battery:
            Image(systemName: state.tint == .red ? "battery.25percent" : "bolt.fill")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(state.tint.color)
                .padding(.leading, 4)

        case .airpods:
            Image(systemName: state.iconName)
                .font(.system(size: 18, weight: .regular))
                .foregroundStyle(.white)
                .padding(.leading, 4)

        case .airdrop:
            Image(systemName: state.iconName)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(state.tint.color)
                .padding(.leading, 4)

        case .call:
            Image(systemName: state.iconName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(state.tint.color)
                .padding(.leading, 4)

        case .timer:
            Image(systemName: state.iconName)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(state.tint.color)
                .padding(.leading, 4)

        case .maps:
            Image(systemName: state.iconName)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(state.tint.color)
                .padding(.leading, 4)

        case .status, .transfer:
            Image(systemName: state.iconName)
                .font(.system(size: state.iconName == "location.fill" ? 16 : 18, weight: .semibold))
                .foregroundStyle(state.tint.color)
                .padding(.leading, 4)
        }
    }

    // MARK: - Compact Trailing (trống hoàn toàn khi không có số liệu)

    @ViewBuilder
    private func compactTrailingView(state: IslandAttributes.ContentState) -> some View {
        switch state.style {
        case .hotspot:
            if !state.compactTrailing.isEmpty {
                Text(state.compactTrailing)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(state.tint.color)
                    .lineLimit(1)
                    .padding(.trailing, 4)
            } else {
                EmptyView()
            }

        case .status:
            if !state.compactTrailing.isEmpty {
                Text(state.compactTrailing)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(state.tint.color)
                    .lineLimit(1)
                    .padding(.trailing, 4)
            } else {
                EmptyView()
            }

        case .recording:
            if state.useLiveTimer {
                timerView(state: state, font: .system(size: 13, weight: .medium))
                    .foregroundStyle(state.tint.color)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 46, alignment: .trailing)
                    .padding(.trailing, 4)
            } else {
                EmptyView()
            }

        case .call:
            if state.useLiveTimer {
                timerView(state: state, font: .system(size: 13, weight: .medium))
                    .foregroundStyle(state.tint.color)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 46, alignment: .trailing)
                    .padding(.trailing, 4)
            } else {
                waveformBars(color: state.tint.color, heights: [5, 10, 14, 8, 12, 6], barWidth: 2, spacing: 1.6)
                    .padding(.trailing, 4)
            }

        case .music:
            waveformBars(color: state.tint.color, heights: [5, 12, 8, 14, 9, 6], barWidth: 2, spacing: 1.6)
                .padding(.trailing, 4)

        case .timer:
            timerView(state: state, font: .system(size: 14, weight: .medium))
                .foregroundStyle(state.tint.color)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 48, alignment: .trailing)
                .padding(.trailing, 4)

        case .battery:
            HStack(spacing: 3) {
                Text("\(Int(min(max(state.progress, 0.01), 1.0) * 100))%")
                    .font(.system(size: 13, weight: .medium))
                    .monospacedDigit()
                    .foregroundStyle(state.tint.color)
                Image(systemName: batterySymbol(for: state))
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(state.tint.color)
            }
            .padding(.trailing, 4)

        case .airpods, .airdrop:
            progressRing(progress: state.progress, color: state.tint.color, size: 18, lineWidth: 2.2, showNumber: false)
                .padding(.trailing, 4)

        case .maps, .transfer:
            if !state.compactTrailing.isEmpty {
                Text(state.compactTrailing)
                    .font(.system(size: 13, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(state.tint.color)
                    .lineLimit(1)
                    .padding(.trailing, 4)
            } else {
                EmptyView()
            }
        }
    }

    // MARK: - Expanded Leading & Trailing (cân 2 bên camera, không để trống đen)

    @ViewBuilder
    private func expandedLeading(state: IslandAttributes.ContentState) -> some View {
        switch state.style {
        case .music:
            musicArtwork(color: state.tint.color, icon: state.iconName, size: 42, radius: 10)
                .padding(.leading, 8)
                .padding(.top, 4)

        case .call:
            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 34))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.white.opacity(0.85))
                .padding(.leading, 8)
                .padding(.top, 2)

        case .hotspot:
            Image(systemName: "personalhotspot")
                .font(.system(size: 26, weight: .medium))
                .foregroundStyle(state.tint.color)
                .padding(.leading, 10)
                .padding(.top, 4)

        case .battery:
            Image(systemName: batterySymbol(for: state))
                .font(.system(size: 24, weight: .medium))
                .foregroundStyle(state.tint.color)
                .padding(.leading, 10)
                .padding(.top, 4)

        case .airpods:
            Image(systemName: state.iconName)
                .font(.system(size: 26, weight: .regular))
                .foregroundStyle(.white)
                .padding(.leading, 10)
                .padding(.top, 4)

        default:
            Image(systemName: state.iconName)
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(state.tint.color)
                .padding(.leading, 10)
                .padding(.top, 4)
        }
    }

    @ViewBuilder
    private func expandedTrailing(state: IslandAttributes.ContentState) -> some View {
        switch state.style {
        case .music:
            waveformBars(color: state.tint.color, heights: [8, 18, 11, 20, 14, 8], barWidth: 2.6, spacing: 2.2)
                .padding(.trailing, 10)
                .padding(.top, 10)

        case .call:
            if state.useLiveTimer {
                timerView(state: state, font: .system(size: 15, weight: .medium))
                    .foregroundStyle(state.tint.color)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 64, alignment: .trailing)
                    .padding(.trailing, 10)
                    .padding(.top, 8)
            } else {
                waveformBars(color: state.tint.color, heights: [6, 14, 18, 10, 16, 7], barWidth: 2.4, spacing: 2)
                    .padding(.trailing, 10)
                    .padding(.top, 10)
            }

        case .battery:
            Text("\(Int(min(max(state.progress, 0.01), 1.0) * 100))%")
                .font(.system(size: 20, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(state.tint.color)
                .padding(.trailing, 10)
                .padding(.top, 6)

        case .airpods, .airdrop:
            progressRing(progress: state.progress, color: state.tint.color, size: 30, lineWidth: 3.2, showNumber: true)
                .padding(.trailing, 10)
                .padding(.top, 4)

        case .recording:
            if state.useLiveTimer {
                timerView(state: state, font: .system(size: 15, weight: .medium))
                    .foregroundStyle(state.tint.color)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 64, alignment: .trailing)
                    .padding(.trailing, 10)
                    .padding(.top, 8)
            } else {
                Text("Đang ghi")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(state.tint.color)
                    .padding(.trailing, 10)
                    .padding(.top, 8)
            }

        case .timer:
            Text(state.title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(state.tint.color)
                .lineLimit(1)
                .padding(.trailing, 10)
                .padding(.top, 8)

        case .hotspot:
            Text("Đang bật")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(state.tint.color)
                .padding(.trailing, 10)
                .padding(.top, 8)

        default:
            if !state.compactTrailing.isEmpty {
                Text(state.compactTrailing)
                    .font(.system(size: 15, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(state.tint.color)
                    .lineLimit(1)
                    .padding(.trailing, 10)
                    .padding(.top, 8)
            } else {
                EmptyView()
            }
        }
    }

    // MARK: - Expanded Bottom

    @ViewBuilder
    private func expandedBottom(state: IslandAttributes.ContentState) -> some View {
        switch state.style {
        case .call:
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(state.title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    if !state.subtitle.isEmpty {
                        Text(state.subtitle)
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.65))
                            .lineLimit(1)
                    }
                }
                Spacer()
                HStack(spacing: 10) {
                    circleButton(icon: "phone.down.fill", bg: Color(red: 1.0, green: 0.27, blue: 0.23), fg: .white, size: 38)
                    circleButton(
                        icon: state.useLiveTimer ? "speaker.wave.2.fill" : "phone.fill",
                        bg: state.useLiveTimer ? Color.white.opacity(0.22) : Color(red: 0.19, green: 0.82, blue: 0.35),
                        fg: .white,
                        size: 38
                    )
                }
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 6)

        case .music:
            VStack(spacing: 8) {
                HStack {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(state.title)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        if !state.subtitle.isEmpty {
                            Text(state.subtitle)
                                .font(.system(size: 12))
                                .foregroundStyle(.white.opacity(0.65))
                                .lineLimit(1)
                        }
                    }
                    Spacer()
                    Image(systemName: "airplayaudio")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.white.opacity(0.75))
                }

                ProgressView(value: min(max(state.progress, 0), 1))
                    .tint(.white)

                HStack(spacing: 34) {
                    Image(systemName: "backward.fill")
                        .font(.system(size: 18, weight: .semibold))
                    Image(systemName: "pause.fill")
                        .font(.system(size: 22, weight: .bold))
                    Image(systemName: "forward.fill")
                        .font(.system(size: 18, weight: .semibold))
                }
                .foregroundStyle(.white)
                .padding(.top, 2)
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 6)

        case .timer:
            HStack(spacing: 12) {
                HStack(spacing: 10) {
                    circleButton(icon: "pause.fill", bg: state.tint.color.opacity(0.26), fg: state.tint.color, size: 40)
                    circleButton(icon: "xmark", bg: Color.white.opacity(0.18), fg: .white, size: 40)
                }
                Spacer()
                timerView(state: state, font: .system(size: 28, weight: .light))
                    .foregroundStyle(state.tint.color)
                    .multilineTextAlignment(.trailing)
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 6)

        case .recording:
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(state.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    if !state.subtitle.isEmpty {
                        Text(state.subtitle)
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.65))
                            .lineLimit(1)
                    }
                }
                Spacer()
                circleButton(icon: "stop.fill", bg: Color(red: 1.0, green: 0.27, blue: 0.23), fg: .white, size: 36)
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 6)

        default:
            VStack(alignment: .leading, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(state.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    if !state.subtitle.isEmpty {
                        Text(state.subtitle)
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.65))
                            .lineLimit(1)
                    }
                }
                if state.showProgress {
                    ProgressView(value: min(max(state.progress, 0), 1))
                        .tint(state.tint.color)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 10)
            .padding(.bottom, 6)
        }
    }

    // MARK: - Helpers

    private func batterySymbol(for state: IslandAttributes.ContentState) -> String {
        if state.tint != .red {
            return "battery.100percent.bolt"
        }
        switch state.progress {
        case ..<0.30: return "battery.25percent"
        case ..<0.60: return "battery.50percent"
        case ..<0.85: return "battery.75percent"
        default: return "battery.100percent"
        }
    }

    private func musicArtwork(color: Color, icon: String, size: CGFloat, radius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [color, Color(red: 0.45, green: 0.18, blue: 0.90)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: size, height: size)
            .overlay {
                Image(systemName: icon)
                    .font(.system(size: size * 0.48, weight: .semibold))
                    .foregroundStyle(.white)
            }
    }

    private func progressRing(progress: Double, color: Color, size: CGFloat, lineWidth: CGFloat, showNumber: Bool) -> some View {
        let clamped = min(max(progress, 0.05), 1.0)
        return ZStack {
            Circle()
                .stroke(color.opacity(0.28), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(clamped))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            if showNumber {
                Text("\(Int(clamped * 100))")
                    .font(.system(size: size * 0.34, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(.white)
            }
        }
        .frame(width: size, height: size)
    }

    private func waveformBars(color: Color, heights: [CGFloat], barWidth: CGFloat, spacing: CGFloat) -> some View {
        HStack(spacing: spacing) {
            ForEach(Array(heights.enumerated()), id: \.offset) { item in
                Capsule()
                    .fill(item.offset % 2 == 0 ? color : color.opacity(0.75))
                    .frame(width: barWidth, height: item.element)
            }
        }
    }

    private func circleButton(icon: String, bg: Color, fg: Color, size: CGFloat) -> some View {
        Circle()
            .fill(bg)
            .frame(width: size, height: size)
            .overlay {
                Image(systemName: icon)
                    .font(.system(size: size * 0.42, weight: .semibold))
                    .foregroundStyle(fg)
            }
    }

    @ViewBuilder
    private func timerView(state: IslandAttributes.ContentState, font: Font) -> some View {
        if state.isCountdown {
            let safeEnd = max(state.timerStartDate.addingTimeInterval(1), state.timerEndDate)
            Text(timerInterval: state.timerStartDate...safeEnd, countsDown: true)
                .font(font)
                .monospacedDigit()
        } else {
            Text(state.timerStartDate, style: .timer)
                .font(font)
                .monospacedDigit()
        }
    }

    // MARK: - Lock Screen Banner

    private func lockScreenBanner(state: IslandAttributes.ContentState) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Image(systemName: state.style == .battery ? batterySymbol(for: state) : state.iconName)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(state.tint.displayColor)
                    .frame(width: 28, height: 28)

                VStack(alignment: .leading, spacing: 2) {
                    Text(state.title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    if !state.subtitle.isEmpty {
                        Text(state.subtitle)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }

                Spacer()

                if state.useLiveTimer || state.isCountdown {
                    timerView(state: state, font: .subheadline.weight(.semibold))
                        .foregroundStyle(state.tint.displayColor)
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: 68, alignment: .trailing)
                } else if state.style == .battery || state.style == .airpods || state.style == .airdrop {
                    Text("\(Int(state.progress * 100))%")
                        .font(.subheadline.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(state.tint.displayColor)
                } else if !state.compactTrailing.isEmpty {
                    Text(state.compactTrailing)
                        .font(.subheadline.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(state.tint.displayColor)
                }
            }

            if state.showProgress {
                ProgressView(value: min(max(state.progress, 0), 1))
                    .tint(state.tint.displayColor)
            }
        }
        .padding(16)
    }
}
