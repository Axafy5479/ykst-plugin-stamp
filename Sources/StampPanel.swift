import SwiftUI
import YKStudioPluginSDK

struct StampPanel: View {
    let project: PluginProject?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("スタンプ").font(.headline)
            if let project {
                Text("選択中のアイテム: \(project.state.selectedItemIDs.count) 個")
                Text("今の時刻: \(project.state.currentTimeSeconds, format: .number.precision(.fractionLength(2))) 秒")
            } else {
                Text("プロジェクトを開くと使えます")
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
