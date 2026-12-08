#version 330 compatibility

uniform sampler2D texture;
in vec2 vTexCoord;
in vec4 vVertexColor;
in vec3 vViewPosition;
in vec3 vNormal;

layout(location = 0) out vec4 fragColor;

void main() {
    vec4 texel = texture2D(texture, vTexCoord) * vVertexColor;
    if (texel.a < 0.025) discard;

    vec3 deepWater = vec3(0.025, 0.19, 0.25);
    vec3 shallowWater = vec3(0.10, 0.42, 0.46);
    float depthTint = clamp(abs(vViewPosition.z) / 48.0, 0.0, 1.0);
    vec3 waterTint = mix(shallowWater, deepWater, depthTint);

    float facing = clamp(dot(normalize(vNormal), normalize(vec3(0.2, 0.9, 0.3))), 0.0, 1.0);
    vec3 color = mix(texel.rgb, texel.rgb * waterTint * 2.0, 0.48);
    color += vec3(0.035, 0.055, 0.06) * facing;

    fragColor = vec4(color, texel.a * 0.88);
}
