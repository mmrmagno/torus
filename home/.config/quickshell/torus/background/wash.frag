#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 upper;
    vec4 lower;
};

float hash(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}

void main() {
    vec3 c = mix(upper.rgb, lower.rgb, qt_TexCoord0.y);
    vec2 p = gl_FragCoord.xy;
    float n = hash(p) + hash(p + 71.3) - 1.0;
    fragColor = vec4(c + n / 255.0, 1.0) * qt_Opacity;
}
