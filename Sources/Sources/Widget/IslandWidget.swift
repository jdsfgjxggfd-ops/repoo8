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
                    Image(systemName: state.iconName)
                        .font(.system(size: 20, weight: .semibold))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(state.tint.color)
                        .padding(.leading, 8)
                }

                DynamicIslandExpandedRegion(.trailing) {
                    Group {
                        if state.useLiveTimer {
                            Text(state.timerStartDate, style: .timer)
                                .font(.system(size: 15, weight: .medium))
                                .monospacedDigit()
                                .foregroundStyle(state.tint.color)
                                .multilineTextAlignment(.trailing)
                                .frame(maxWidth: 64, alignment: .trailing)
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

                DynamicIslandExpandedRegion(.bottom) {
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
                            VStack(spacing: 4) {
                                ProgressView(value: min(max(state.progress, 0), 1))
                                    .tint(state.tint.color)
                                HStack {
                                    Spacer()
                                    Text("\(Int(state.progress * 100))%")
                                        .font(.caption.weight(.medium))
                                        .monospacedDigit()
                                        .foregroundStyle(.white.opacity(0.75))
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 4)
                }
            } compactLeading: {
                Image(systemName: state.iconName)
                    .font(.system(size: 14, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(state.tint.color)
                    .padding(.leading, 4)
            } compactTrailing: {
                if state.useLiveTimer {
                    Text(state.timerStartDate, style: .timer)
                        .font(.system(size: 13, weight: .medium))
                        .monospacedDigit()
                        .foregroundStyle(state.tint.color)
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: 44, alignment: .trailing)
                        .padding(.trailing, 4)
                } else {
                    Text(state.compactTrailing.isEmpty ? state.title : state.compactTrailing)
                        .font(.system(size: 13, weight: .medium))
                        .monospacedDigit()
                        .foregroundStyle(state.tint.color)
                        .lineLimit(1)
                        .frame(maxWidth: 52, alignment: .trailing)
                        .padding(.trailing, 4)
                }
            } minimal: {
                Image(systemName: state.iconName)
                    .font(.system(size: 13, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(state.tint.color)
            }
        }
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

                if state.useLiveTimer {
                    Text(state.timerStartDate, style: .timer)
                        .font(.subheadline.weight(.medium))
                        .monospacedDigit()
                        .foregroundStyle(state.tint.displayColor)
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: 64, alignment: .trailing)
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
