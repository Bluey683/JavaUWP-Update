#version 330 compatibility

uniform sampler2D colortex0;
in vec2 vTexCoord;

layout(location = 0) out vec4 fragColor;

void main() {
    vec3 color = texture2D(colortex0, vTexCoord).rgb;
    color = clamp(color, 0.0, 1.0);
    fragColor = vec4(color, 1.0);
}
