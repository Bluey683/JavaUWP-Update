#version 330 compatibility

uniform sampler2D colortex0;
uniform sampler2D gcolor;
in vec2 vTexCoord;

layout(location = 0) out vec4 fragColor;

vec3 acesToneMap(vec3 x) {
    const float a = 2.51;
    const float b = 0.03;
    const float c = 2.43;
    const float d = 0.59;
    const float e = 0.14;
    return clamp((x * (a * x + b)) / (x * (c * x + d) + e), 0.0, 1.0);
}

void main() {
    vec2 uv = vTexCoord;
    vec3 color = texture2D(colortex0, uv).rgb;

    vec2 texel = 1.0 / vec2(textureSize(colortex0, 0));
    vec3 bloom = vec3(0.0);
    float weights = 0.0;

    for (int x = -2; x <= 2; ++x) {
        for (int y = -2; y <= 2; ++y) {
            vec3 sampleColor = texture2D(colortex0, uv + vec2(x, y) * texel * 2.0).rgb;
            float brightness = max(max(sampleColor.r, sampleColor.g), sampleColor.b);
            float contribution = max(brightness - 0.78, 0.0);
            bloom += sampleColor * contribution;
            weights += contribution;
        }
    }

    if (weights > 0.0001) bloom /= weights;
    color += bloom * 0.075;

    color = acesToneMap(color * 1.08);
    color = pow(max(color, vec3(0.0)), vec3(0.96));

    vec2 centered = uv * 2.0 - 1.0;
    float vignette = 1.0 - smoothstep(0.45, 1.42, dot(centered, centered) * 0.72);
    color *= mix(0.86, 1.0, vignette);

    fragColor = vec4(color, 1.0);
}
