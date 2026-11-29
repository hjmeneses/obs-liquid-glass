// Liquid Glass for OBS Studio (obs-shaderfilter plugin, "User-defined shader" mode)
// Draws a glass panel with blur, bezel refraction, color dispersion, tint, rim highlight
// and drop shadow over the image of the source or scene it is applied to.
// For several panels, add the filter several times.

uniform float panel_x<
    string label = "Center X (%)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 100.0; float step = 0.1;
> = 50.0;

uniform float panel_y<
    string label = "Center Y (%)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 100.0; float step = 0.1;
> = 50.0;

uniform float panel_w<
    string label = "Width (%)";
    string widget_type = "slider";
    float minimum = 1.0; float maximum = 100.0; float step = 0.1;
> = 40.0;

uniform float panel_h<
    string label = "Height (%)";
    string widget_type = "slider";
    float minimum = 1.0; float maximum = 100.0; float step = 0.1;
> = 25.0;

uniform float corner_radius<
    string label = "Corner radius (px)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 500.0; float step = 1.0;
> = 60.0;

// Superellipse exponent for the corners. 2 = circular arc (regular rounded rectangle);
// 4–6 = Apple-style "continuous" corner (squircle): the curve starts earlier and softer, with
// no visible kink where the straight side meets the arc. Keep 2 for a capsule (bar).
uniform float squircle<
    string label = "Corner shape (2 circular, 5 iOS squircle)";
    string widget_type = "slider";
    float minimum = 2.0; float maximum = 8.0; float step = 0.1;
> = 2.0;

// Width of the edge transition. 1 = regular antialiasing; higher values soften the outline
// (useful at 4K or when the panel is scaled).
uniform float edge_feather<
    string label = "Edge feathering (px)";
    string widget_type = "slider";
    float minimum = 1.0; float maximum = 20.0; float step = 0.1;
> = 1.0;

uniform float blur_radius<
    string label = "Blur (px)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 40.0; float step = 0.5;
> = 10.0;

uniform float refraction<
    string label = "Refraction (px, negative = magnifier)";
    string widget_type = "slider";
    float minimum = -150.0; float maximum = 150.0; float step = 1.0;
> = 45.0;

// Zooms the whole interior toward the panel center, like a thick lens. Unlike refraction,
// which only bends the bezel. 1 = no zoom; 1.03–1.08 is subtle and looks natural.
uniform float magnification<
    string label = "Interior magnification";
    string widget_type = "slider";
    float minimum = 0.8; float maximum = 1.5; float step = 0.01;
> = 1.0;

uniform float bezel<
    string label = "Bezel width (px)";
    string widget_type = "slider";
    float minimum = 1.0; float maximum = 250.0; float step = 1.0;
> = 40.0;

uniform float dispersion<
    string label = "Color dispersion";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 1.0; float step = 0.01;
> = 0.25;

uniform float saturation<
    string label = "Saturation";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 2.0; float step = 0.01;
> = 1.3;

uniform float4 tint_color = {1.0, 1.0, 1.0, 1.0};

// Tint gradient. 0 = a single color (as before). 1 = from tint_color to tint_color2.
// 2 = from tint_color to no tint: the glass goes from tinted to clear.
uniform int tint_gradient<
    string label = "Tint gradient";
    string widget_type = "select";
    int    option_0_value = 0; string option_0_label = "No gradient (one color)";
    int    option_1_value = 1; string option_1_label = "From one color to another (tint_color2)";
    int    option_2_value = 2; string option_2_label = "From a color to transparent";
> = 0;

uniform float4 tint_color2 = {0.35, 0.6, 1.0, 1.0};

// Direction of the gradient: tint_color on one side and tint_color2 (or no tint) on the other.
// Same convention as the light angle: 0 = toward the right, 90 = upward.
uniform float tint_angle<
    string label = "Gradient angle (0 = toward the right, 90 = upward)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 360.0; float step = 1.0;
> = 0.0;

uniform float tint_amount<
    string label = "Tint amount";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 1.0; float step = 0.01;
> = 0.12;

uniform float highlight<
    string label = "Rim highlight";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 2.0; float step = 0.01;
> = 0.8;

uniform float light_angle<
    string label = "Light angle (degrees)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 360.0; float step = 1.0;
> = 135.0;

uniform float light_speed<
    string label = "Light rotation (degrees/s)";
    string widget_type = "slider";
    float minimum = -180.0; float maximum = 180.0; float step = 1.0;
> = 0.0;

uniform float shadow_opacity<
    string label = "Shadow opacity";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 1.0; float step = 0.01;
> = 0.35;

uniform float shadow_size<
    string label = "Shadow size (px)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 200.0; float step = 1.0;
> = 40.0;

uniform float liquid_wave<
    string label = "Liquid wave (px)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 30.0; float step = 0.5;
> = 0.0;

uniform float liquid_speed<
    string label = "Wave speed";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 10.0; float step = 0.1;
> = 1.5;

uniform float frost_amount<
    string label = "Frost grain";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 1.0; float step = 0.01;
> = 0.0;

// 0 = soft profile (edge², the original); 1 = iOS-like circular convex profile.
// The circular profile packs almost all the displacement into the last pixels of the rim, so
// the background gets "squeezed and wrapped" along the edge and the glass looks thick, not flat.
uniform float bezel_profile<
    string label = "Bezel profile (0 soft, 1 iOS convex)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 1.0; float step = 0.01;
> = 0.0;

// How much the tint fades toward the rim (0 = even tint; 1 = no tint at the edge).
// Why: in iOS, very dark glass (search bar, Siri) still reads as glass because the bezel shows
// the bright, refracted background even when the center is nearly black. With an even tint,
// a strong black tint turns the piece into a flat black blob.
uniform float tint_edge<
    string label = "Bezel tint (1 = fades out)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 1.0; float step = 0.01;
> = 0.0;

// How much highlight the rim side facing away from the light gets. It used to be a hard-coded
// 0.4. iOS varies: Control Center buttons light two opposite sides (~0.7), dark bars barely
// light the far side (~0.3). 0 = highlight only on the light side.
uniform float back_light<
    string label = "Back light";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 1.0; float step = 0.01;
> = 0.4;

// Fast texture-free hash for sample rotation and the frost effect.
// Why not the classic frac(sin(dot(p, ...)) * 43758.5453): with pixel coordinates the argument
// to sin() reaches ~150,000, and on many GPUs (Intel, some AMD, OpenGL in general) sin() loses
// precision at that scale, so the "noise" shows visible patterns or stripes.
// This hash (Dave Hoskins, "Hash without Sine") only uses frac/multiplies, so it looks the
// same on any GPU and backend (D3D11 or OpenGL).
float hash12(float2 p)
{
    float3 p3 = frac(float3(p.x, p.y, p.x) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return frac((p3.x + p3.y) * p3.z);
}

// Ln norm of a vector with components >= 0: (x^n + y^n)^(1/n). With n = 2 it is length().
// Divides by the largest component before raising to avoid losing precision on small
// values (0.01^8 already underflows in float).
float lengthN(float2 q, float n)
{
    float m = max(q.x, q.y);
    if (m < 0.0001)
        return 0.0;
    float2 u = q / m;
    return m * pow(pow(u.x, n) + pow(u.y, n), 1.0 / n);
}

// Signed distance to a rectangle with rounded corners (negative inside).
// sq = corner exponent: 2 = circular arc, >2 = superellipse (squircle).
// With sq > 2 the distance is approximate (up to ~25% off on the diagonal at sq = 6), which
// isn't noticeable: it is only used for antialiasing, bezel width and the shadow.
float sdRoundBox(float2 p, float2 b, float r, float sq)
{
    float2 q = abs(p) - b + float2(r, r);
    float2 qc = max(q, float2(0.0, 0.0));
    float corner = (sq <= 2.001) ? length(qc) : lengthN(qc, sq);
    return corner + min(max(q.x, q.y), 0.0) - r;
}

// Disc blur with 32 samples on a golden-angle spiral and Gaussian weights.
// Why 32 and not 16: at large radii, 16 samples are so far apart that instead of a blur you
// see sharp overlapping "copies" (blocks and stripes). The Gaussian weight makes the outer
// ring, which gives the copies away the most, contribute little, like a real blur.
float3 sampleBlur(float2 uv, float radius_px, float rot_offset, float t_offset)
{
    if (radius_px < 0.5)
        return image.Sample(textureSampler, uv).rgb;

    float3 acc = float3(0.0, 0.0, 0.0);
    float w_sum = 0.0;
    float fi = 0.0;
    for (int i = 0; i < 32; i++) {
        float a = fi * 2.39996323 + rot_offset;
        float t = sqrt((fi + t_offset) / 32.0);     // 0..1, uniform spread over the disc
        float w = exp(-2.5 * t * t);                // Gaussian: the disc edge weighs ~8%
        float2 o = float2(cos(a), sin(a)) * (t * radius_px) * uv_pixel_interval;
        acc += image.Sample(textureSampler, uv + o).rgb * w;
        w_sum += w;
        fi += 1.0;
    }
    return acc / w_sum;
}

float4 mainImage(VertData v_in) : TARGET
{
    float2 uv = v_in.uv;
    float4 base = image.Sample(textureSampler, uv);

    float2 pos = uv * uv_size;
    float2 center = float2(panel_x, panel_y) * 0.01 * uv_size;
    float2 half_size = float2(panel_w, panel_h) * 0.005 * uv_size;
    float r = min(corner_radius, min(half_size.x, half_size.y));
    float2 p = pos - center;
    float sq = max(squircle, 2.0);
    float d = sdRoundBox(p, half_size, r, sq);

    // Outside the panel: soft shadow shifted downward
    float ds = sdRoundBox(p - float2(0.0, shadow_size * 0.35), half_size, r, sq);
    float sh = (1.0 - smoothstep(0.0, max(shadow_size, 0.001), ds)) * shadow_opacity;
    float3 outside = base.rgb * (1.0 - sh);

    float feather = max(edge_feather, 1.0);
    if (d > 0.5 * feather + 0.5)
        return float4(outside, base.a);

    // Smooth analytic bezel normal (avoids 4 extra sdRoundBox calls and 45° creases)
    float r_bezel = min(max(r, bezel), min(half_size.x, half_size.y));
    float2 q_n = abs(p) - half_size + float2(r_bezel, r_bezel);
    float2 n_corner = max(q_n, float2(0.0, 0.0));
    float2 n_inside = (q_n.x > q_n.y) ? float2(1.0, 0.0) : float2(0.0, 1.0);
    // Superellipse gradient: q^(sq-1). With sq = 2 it is q, same as before.
    // Normalized by the largest component before pow, for the same reason as in lengthN.
    float m_c = max(n_corner.x, n_corner.y);
    float2 n_dir = (m_c > 0.0001) ? pow(n_corner / m_c, float2(sq - 1.0, sq - 1.0)) : n_inside;
    float2 sgn = float2(p.x >= 0.0 ? 1.0 : -1.0, p.y >= 0.0 ? 1.0 : -1.0);
    float2 n = (n_dir * sgn) / max(length(n_dir), 0.0001);

    // 1 right at the edge, 0 in the flat center area
    float edge = 1.0 - saturate(-d / max(bezel, 1.0));
    // Circular profile: 1 - sqrt(1 - edge²) is the "height" of a quarter circle; its slope
    // shoots up at the rim, which is where iOS squeezes the background.
    float lens_circ = 1.0 - sqrt(saturate(1.0 - edge * edge));
    float lens = lerp(edge * edge, lens_circ, bezel_profile);

    // Optional liquid wave on the glass and the normal
    float2 wave_offset_px = float2(0.0, 0.0);
    if (liquid_wave > 0.001) {
        float t = elapsed_time * liquid_speed;
        float2 wp = p * 0.035;
        float2 w = float2(
            sin(wp.x + t) * cos(wp.y * 0.8 - t * 0.7),
            cos(wp.y + t * 0.9) * sin(wp.x * 0.8 + t * 0.6)
        );
        wave_offset_px = w * liquid_wave * (0.35 + 0.65 * edge);
        float2 nw = n + w * saturate(liquid_wave * 0.015);
        n = nw / max(length(nw), 0.0001);
    }

    // Refraction: the bezel shows displaced content, like the edge of a convex piece of glass
    float2 disp_px = n * (refraction * lens) + wave_offset_px;
    float2 disp = disp_px * uv_pixel_interval;

    // Magnification: point p on the glass shows the background at p / magnification (closer to
    // the panel center), so the interior looks enlarged. At 1.0 this is exactly uv.
    float2 uv_in = uv - p * (1.0 - 1.0 / max(magnification, 0.01)) * uv_pixel_interval;

    // Per-pixel noise for frost (rotates the blur disc and adds subtle grain).
    // Uses p (relative to the panel center), not pos (absolute on screen), so the grain sticks
    // to the glass: if the panel is animated (Move Transition, etc.) the frost moves with it
    // instead of looking like a fixed texture the panel slides over.
    float noise = hash12(p);
    float rot = (frost_amount > 0.001) ? (noise * 6.2831853 * saturate(frost_amount * 2.0)) : 0.0;

    // Per-pixel jitter of the blur disc (interleaved gradient noise, Jimenez 2014): rotates the
    // spiral and shifts the radii slightly differently on every pixel. Why: with 32 fixed taps each
    // tap switches abruptly when it crosses a sharp edge (white text, lines), and at large radii that
    // shows up as arcs or stepped copies. With jitter the steps become a very fine grain you don't
    // notice. No extra reads: the angle was already computed per pixel.
    float ign = frac(52.9829189 * frac(dot(floor(pos), float2(0.06711056, 0.00583715))));
    rot += ign * 6.2831853;
    float t_off = frac(ign * 7.0);

    // Optimization: a single blur pass when this pixel has no visible dispersion
    float3 col;
    if (dispersion < 0.001 || length(disp_px) * dispersion < 0.15) {
        col = sampleBlur(uv_in + disp, blur_radius, rot, t_off);
    } else {
        col.r = sampleBlur(uv_in + disp * (1.0 + dispersion), blur_radius, rot, t_off).r;
        col.g = sampleBlur(uv_in + disp, blur_radius, rot, t_off).g;
        col.b = sampleBlur(uv_in + disp * (1.0 - dispersion), blur_radius, rot, t_off).b;
    }

    // Saturation, tint and frost grain
    float lum = dot(col, float3(0.2126, 0.7152, 0.0722));
    col = lerp(float3(lum, lum, lum), col, saturation);
    // edge is 1 at the rim and 0 in the flat area: the tint is only reduced inside the bezel
    float tint_k = tint_amount * (1.0 - tint_edge * edge);
    float3 tint_rgb = tint_color.rgb;
    if (tint_gradient > 0) {
        // gt = 0 on the tint_color side and 1 on the opposite side.
        // ext is half the panel measured along the gradient direction, so it runs exactly from edge
        // to edge at any angle.
        float ga = radians(tint_angle);
        float2 gd = float2(cos(ga), -sin(ga));
        float ext = abs(half_size.x * gd.x) + abs(half_size.y * gd.y);
        float gt = saturate(0.5 + 0.5 * dot(p, gd) / max(ext, 1.0));
        if (tint_gradient == 1)
            tint_rgb = lerp(tint_color.rgb, tint_color2.rgb, gt);
        else
            tint_k *= 1.0 - gt;
    }
    col = lerp(col, tint_rgb, tint_k);
    if (frost_amount > 0.001)
        col += (noise - 0.5) * frost_amount * 0.12;

    // Specular rim highlight based on the light direction
    float ang = radians(light_angle + light_speed * elapsed_time);
    float2 L = float2(cos(ang), -sin(ang));
    // back_light replaces the hard-coded 0.4: at 0 the highlight is only on the light side
    float facing = max(dot(n, L), 0.0) + back_light * max(dot(n, -L), 0.0);
    float rim = pow(edge, 4.0) * facing;
    float edge_line = 1.0 - smoothstep(0.0, 1.5, -d);   // thin 1-2 px edge line
    col += highlight * (rim * 0.45 + edge_line * 0.25 * (back_light + facing));

    // Antialiased edge; with edge_feather > 1 the transition spreads over more pixels
    float aa = saturate(0.5 - d / feather);
    return float4(lerp(outside, saturate(col), aa), base.a);
}
