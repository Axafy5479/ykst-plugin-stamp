import YKStudioPluginSDK

/// 映像に、色を重ねるエフェクトです。
struct TintEffect: PluginEffect {
    let name = "tint"
    let label = "色を重ねる"

    let properties = [
        PluginProperty(key: "amount", label: "強さ", kind: .number(initial: 50, range: 0...100, slider: 0...100), unit: .percent),
        PluginProperty(key: "tint", label: "色", kind: .color(initial: PluginColor(r: 0, g: 128, b: 255))),
    ]

    let shaderSource = tintShader
    let functionNames = ["tintStep"]

    func plan(_ input: PluginEffectPlanInput) -> PluginEffectPlan {
        let amount = input.values.number("amount") / 100
        guard amount > 0 else { return PluginEffectPlan(passesThrough: true) }
        return PluginEffectPlan(spread: 0, numbers: ["amount": amount])
    }

    func encode(
        _ context: PluginEffectContext, source: PluginEffectTexture, values: PluginEffectValues
    ) -> PluginEffectOutput {
        let amount = Float(values.planned("amount"))
        let color = values.color("tint")
        let uniforms: [Float] = [Float(color.r) / 255, Float(color.g) / 255, Float(color.b) / 255, amount]
        guard let output = context.makeTexture(),
            context.run("tintStep", inputs: [source], output: output, uniforms: uniforms)
        else { return .passThrough }
        return .texture(output)
    }
}

let tintShader = """
    kernel void tintStep(
        texture2d<float, access::read> source [[texture(0)]],
        texture2d<float, access::write> output [[texture(1)]],
        constant float *uniforms [[buffer(0)]],
        uint2 id [[thread_position_in_grid]]
    ) {
        float4 color = source.read(id);
        float3 tint = float3(uniforms[0], uniforms[1], uniforms[2]);
        // 乗算済みアルファなので、重ねる色にもアルファを掛けます。
        float3 mixed = mix(color.rgb, tint * color.a, uniforms[3]);
        output.write(float4(mixed, color.a), id);
    }
    """
