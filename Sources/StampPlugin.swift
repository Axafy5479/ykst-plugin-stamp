import YKStudioPluginSDK

/// 入口。コマンド 2 つ、パネル 1 つ、エフェクト 1 つを追加します。
struct StampPlugin: Plugin {
    func register(_ registrar: PluginRegistrar) throws {
        let log = registrar.log

        registrar.add(PluginCommand(
            id: "\(registrar.pluginID).place",
            title: "スタンプを配置",
            exposure: .externalTools,
            arguments: [
                PluginArgument(name: "seconds", kind: .number, summary: "配置する時刻（秒）", defaultValue: 1.0),
                PluginArgument(name: "color", kind: .string, summary: "塗りの色（#rrggbb）", defaultValue: "#ff8800"),
            ],
            run: { project, arguments in
                let seconds = arguments["seconds"].doubleValue ?? 1.0
                let color = arguments["color"].stringValue ?? "#ff8800"
                guard seconds >= 0 else { throw PluginError("時刻は 0 以上にしてください") }
                try await project.edit("スタンプを配置") { edit in
                    _ = try await edit.run("shapes.place", [
                        "kind": "star",
                        "at": .string("\(seconds)s"),
                        "length": "1s",
                        "set": ["shape": ["fillColor": .string(color)]],
                    ])
                }
                log.info("スタンプを \(seconds) 秒に配置しました")
            }
        ))

        registrar.add(PluginCommand(
            id: "\(registrar.pluginID).pair",
            title: "スタンプを 2 つ配置",
            exposure: .externalTools,
            run: { project, _ in
                try await project.edit("スタンプを 2 つ配置") { edit in
                    for second in [3, 5] {
                        try await edit.run("shapes.place", ["kind": "ellipse", "at": .string("\(second)s"), "length": "1s"])
                    }
                }
            }
        ))

        registrar.add(PluginPanel(id: "\(registrar.pluginID).panel", title: "スタンプ") { context in
            StampPanel(project: context.project)
        })

        registrar.add(TintEffect())
    }
}
