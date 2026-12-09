shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;

const float MIDDLE = 0.5;
const float SHADOW = 0.0;
const float BRIGHT = 1.0; 

// Main palette used to determine colors to dither between 
uniform sampler2D palette : source_color, filter_nearest, repeat_disable;
// Base color of the texture 
uniform sampler2D texture_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 base_color : source_color = vec4(1.0);
// Palette lookup texture 
uniform sampler2D lut : filter_nearest, repeat_disable;
uniform int lut_size = 32; 
// How many texels cover the surface area of a model
uniform float texel_density = 512.0;

// Lighting configuration 
uniform float transition_width : hint_range(0.01, 1.0) = 1;
uniform float lighting_contrast : hint_range(0.1, 4.0) = 1.0;
uniform float lighting_offset : hint_range(-0.5, 0.5) = 0.0;

// Pixel size for Bayer matrix
uniform float pixel_size = 2.0;

// Middle values of light/dark -> where to apply dither
uniform float shadow_threshold = 0.5;

// 4x4 Bayer Matrix 
const float BAYER[16] = {
	0.0, 8.0, 2.0, 10.0,
	12.0, 4.0, 14.0, 6.0,
	3.0, 11.0, 1.0, 9.0,
	15.0, 7.0, 13.0, 5.0
};

float get_dither_value(vec2 coord) {
    // Normalize the Bayer matrix values 
	int x = int(floor(mod(coord.x / pixel_size, 4.0)));
	int y = int(floor(mod(coord.y / pixel_size, 4.0))); 
	int index = y * 4 + x;
	return (BAYER[index] + 0.5) / 16.0;
}

int find_closest_palette_row(vec3 color) {
	ivec3 coord = ivec3(round(clamp(color, 0.0, 1.0) * float(lut_size - 1)));
	ivec2 lut_coord = ivec2(coord.r + coord.b * lut_size, coord.g);
	float stored_index = texelFetch(lut, lut_coord, 0).r;
	return clamp(int(round(stored_index * 255.0)), 0, textureSize(palette, 0).y - 1);
}

vec3 get_palette_color(int index, int count) {
    // Get color rows in palette texture -> get single row for one color  
    int rows = textureSize(palette, 0).y;
    int row = clamp(3, 0, rows - 1);
    // Get texture color 
    return texelFetch(palette, ivec2(clamp(index, 0, count - 1), row), 0).rgb;
}

vec3 select_shade(float illumination, vec2 position) {
    // Get specific shade of color + values 
    int num_shades = textureSize(palette, 0).x;
    // Get illumination value and map it to an int corresponding to one of the value indexes 
    float illumination_index = clamp(illumination, SHADOW, BRIGHT) * float(num_shades - 1);
    // Get neighboring shades 
    int darker_index = int(floor(illumination_index));
    int lighter_index = min(darker_index + 1, num_shades - 1);

    float blend_progress = fract(illumination_index);
    
    // Narrow the transition zone around the midtones
    float half_width = transition_width * MIDDLE;
    float center = clamp(shadow_threshold, half_width, 1.0 - half_width);
    float transition_start = center - half_width;
    float transition_end = center + half_width;
    float remapped_progress = smoothstep(transition_start, transition_end, blend_progress);
    
    // Check if source > dither -> output 
    int chosen_index = darker_index;
    if (blend_progress >= transition_end) {
        chosen_index = lighter_index;
    } else if (blend_progress > transition_start) {
        float coverage = smoothstep(transition_start, transition_end, blend_progress);
        if (coverage >= get_dither_value(position)) {
            chosen_index = lighter_index;
        }
    }
    return get_palette_color(chosen_index, num_shades);
}

void fragment() {
    // Get base color of mesh/texture 
//     vec3 surface_color = base_color.rgb;
//     vec3 texture_color = texture(texture_albedo, UV).rgb; 
//     surface_color *= texture_color; 
    // Set base color/shadows 
    
    ALBEDO = vec3(1.0);
    EMISSION = ALBEDO * get_palette_color(0, max(textureSize(palette, 0).x, 1));
    
    // Disable highlights + reflected light
    ROUGHNESS = 1.0; 
    SPECULAR = 0.0;
}

void light() {
    float diffused_light = max(dot(NORMAL, LIGHT), 0.0);  
    float illumination = clamp(((ATTENUATION * diffused_light) - MIDDLE + lighting_offset) * lighting_contrast + MIDDLE, SHADOW, BRIGHT);
    vec2 position = UV * texel_density;    
    vec3 shade = select_shade(illumination, position);
    vec3 darkest = get_palette_color(0, max(textureSize(palette, 0).x, 1));
    DIFFUSE_LIGHT = max(shade - darkest, vec3(0.0));
}
