import ActivityKit
import SwiftUI
import WidgetKit

@main
struct IslandSpoofWidgetBundle: WidgetBundle {
    var body: some Widget {
        IslandSpoofLiveActivity()
    }
}

private struct BottomLeftClip: Shape {
    func path(in rect: CGRect) -> Path {
        Path(CGRect(x: 0, y: rect.midY, width: rect.midX, height: rect.height / 2))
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

    // MARK: - Native Hotspot Vector Icon (vẽ chuẩn tỷ lệ 2 vòng móc tròn đầy)

    private func nativeHotspotIcon(scale: CGFloat = 1.0) -> some View {
        let color = Color(red: 0.23, green: 0.91, blue: 0.46)
        let ringW: CGFloat = 14.2 * scale
        let ringH: CGFloat = 11.2 * scale
        let strokeW: CGFloat = 2.4 * scale
        let gap: CGFloat = 1.4 * scale
        let dx: CGFloat = 3.8 * scale
        let dy: CGFloat = 2.9 * scale
        let canvasW: CGFloat = 26 * scale
        let canvasH: CGFloat = 20 * scale

        return ZStack {
            // Vòng dưới-phải
            Capsule()
                .stroke(color, lineWidth: strokeW)
                .frame(width: ringW, height: ringH)
                .offset(x: dx, y: dy)

            // Vòng trên-trái đè lên vòng dưới-phải ở điểm giao trên
            Capsule()
                .stroke(.black, lineWidth: strokeW + gap * 2)
                .frame(width: ringW, height: ringH)
                .offset(x: -dx, y: -dy)

            Capsule()
                .stroke(color, lineWidth: strokeW)
                .frame(width: ringW, height: ringH)
                .offset(x: -dx, y: -dy)

            // Móc ngược nhánh trái của vòng dưới-phải đè lên ở điểm giao dưới
            ZStack {
                Capsule()
                    .stroke(.black, lineWidth: strokeW + gap * 2)
                    .frame(width: ringW, height: ringH)
                    .offset(x: dx, y: dy)

                Capsule()
                    .stroke(color, lineWidth: strokeW)
                    .frame(width: ringW, height: ringH)
                    .offset(x: dx, y: dy)
            }
            .frame(width: canvasW, height: canvasH)
            .clipShape(BottomLeftClip())
        }
        .frame(width: canvasW, height: canvasH)
    }

    // MARK: - Minimal

    @ViewBuilder
    private func minimalView(state: IslandAttributes.ContentState) -> some View {
        switch state.style {
        case .hotspot:
            nativeHotspotIcon(scale: 0.72)
        case .music:
            musicArtwork(color: state.tint.color, icon: state.iconName, size: 17, radius: 4)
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

    // MARK: - Compact Leading

    @ViewBuilder
    private func compactLeadingView(state: IslandAttributes.ContentState) -> some View {
        switch state.style {
        case .hotspot:
            nativeHotspotIcon(scale: 1.0)
                .padding(.leading, 3)

        case .music:
            musicArtwork(color: state.tint.color, icon: state.iconName, size: 18, radius: 4)
                .padding(.leading, 1)

        case .recording:
            if state.iconName == "record.circle" {
                Image(systemName: "record.circle")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(state.tint.color)
                    .padding(.leading, 1)
            } else {
                waveformBars(color: state.tint.color, heights: [5, 11, 7, 12], barWidth: 1.8, spacing: 1.4)
                    .padding(.leading, 2)
            }

        case .battery:
            Image(systemName: state.tint == .red ? "battery.25percent" : "bolt.fill")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(state.tint.color)
                .padding(.leading, 2)

        case .airpods:
            Image(systemName: state.iconName)
                .font(.system(size: 18, weight: .regular))
                .foregroundStyle(.white)
                .padding(.leading, 1)

        case .airdrop:
            Image(systemName: state.iconName)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(state.tint.color)
                .padding(.leading, 1)

        case .call:
            Image(systemName: state.iconName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(state.tint.color)
                .padding(.leading, 2)

        case .timer:
            Image(systemName: state.iconName)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(state.tint.color)
                .padding(.leading, 1)

        case .maps:
            Image(systemName: state.iconName)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(state.tint.color)
                .padding(.leading, 2)

        case .status, .transfer:
            Image(systemName: state.iconName)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(state.tint.color)
                .padding(.leading, 1)
        }
    }

    // MARK: - Compact Trailing

    @ViewBuilder
    private func compactTrailingView(state: IslandAttributes.ContentState) -> some View {
        switch state.style {
        case .hotspot:
            if !state.compactTrailing.isEmpty {
                Text(state.compactTrailing)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(state.tint.color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .frame(maxWidth: 24, alignment: .trailing)
                    .padding(.trailing, 2)
            } else {
                invisibleTrailing()
            }

        case .status:
            let hiddenDefaults = ["Im lặng", "Chuông", "Tập trung"]
            if !state.compactTrailing.isEmpty && !hiddenDefaults.contains(state.compactTrailing) {
                Text(state.compactTrailing)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(state.tint.color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .frame(maxWidth: 24, alignment: .trailing)
                    .padding(.trailing, 2)
            } else {
                invisibleTrailing()
            }

        case .recording:
            if state.useLiveTimer {
                compactTimer(state: state)
            } else {
                invisibleTrailing()
            }

        case .call:
            if state.useLiveTimer {
                compactTimer(state: state)
            } else {
                waveformBars(color: state.tint.color, heights: [4, 9, 12, 7], barWidth: 1.7, spacing: 1.3)
                    .padding(.trailing, 2)
            }

        case .music:
            waveformBars(color: state.tint.color, heights: [4, 10, 6, 11], barWidth: 1.7, spacing: 1.3)
                .padding(.trailing, 2)

        case .timer:
            compactTimer(state: state)

        case .battery:
            Text("\(Int(min(max(state.progress, 0.01), 1.0) * 100))%")
                .font(.system(size: 11, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(state.tint.color)
                .lineLimit(1)
                .padding(.trailing, 2)

        case .airpods, .airdrop:
            progressRing(progress: state.progress, color: state.tint.color, size: 15, lineWidth: 2.0, showNumber: false)
                .padding(.trailing, 2)

        case .maps:
            let shortText = state.compactTrailing.replacingOccurrences(of: " ", with: "")
            if !shortText.isEmpty {
                Text(shortText)
                    .font(.system(size: 11, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(state.tint.color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .frame(maxWidth: 28, alignment: .trailing)
                    .padding(.trailing, 2)
            } else {
                invisibleTrailing()
            }

        case .transfer:
            if !state.compactTrailing.isEmpty {
                Text(state.compactTrailing)
                    .font(.system(size: 11, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(state.tint.color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .frame(maxWidth: 26, alignment: .trailing)
                    .padding(.trailing, 2)
            } else {
                invisibleTrailing()
            }
        }
    }

    private func invisibleTrailing() -> some View {
        Text(".")
            .font(.system(size: 6))
            .foregroundStyle(.black)
            .frame(width: 2, height: 2)
    }

    private func compactTimer(state: IslandAttributes.ContentState) -> some View {
        timerView(state: state, font: .system(size: 11, weight: .medium))
            .foregroundStyle(state.tint.color)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .multilineTextAlignment(.trailing)
            .frame(width: 30, alignment: .trailing)
            .padding(.trailing, 2)
    }

    // MARK: - Expanded Leading & Trailing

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
            nativeHotspotIcon(scale: 1.35)
                .padding(.leading, 10)
                .padding(.top, 6)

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
                .foregroundStyle(Color(red: 0.23, green: 0.91, blue: 0.46))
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
