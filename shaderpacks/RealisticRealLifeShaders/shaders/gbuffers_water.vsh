#version 330 compatibility

out vec2 vTexCoord;
out vec4 vVertexColor;
out vec3 vViewPosition;
out vec3 vNormal;

void main() {
    vec4 viewPos = gl_ModelViewMatrix * gl_Vertex;
    gl_Position = gl_ProjectionMatrix * viewPos;
    vViewPosition = viewPos.xyz;
    vTexCoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    vVertexColor = gl_Color;
    vNormal = normalize(gl_NormalMatrix * gl_Normal);
}
