import SwiftUI
import WorkoutPosterShared

struct SettingsView: View {
    @AppStorage("posterAspectRatio") private var aspectRatioRaw = PosterAspectRatio.square.rawValue
    @AppStorage("posterTheme") private var themeRaw = PosterTheme.gradient.rawValue

    var body: some View {
        NavigationStack {
            Form {
                Section("海报尺寸") {
                    Picker("分享比例", selection: $aspectRatioRaw) {
                        ForEach(PosterAspectRatio.allCases, id: \.rawValue) { ratio in
                            Text(ratio.displayName).tag(ratio.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("海报主题") {
                    Picker("主题风格", selection: $themeRaw) {
                        ForEach(PosterTheme.allCases, id: \.rawValue) { theme in
                            Text(theme.displayName).tag(theme.rawValue)
                        }
                    }
                }

                Section("说明") {
                    Text("在 Apple Watch 选择运动后，iPhone 会自动生成海报并通过系统分享面板分享到微信、小红书等平台。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("设置")
        }
    }
}
