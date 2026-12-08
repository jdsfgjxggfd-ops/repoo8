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
                Image(systemName: state.iconName)
                    .font(.system(size: 13, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(state.tint.color)
            }
        }
    }

    @ViewBuilder
    private func compactLeadingView(state: IslandAttributes.ContentState) -> some View {
        switch state.style {
        case .music:
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(state.tint.color.gradient)
                .frame(width: 18, height: 18)
                .overlay {
                    Image(systemName: state.iconName)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white)
                }
                .padding(.leading, 3)
        default:
            Image(systemName: state.iconName)
                .font(.system(size: 14, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(state.tint.color)
                .padding(.leading, 4)
        }
    }

    @ViewBuilder
    private func compactTrailingView(state: IslandAttributes.ContentState) -> some View {
        switch state.style {
        case .music:
            if state.compactTrailing.isEmpty {
                waveformBars(color: state.tint.color, compact: true)
                    .padding(.trailing, 4)
            } else {
                Text(state.compactTrailing)
                    .font(.system(size: 12, weight: .medium))
                    .monospacedDigit()
                    .foregroundStyle(state.tint.color)
                    .lineLimit(1)
                    .padding(.trailing, 4)
            }
        case .recording:
            if state.useLiveTimer {
                timerView(state: state, font: .system(size: 13, weight: .medium))
                    .foregroundStyle(state.tint.color)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 46, alignment: .trailing)
                    .padding(.trailing, 4)
            } else {
                waveformBars(color: state.tint.color, compact: true)
                    .padding(.trailing, 4)
            }
        default:
            if state.useLiveTimer || state.isCountdown {
                timerView(state: state, font: .system(size: 13, weight: .medium))
                    .foregroundStyle(state.tint.color)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 48, alignment: .trailing)
                    .padding(.trailing, 4)
            } else {
                Text(state.compactTrailing.isEmpty ? state.title : state.compactTrailing)
                    .font(.system(size: 13, weight: .medium))
                    .monospacedDigit()
                    .foregroundStyle(state.tint.color)
                    .lineLimit(1)
                    .frame(maxWidth: 56, alignment: .trailing)
                    .padding(.trailing, 4)
            }
        }
    }

    @ViewBuilder
    private func expandedLeading(state: IslandAttributes.ContentState) -> some View {
        switch state.style {
        case .music:
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(state.tint.color.gradient)
                .frame(width: 40, height: 40)
                .overlay {
                    Image(systemName: state.iconName)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .padding(.leading, 6)
        case .maps:
            Image(systemName: state.iconName)
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(.white)
                .padding(.leading, 8)
        case .call:
            Circle()
                .fill(state.tint.color.opacity(0.22))
                .frame(width: 36, height: 36)
                .overlay {
                    Image(systemName: state.iconName)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(state.tint.color)
                }
                .padding(.leading, 6)
        default:
            Image(systemName: state.iconName)
                .font(.system(size: 22, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(state.tint.color)
                .padding(.leading, 8)
        }
    }

    @ViewBuilder
    private func expandedTrailing(state: IslandAttributes.ContentState) -> some View {
        switch state.style {
        case .music:
            waveformBars(color: state.tint.color, compact: false)
                .padding(.trailing, 8)
        case .battery:
            batteryRing(progress: state.progress, color: state.tint.color)
                .padding(.trailing, 8)
        case .recording:
            HStack(spacing: 5) {
                Circle()
                    .fill(Color.red)
                    .frame(width: 8, height: 8)
                if state.useLiveTimer {
                    timerView(state: state, font: .system(size: 15, weight: .medium))
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: 60, alignment: .trailing)
                }
            }
            .padding(.trailing, 8)
        default:
            Group {
                if state.useLiveTimer || state.isCountdown {
                    timerView(state: state, font: .system(size: 15, weight: .medium))
                        .foregroundStyle(state.tint.color)
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: 68, alignment: .trailing)
                } else if !state.compactTrailing.isEmpty {
                    Text(state.compactTrailing)
                        .font(.system(size: 15, weight: .medium))
                        .monospacedDigit()
                        .foregroundStyle(state.tint.color)
                        .lineLimit(1)
                }
            }
            .padding(.trailing, 8)
        }
    }

    @ViewBuilder
    private func expandedBottom(state: IslandAttributes.ContentState) -> some View {
        switch state.style {
        case .call:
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
                HStack(spacing: 10) {
                    circleButton(icon: "phone.down.fill", bg: .red, fg: .white)
                    circleButton(
                        icon: state.useLiveTimer ? "speaker.wave.2.fill" : "phone.fill",
                        bg: state.useLiveTimer ? Color.white.opacity(0.22) : .green,
                        fg: .white
                    )
                }
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 4)

        case .music:
            VStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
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
                .frame(maxWidth: .infinity, alignment: .leading)

                ProgressView(value: min(max(state.progress, 0), 1))
                    .tint(.white)

                HStack(spacing: 28) {
                    Image(systemName: "backward.fill")
                    Image(systemName: "pause.fill")
                    Image(systemName: "forward.fill")
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.top, 2)
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 4)

        case .timer:
            HStack(spacing: 12) {
                HStack(spacing: 8) {
                    circleButton(icon: "pause.fill", bg: state.tint.color.opacity(0.28), fg: state.tint.color)
                    circleButton(icon: "xmark", bg: Color.white.opacity(0.18), fg: .white)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 1) {
                    Text(state.title)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(state.tint.color)
                        .lineLimit(1)
                    if state.useLiveTimer || state.isCountdown {
                        timerView(state: state, font: .system(size: 24, weight: .regular))
                            .foregroundStyle(state.tint.color)
                            .multilineTextAlignment(.trailing)
                    } else {
                        Text(state.compactTrailing)
                            .font(.system(size: 24, weight: .regular))
                            .monospacedDigit()
                            .foregroundStyle(state.tint.color)
                    }
                }
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 4)

        case .maps:
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(state.title)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    if !state.subtitle.isEmpty {
                        Text(state.subtitle)
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.7))
                            .lineLimit(1)
                    }
                }
                Spacer()
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 4)

        case .recording:
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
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
                circleButton(icon: "stop.fill", bg: .red, fg: .white)
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 4)

        case .battery:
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
                Text(state.compactTrailing.isEmpty ? "\(Int(state.progress * 100))%" : state.compactTrailing)
                    .font(.system(size: 20, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(state.tint.color)
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 4)

        case .transfer, .system:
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
            .padding(.horizontal, 8)
            .padding(.bottom, 4)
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

    private func waveformBars(color: Color, compact: Bool) -> some View {
        let heights: [CGFloat] = compact ? [6, 12, 8, 11] : [10, 20, 14, 22, 12]
        return HStack(spacing: compact ? 2 : 3) {
            ForEach(Array(heights.enumerated()), id: \.offset) { item in
                Capsule()
                    .fill(color)
                    .frame(width: compact ? 2.2 : 3, height: item.element)
            }
        }
    }

    private func circleButton(icon: String, bg: Color, fg: Color) -> some View {
        Circle()
            .fill(bg)
            .frame(width: 34, height: 34)
            .overlay {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(fg)
            }
    }

    private func batteryRing(progress: Double, color: Color) -> some View {
        let clamped = min(max(progress, 0.05), 1.0)
        return ZStack {
            Circle()
                .stroke(color.opacity(0.25), lineWidth: 3.5)
            Circle()
                .trim(from: 0, to: CGFloat(clamped))
                .stroke(color, style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(Int(clamped * 100))")
                .font(.system(size: 10, weight: .bold))
                .monospacedDigit()
                .foregroundStyle(.white)
        }
        .frame(width: 28, height: 28)
    }

    private func lockScreenBanner(state: IslandAttributes.ContentState) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Image(systemName: state.iconName)
                    .font(.system(size: 20, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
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
                    timerView(state: state, font: .subheadline.weight(.medium))
                        .foregroundStyle(state.tint.displayColor)
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: 68, alignment: .trailing)
                } else if !state.compactTrailing.isEmpty {
                    Text(state.compactTrailing)
                        .font(.subheadline.weight(.medium))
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
