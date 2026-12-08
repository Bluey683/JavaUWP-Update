#version 330 compatibility

uniform sampler2D texture;
in vec2 vTexCoord;
in vec4 vVertexColor;
in vec3 vNormal;

layout(location = 0) out vec4 fragColor;

void main() {
    vec4 albedo = texture2D(texture, vTexCoord) * vVertexColor;
    if (albedo.a < 0.1) discard;

    vec3 n = normalize(vNormal);
    vec3 lightDir = normalize(vec3(-0.35, 0.82, 0.44));
    float diffuse = max(dot(n, lightDir), 0.0);
    float ambient = 0.42;
    float lighting = ambient + diffuse * 0.58;

    vec3 color = albedo.rgb * lighting;
    color = mix(color, color * vec3(1.025, 1.01, 0.985), 0.22);
    fragColor = vec4(color, albedo.a);
}
