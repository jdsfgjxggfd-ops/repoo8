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
        case .hotspot:
            Circle()
                .fill(state.tint.color)
                .frame(width: 20, height: 20)
                .overlay {
                    Image(systemName: "personalhotspot")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                }
        case .recording where state.iconName == "record.circle":
            screenRecordGlyph(size: 20)
        default:
            Image(systemName: state.iconName)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(state.tint.color)
        }
    }

    // MARK: - Compact Leading

    @ViewBuilder
    private func compactLeadingView(state: IslandAttributes.ContentState) -> some View {
        switch state.style {
        case .hotspot:
            Circle()
                .fill(state.tint.color)
                .frame(width: 24, height: 24)
                .overlay {
                    Image(systemName: "personalhotspot")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                }
                .padding(.leading, 2)

        case .call:
            if state.useLiveTimer {
                HStack(spacing: 4) {
                    Image(systemName: state.iconName)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(state.tint.color)
                    timerView(state: state, font: .system(size: 13, weight: .medium))
                        .foregroundStyle(state.tint.color)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(width: 38, alignment: .leading)
                }
                .padding(.leading, 4)
            } else {
                Circle()
                    .fill(state.tint.color)
                    .frame(width: 22, height: 22)
                    .overlay {
                        Image(systemName: state.iconName)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    .padding(.leading, 2)
            }

        case .music:
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [state.tint.color, Color(red: 0.45, green: 0.18, blue: 0.90)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 22, height: 22)
                .overlay {
                    Image(systemName: state.iconName)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                }
                .padding(.leading, 2)

        case .timer:
            ZStack {
                Circle()
                    .stroke(state.tint.color.opacity(0.32), lineWidth: 2.2)
                Circle()
                    .trim(from: 0, to: 0.72)
                    .stroke(state.tint.color, style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Image(systemName: state.iconName)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(state.tint.color)
            }
            .frame(width: 22, height: 22)
            .padding(.leading, 2)

        case .battery:
            Text(state.title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(state.tint == .red ? state.tint.color : .white)
                .lineLimit(1)
                .padding(.leading, 6)

        case .airpods:
            Image(systemName: state.iconName)
                .font(.system(size: 19, weight: .medium))
                .foregroundStyle(.white)
                .padding(.leading, 4)

        case .airdrop:
            Circle()
                .fill(state.tint.color)
                .frame(width: 22, height: 22)
                .overlay {
                    Image(systemName: state.iconName)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                }
                .padding(.leading, 2)

        case .recording:
            if state.iconName == "record.circle" {
                screenRecordGlyph(size: 22)
                    .padding(.leading, 2)
            } else {
                waveformBars(color: state.tint.color, heights: [5, 13, 8, 15, 7], barWidth: 2.2, spacing: 1.8)
                    .padding(.leading, 4)
            }

        case .maps:
            Image(systemName: state.iconName)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)
                .padding(.leading, 4)

        case .status, .transfer:
            Image(systemName: state.iconName)
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(state.tint.color)
                .padding(.leading, 4)
        }
    }

    // MARK: - Compact Trailing

    @ViewBuilder
    private func compactTrailingView(state: IslandAttributes.ContentState) -> some View {
        switch state.style {
        case .hotspot:
            if !state.compactTrailing.isEmpty {
                Text(state.compactTrailing)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(state.tint.color)
                    .lineLimit(1)
                    .padding(.trailing, 4)
            } else {
                EmptyView()
            }

        case .call:
            waveformBars(
                color: state.tint.color,
                secondaryColor: Color.white.opacity(0.85),
                heights: [5, 11, 16, 9, 14, 6],
                barWidth: 2.2,
                spacing: 1.8
            )
            .padding(.trailing, 4)

        case .music:
            waveformBars(
                color: state.tint.color,
                secondaryColor: state.tint.color.opacity(0.75),
                heights: [6, 14, 9, 17, 11, 7],
                barWidth: 2.2,
                spacing: 1.8
            )
            .padding(.trailing, 4)

        case .timer:
            timerView(state: state, font: .system(size: 14, weight: .medium))
                .foregroundStyle(state.tint.color)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .multilineTextAlignment(.trailing)
                .frame(width: 48, alignment: .trailing)
                .padding(.trailing, 4)

        case .battery:
            HStack(spacing: 4) {
                Text("\(Int(min(max(state.progress, 0.01), 1.0) * 100))%")
                    .font(.system(size: 13, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(state.tint.color)
                appleBatteryIcon(
                    progress: state.progress,
                    color: state.tint.color,
                    charging: state.tint != .red,
                    scale: 1.0
                )
            }
            .padding(.trailing, 5)

        case .airpods:
            progressRing(progress: state.progress, color: state.tint.color, size: 22, lineWidth: 2.8, showNumber: false)
                .padding(.trailing, 3)

        case .airdrop:
            progressRing(progress: state.progress, color: state.tint.color, size: 22, lineWidth: 2.8, showNumber: false)
                .padding(.trailing, 3)

        case .recording:
            if state.useLiveTimer {
                timerView(state: state, font: .system(size: 14, weight: .medium))
                    .foregroundStyle(state.tint.color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 46, alignment: .trailing)
                    .padding(.trailing, 4)
            } else {
                EmptyView()
            }

        case .maps:
            Text(state.compactTrailing)
                .font(.system(size: 14, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(.white)
                .lineLimit(1)
                .padding(.trailing, 4)

        case .status:
            if !state.compactTrailing.isEmpty {
                Text(state.compactTrailing)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(state.tint.color)
                    .lineLimit(1)
                    .padding(.trailing, 5)
            } else {
                EmptyView()
            }

        case .transfer:
            if !state.compactTrailing.isEmpty {
                Text(state.compactTrailing)
                    .font(.system(size: 14, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(state.tint.color)
                    .lineLimit(1)
                    .padding(.trailing, 4)
            } else {
                progressRing(progress: state.progress, color: state.tint.color, size: 20, lineWidth: 2.5, showNumber: false)
                    .padding(.trailing, 4)
            }
        }
    }

    // MARK: - Expanded Leading / Trailing

    @ViewBuilder
    private func expandedLeading(state: IslandAttributes.ContentState) -> some View {
        switch state.style {
        case .music:
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [state.tint.color, Color(red: 0.45, green: 0.18, blue: 0.90)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 48, height: 48)
                .overlay {
                    Image(systemName: state.iconName)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .padding(.leading, 8)
                .padding(.top, 4)

        case .maps:
            Image(systemName: state.iconName)
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(.white)
                .padding(.leading, 10)
                .padding(.top, 4)

        default:
            EmptyView()
        }
    }

    @ViewBuilder
    private func expandedTrailing(state: IslandAttributes.ContentState) -> some View {
        switch state.style {
        case .music:
            waveformBars(
                color: state.tint.color,
                secondaryColor: state.tint.color.opacity(0.75),
                heights: [10, 20, 12, 24, 16, 9],
                barWidth: 3.0,
                spacing: 2.5
            )
            .padding(.trailing, 10)
            .padding(.top, 10)

        case .maps:
            Text(state.compactTrailing)
                .font(.system(size: 16, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(Color(red: 0.19, green: 0.82, blue: 0.35))
                .padding(.trailing, 10)
                .padding(.top, 8)

        default:
            EmptyView()
        }
    }

    // MARK: - Expanded Bottom

    @ViewBuilder
    private func expandedBottom(state: IslandAttributes.ContentState) -> some View {
        switch state.style {
        case .hotspot:
            HStack(spacing: 14) {
                Circle()
                    .fill(state.tint.color)
                    .frame(width: 42, height: 42)
                    .overlay {
                        Image(systemName: "personalhotspot")
                            .font(.system(size: 21, weight: .bold))
                            .foregroundStyle(.white)
                    }

                VStack(alignment: .leading, spacing: 2) {
                    Text(state.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Text(state.subtitle.isEmpty ? "1 thiết bị đang kết nối" : state.subtitle)
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.65))
                        .lineLimit(1)
                }

                Spacer()

                Image(systemName: "wifi")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(state.tint.color)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)

        case .call:
            HStack(spacing: 12) {
                Circle()
                    .fill(Color.white.opacity(0.22))
                    .frame(width: 44, height: 44)
                    .overlay {
                        Image(systemName: "person.fill")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundStyle(.white.opacity(0.9))
                    }

                VStack(alignment: .leading, spacing: 2) {
                    Text(state.subtitle.isEmpty ? "iPhone" : state.subtitle)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(state.useLiveTimer ? state.tint.color : .white.opacity(0.6))
                        .lineLimit(1)
                    Text(state.title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                }

                Spacer()

                HStack(spacing: 10) {
                    circleButton(icon: "phone.down.fill", bg: Color(red: 1.0, green: 0.27, blue: 0.23), fg: .white, size: 42)
                    circleButton(
                        icon: state.useLiveTimer ? "speaker.wave.2.fill" : "phone.fill",
                        bg: state.useLiveTimer ? Color.white.opacity(0.22) : Color(red: 0.19, green: 0.82, blue: 0.35),
                        fg: .white,
                        size: 42
                    )
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)

        case .music:
            VStack(spacing: 10) {
                HStack {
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
                    Image(systemName: "airplayaudio")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(.white.opacity(0.75))
                }

                VStack(spacing: 4) {
                    appleProgressBar(progress: state.progress, color: .white, height: 5)
                    HStack {
                        Text("1:24")
                        Spacer()
                        Text("-2:10")
                    }
                    .font(.system(size: 11, weight: .medium))
                    .monospacedDigit()
                    .foregroundStyle(.white.opacity(0.55))
                }

                HStack(spacing: 36) {
                    Image(systemName: "backward.fill")
                        .font(.system(size: 20, weight: .semibold))
                    Image(systemName: "pause.fill")
                        .font(.system(size: 26, weight: .bold))
                    Image(systemName: "forward.fill")
                        .font(.system(size: 20, weight: .semibold))
                }
                .foregroundStyle(.white)
                .padding(.top, 2)
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 6)

        case .timer:
            HStack(spacing: 12) {
                HStack(spacing: 10) {
                    circleButton(icon: "pause.fill", bg: state.tint.color.opacity(0.28), fg: state.tint.color, size: 44)
                    circleButton(icon: "xmark", bg: Color.white.opacity(0.20), fg: .white, size: 44)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 0) {
                    Text(state.title)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(state.tint.color)
                        .lineLimit(1)
                    timerView(state: state, font: .system(size: 32, weight: .light))
                        .foregroundStyle(state.tint.color)
                        .multilineTextAlignment(.trailing)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)

        case .battery:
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

                HStack(spacing: 8) {
                    Text("\(Int(min(max(state.progress, 0.01), 1.0) * 100))%")
                        .font(.system(size: 22, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(state.tint.color)
                    appleBatteryIcon(
                        progress: state.progress,
                        color: state.tint.color,
                        charging: state.tint != .red,
                        scale: 1.45
                    )
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

        case .airpods:
            HStack(spacing: 14) {
                Image(systemName: state.iconName)
                    .font(.system(size: 32, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)

                VStack(alignment: .leading, spacing: 2) {
                    Text(state.title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Text(state.subtitle.isEmpty ? "Đã kết nối" : state.subtitle)
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.65))
                        .lineLimit(1)
                }

                Spacer()

                progressRing(progress: state.progress, color: state.tint.color, size: 38, lineWidth: 4.0, showNumber: true)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)

        case .airdrop:
            HStack(spacing: 14) {
                Circle()
                    .fill(state.tint.color)
                    .frame(width: 42, height: 42)
                    .overlay {
                        Image(systemName: state.iconName)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(.white)
                    }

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

                progressRing(progress: state.progress, color: state.tint.color, size: 36, lineWidth: 3.8, showNumber: true)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)

        case .recording:
            HStack(spacing: 12) {
                if state.iconName == "record.circle" {
                    screenRecordGlyph(size: 36)
                } else {
                    waveformBars(color: state.tint.color, heights: [8, 22, 12, 26, 14, 10], barWidth: 3.0, spacing: 2.5)
                        .frame(width: 38)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(state.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    if state.useLiveTimer {
                        timerView(state: state, font: .system(size: 14, weight: .medium))
                            .foregroundStyle(state.tint.color)
                    } else if !state.subtitle.isEmpty {
                        Text(state.subtitle)
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.65))
                    }
                }

                Spacer()

                circleButton(icon: "stop.fill", bg: Color(red: 1.0, green: 0.27, blue: 0.23), fg: .white, size: 40)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)

        case .maps:
            VStack(alignment: .leading, spacing: 3) {
                Text(state.title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                if !state.subtitle.isEmpty {
                    Text(state.subtitle)
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.72))
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 10)
            .padding(.bottom, 8)

        case .status:
            HStack(spacing: 14) {
                Image(systemName: state.iconName)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(state.tint.color)
                    .frame(width: 38, height: 38)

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

                if state.showProgress {
                    Text("\(Int(state.progress * 100))%")
                        .font(.system(size: 15, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(state.tint.color)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

        case .transfer:
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    Image(systemName: state.iconName)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(state.tint.color)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(state.title)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        if !state.subtitle.isEmpty {
                            Text(state.subtitle)
                                .font(.system(size: 13))
                                .foregroundStyle(.white.opacity(0.68))
                                .lineLimit(1)
                        }
                    }

                    Spacer()

                    if !state.compactTrailing.isEmpty {
                        Text(state.compactTrailing)
                            .font(.system(size: 15, weight: .semibold))
                            .monospacedDigit()
                            .foregroundStyle(state.tint.color)
                    }
                }

                if state.showProgress {
                    appleProgressBar(progress: state.progress, color: state.tint.color, height: 6)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
    }

    // MARK: - Apple Native Visual Components

    private func appleBatteryIcon(progress: Double, color: Color, charging: Bool, scale: CGFloat) -> some View {
        let clamped = min(max(progress, 0.08), 1.0)
        let bodyW: CGFloat = 24 * scale
        let bodyH: CGFloat = 12 * scale
        let innerMaxW: CGFloat = 20 * scale
        let innerH: CGFloat = 8 * scale

        return HStack(spacing: 1.2 * scale) {
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 3.2 * scale, style: .continuous)
                    .stroke(Color.white.opacity(0.45), lineWidth: 1.1 * scale)
                    .frame(width: bodyW, height: bodyH)

                RoundedRectangle(cornerRadius: 1.8 * scale, style: .continuous)
                    .fill(color)
                    .frame(width: max(3 * scale, innerMaxW * CGFloat(clamped)), height: innerH)
                    .padding(.leading, 2 * scale)

                if charging {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 7.5 * scale, weight: .black))
                        .foregroundStyle(.black)
                        .frame(width: bodyW, height: bodyH)
                }
            }

            Capsule()
                .fill(Color.white.opacity(0.45))
                .frame(width: 1.6 * scale, height: 4.2 * scale)
        }
    }

    private func screenRecordGlyph(size: CGFloat) -> some View {
        let red = Color(red: 1.0, green: 0.27, blue: 0.23)
        return ZStack {
            Circle()
                .stroke(red, lineWidth: max(1.8, size * 0.09))
            Circle()
                .fill(red)
                .padding(size * 0.22)
        }
        .frame(width: size, height: size)
    }

    private func progressRing(progress: Double, color: Color, size: CGFloat, lineWidth: CGFloat, showNumber: Bool) -> some View {
        let clamped = min(max(progress, 0.05), 1.0)
        return ZStack {
            Circle()
                .stroke(color.opacity(0.26), lineWidth: lineWidth)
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

    private func waveformBars(color: Color, secondaryColor: Color? = nil, heights: [CGFloat], barWidth: CGFloat, spacing: CGFloat) -> some View {
        HStack(spacing: spacing) {
            ForEach(Array(heights.enumerated()), id: \.offset) { item in
                Capsule()
                    .fill(item.offset % 2 == 0 ? color : (secondaryColor ?? color.opacity(0.8)))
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

    private func appleProgressBar(progress: Double, color: Color, height: CGFloat) -> some View {
        let clamped = min(max(progress, 0.04), 1.0)
        return ZStack(alignment: .leading) {
            Capsule()
                .fill(Color.white.opacity(0.22))
                .frame(height: height)
            GeometryReader { geo in
                Capsule()
                    .fill(color)
                    .frame(width: max(height, geo.size.width * CGFloat(clamped)), height: height)
            }
            .frame(height: height)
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
                if state.style == .hotspot {
                    Circle()
                        .fill(state.tint.color)
                        .frame(width: 34, height: 34)
                        .overlay {
                            Image(systemName: "personalhotspot")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(.white)
                        }
                } else {
                    Image(systemName: state.iconName)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(state.tint.displayColor)
                        .frame(width: 30, height: 30)
                }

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
