// Liquid Glass para OBS Studio (plugin obs-shaderfilter, modo "User-defined shader")
// Dibuja un panel de vidrio con desenfoque, refracción en el bisel, dispersión de color,
// tinte, brillo de borde y sombra sobre la imagen de la fuente o escena donde se aplique.
// Para varios paneles, agrega el filtro varias veces.

uniform float panel_x<
    string label = "Centro X (%)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 100.0; float step = 0.1;
> = 50.0;

uniform float panel_y<
    string label = "Centro Y (%)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 100.0; float step = 0.1;
> = 50.0;

uniform float panel_w<
    string label = "Ancho (%)";
    string widget_type = "slider";
    float minimum = 1.0; float maximum = 100.0; float step = 0.1;
> = 40.0;

uniform float panel_h<
    string label = "Alto (%)";
    string widget_type = "slider";
    float minimum = 1.0; float maximum = 100.0; float step = 0.1;
> = 25.0;

uniform float corner_radius<
    string label = "Radio de esquinas (px)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 500.0; float step = 1.0;
> = 60.0;

// Exponente de superelipse en las esquinas. 2 = arco circular (rectángulo redondeado normal);
// 4–6 = esquina "continua" estilo Apple (squircle): la curva arranca antes y más suave, sin el
// quiebre visible donde el lado recto se junta con el arco. Para una cápsula (barra) deja 2.
uniform float squircle<
    string label = "Forma de esquina (2 circular, 5 squircle iOS)";
    string widget_type = "slider";
    float minimum = 2.0; float maximum = 8.0; float step = 0.1;
> = 2.0;

// Ancho de la transición en la orilla. 1 = antialias normal; más alto suaviza el contorno
// (útil a 4K o si el panel se escala).
uniform float edge_feather<
    string label = "Suavizado del borde (px)";
    string widget_type = "slider";
    float minimum = 1.0; float maximum = 20.0; float step = 0.1;
> = 1.0;

uniform float blur_radius<
    string label = "Desenfoque (px)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 40.0; float step = 0.5;
> = 10.0;

uniform float refraction<
    string label = "Refraccion (px, negativo = lupa)";
    string widget_type = "slider";
    float minimum = -150.0; float maximum = 150.0; float step = 1.0;
> = 45.0;

// Zoom de todo el interior hacia el centro del panel, como una lente gruesa. Distinto de la
// refracción, que solo deforma el bisel. 1 = sin zoom; 1.03–1.08 es sutil y se ve natural.
uniform float magnification<
    string label = "Magnificacion del interior";
    string widget_type = "slider";
    float minimum = 0.8; float maximum = 1.5; float step = 0.01;
> = 1.0;

uniform float bezel<
    string label = "Ancho del bisel (px)";
    string widget_type = "slider";
    float minimum = 1.0; float maximum = 250.0; float step = 1.0;
> = 40.0;

uniform float dispersion<
    string label = "Dispersion de color";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 1.0; float step = 0.01;
> = 0.25;

uniform float saturation<
    string label = "Saturacion";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 2.0; float step = 0.01;
> = 1.3;

uniform float4 tint_color = {1.0, 1.0, 1.0, 1.0};

// Degradado del tinte. 0 = un solo color (como antes). 1 = de tint_color a tint_color2.
// 2 = de tint_color a sin tinte: el vidrio pasa de teñido a limpio.
uniform int tint_gradient<
    string label = "Degradado del tinte";
    string widget_type = "select";
    int    option_0_value = 0; string option_0_label = "Sin degradado (un color)";
    int    option_1_value = 1; string option_1_label = "De un color a otro (tint_color2)";
    int    option_2_value = 2; string option_2_label = "De un color a transparente";
> = 0;

uniform float4 tint_color2 = {0.35, 0.6, 1.0, 1.0};

// Hacia dónde va el degradado: tint_color en un lado y tint_color2 (o nada de tinte) en el opuesto.
// Mismo criterio que el ángulo de la luz: 0 = hacia la derecha, 90 = hacia arriba.
uniform float tint_angle<
    string label = "Angulo del degradado (0 = hacia la derecha, 90 = hacia arriba)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 360.0; float step = 1.0;
> = 0.0;

uniform float tint_amount<
    string label = "Cantidad de tinte";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 1.0; float step = 0.01;
> = 0.12;

uniform float highlight<
    string label = "Brillo de borde";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 2.0; float step = 0.01;
> = 0.8;

uniform float light_angle<
    string label = "Angulo de la luz (grados)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 360.0; float step = 1.0;
> = 135.0;

uniform float light_speed<
    string label = "Giro de la luz (grados/s)";
    string widget_type = "slider";
    float minimum = -180.0; float maximum = 180.0; float step = 1.0;
> = 0.0;

uniform float shadow_opacity<
    string label = "Opacidad de sombra";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 1.0; float step = 0.01;
> = 0.35;

uniform float shadow_size<
    string label = "Tamano de sombra (px)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 200.0; float step = 1.0;
> = 40.0;

uniform float liquid_wave<
    string label = "Ondulacion liquida (px)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 30.0; float step = 0.5;
> = 0.0;

uniform float liquid_speed<
    string label = "Velocidad de ondulacion";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 10.0; float step = 0.1;
> = 1.5;

uniform float frost_amount<
    string label = "Grano de escarcha (Frost)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 1.0; float step = 0.01;
> = 0.0;

// 0 = perfil suave (edge², el original); 1 = perfil convexo circular tipo iOS.
// El circular concentra casi todo el desplazamiento en los últimos píxeles de la orilla, así el
// fondo se "comprime y envuelve" junto al borde y el vidrio se ve grueso en vez de plano.
uniform float bezel_profile<
    string label = "Perfil del bisel (0 suave, 1 convexo iOS)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 1.0; float step = 0.01;
> = 0.0;

// Cuánto se desvanece el tinte hacia la orilla (0 = tinte parejo; 1 = sin tinte en el borde).
// Por qué: en iOS un vidrio muy oscuro (barra de búsqueda, Siri) sigue viéndose como vidrio
// porque el bisel deja ver el fondo brillante y refractado aunque el centro sea casi negro.
// Con tinte parejo, un tinte negro fuerte convierte la pieza en una mancha negra plana.
uniform float tint_edge<
    string label = "Tinte en el bisel (1 = se desvanece)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 1.0; float step = 0.01;
> = 0.0;

// Cuánto brillo recibe el lado del borde opuesto a la luz. Antes era un 0.4 fijo. iOS varía:
// los botones del Centro de control iluminan dos lados opuestos (~0.7) y las barras oscuras
// apenas el lado contrario (~0.3). 0 = brillo solo del lado de la luz.
uniform float back_light<
    string label = "Luz del lado opuesto";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 1.0; float step = 0.01;
> = 0.4;

// Hash rápido sin texturas para rotación de muestras y efecto escarcha.
// Por qué no el clásico frac(sin(dot(p, ...)) * 43758.5453): con coordenadas en píxeles el
// argumento de sin() llega a ~150,000 y en varias GPUs (Intel, algunas AMD, OpenGL en general)
// sin() pierde precisión a esa escala; el "ruido" sale con patrones o franjas visibles.
// Este hash (Dave Hoskins, "Hash without Sine") solo usa frac/multiplicaciones, así que
// se ve igual en cualquier GPU y backend (D3D11 u OpenGL).
float hash12(float2 p)
{
    float3 p3 = frac(float3(p.x, p.y, p.x) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return frac((p3.x + p3.y) * p3.z);
}

// Norma Ln de un vector con componentes >= 0: (x^n + y^n)^(1/n). Con n = 2 es length().
// Se divide entre la componente mayor antes de elevar para no perder precisión con
// valores chicos (0.01^8 ya se pierde en float).
float lengthN(float2 q, float n)
{
    float m = max(q.x, q.y);
    if (m < 0.0001)
        return 0.0;
    float2 u = q / m;
    return m * pow(pow(u.x, n) + pow(u.y, n), 1.0 / n);
}

// Distancia con signo a un rectángulo de esquinas redondeadas (negativa adentro).
// sq = exponente de la esquina: 2 = arco circular, >2 = superelipse (squircle).
// Con sq > 2 la distancia es aproximada (hasta ~25% de error en la diagonal con sq = 6), lo
// cual no se nota: solo se usa para el antialias, el ancho del bisel y la sombra.
float sdRoundBox(float2 p, float2 b, float r, float sq)
{
    float2 q = abs(p) - b + float2(r, r);
    float2 qc = max(q, float2(0.0, 0.0));
    float corner = (sq <= 2.001) ? length(qc) : lengthN(qc, sq);
    return corner + min(max(q.x, q.y), 0.0) - r;
}

// Desenfoque en disco con 32 muestras en espiral (ángulo áureo) y peso gaussiano.
// Por qué 32 y no 16: con radios grandes, 16 muestras quedan tan separadas que en vez de un
// blur se ven "copias" nítidas superpuestas (bloques y rayas). El peso gaussiano hace que el
// anillo exterior, que es el que más delata las copias, aporte poco, como un blur real.
float3 sampleBlur(float2 uv, float radius_px, float rot_offset, float t_offset)
{
    if (radius_px < 0.5)
        return image.Sample(textureSampler, uv).rgb;

    float3 acc = float3(0.0, 0.0, 0.0);
    float w_sum = 0.0;
    float fi = 0.0;
    for (int i = 0; i < 32; i++) {
        float a = fi * 2.39996323 + rot_offset;
        float t = sqrt((fi + t_offset) / 32.0);     // 0..1, reparto uniforme en el disco
        float w = exp(-2.5 * t * t);                // gaussiana: el borde del disco pesa ~8%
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

    // Fuera del panel: sombra suave desplazada hacia abajo
    float ds = sdRoundBox(p - float2(0.0, shadow_size * 0.35), half_size, r, sq);
    float sh = (1.0 - smoothstep(0.0, max(shadow_size, 0.001), ds)) * shadow_opacity;
    float3 outside = base.rgb * (1.0 - sh);

    float feather = max(edge_feather, 1.0);
    if (d > 0.5 * feather + 0.5)
        return float4(outside, base.a);

    // Normal analítica suave del bisel (evita 4 llamadas extra a sdRoundBox y pliegues a 45°)
    float r_bezel = min(max(r, bezel), min(half_size.x, half_size.y));
    float2 q_n = abs(p) - half_size + float2(r_bezel, r_bezel);
    float2 n_corner = max(q_n, float2(0.0, 0.0));
    float2 n_inside = (q_n.x > q_n.y) ? float2(1.0, 0.0) : float2(0.0, 1.0);
    // Gradiente de la superelipse: q^(sq-1). Con sq = 2 es q, igual que antes.
    // Se normaliza por la componente mayor antes del pow por la misma razón que en lengthN.
    float m_c = max(n_corner.x, n_corner.y);
    float2 n_dir = (m_c > 0.0001) ? pow(n_corner / m_c, float2(sq - 1.0, sq - 1.0)) : n_inside;
    float2 sgn = float2(p.x >= 0.0 ? 1.0 : -1.0, p.y >= 0.0 ? 1.0 : -1.0);
    float2 n = (n_dir * sgn) / max(length(n_dir), 0.0001);

    // 1 justo en el borde, 0 en la zona plana del centro
    float edge = 1.0 - saturate(-d / max(bezel, 1.0));
    // Perfil circular: 1 - sqrt(1 - edge²) es la "altura" de un cuarto de círculo; su pendiente
    // se dispara en la orilla, que es donde iOS comprime el fondo.
    float lens_circ = 1.0 - sqrt(saturate(1.0 - edge * edge));
    float lens = lerp(edge * edge, lens_circ, bezel_profile);

    // Ondulación líquida opcional en el vidrio y la normal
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

    // Refracción: el bisel muestra el contenido desplazado, como un borde de vidrio convexo
    float2 disp_px = n * (refraction * lens) + wave_offset_px;
    float2 disp = disp_px * uv_pixel_interval;

    // Magnificación: el punto p del vidrio muestra el fondo en p / magnification (más cerca del
    // centro del panel), así el interior se ve ampliado. Con 1.0 queda uv exacto.
    float2 uv_in = uv - p * (1.0 - 1.0 / max(magnification, 0.01)) * uv_pixel_interval;

    // Ruido por píxel para escarcha (rota el disco de desenfoque y añade grano sutil)
    // Se usa p (relativo al centro del panel) y no pos (absoluto en pantalla) para que el grano
    // quede "pegado" al vidrio: si el panel se anima (Move Transition, etc.), la escarcha se mueve
    // con él en vez de verse como una textura fija sobre la que el panel se desliza.
    float noise = hash12(p);
    float rot = (frost_amount > 0.001) ? (noise * 6.2831853 * saturate(frost_amount * 2.0)) : 0.0;

    // Jitter del disco de desenfoque por píxel (interleaved gradient noise, Jimenez 2014): gira el
    // espiral y desplaza los radios un poco distinto en cada píxel. Por qué: con 32 muestras fijas,
    // cada muestra cambia de golpe al cruzar una orilla nítida (texto blanco, líneas), y con radios
    // grandes eso se ve como arcos o copias escalonadas. Con jitter esos escalones se vuelven un grano
    // finísimo que no se nota. No cuesta lecturas extra: el ángulo ya se calculaba por píxel.
    float ign = frac(52.9829189 * frac(dot(floor(pos), float2(0.06711056, 0.00583715))));
    rot += ign * 6.2831853;
    float t_off = frac(ign * 7.0);

    // Optimización: 1 sola pasada de blur si no hay dispersión perceptible en este píxel
    float3 col;
    if (dispersion < 0.001 || length(disp_px) * dispersion < 0.15) {
        col = sampleBlur(uv_in + disp, blur_radius, rot, t_off);
    } else {
        col.r = sampleBlur(uv_in + disp * (1.0 + dispersion), blur_radius, rot, t_off).r;
        col.g = sampleBlur(uv_in + disp, blur_radius, rot, t_off).g;
        col.b = sampleBlur(uv_in + disp * (1.0 - dispersion), blur_radius, rot, t_off).b;
    }

    // Saturación, tinte y grano de escarcha
    float lum = dot(col, float3(0.2126, 0.7152, 0.0722));
    col = lerp(float3(lum, lum, lum), col, saturation);
    // edge vale 1 en la orilla y 0 en la zona plana: el tinte se reduce solo dentro del bisel
    float tint_k = tint_amount * (1.0 - tint_edge * edge);
    float3 tint_rgb = tint_color.rgb;
    if (tint_gradient > 0) {
        // gt = 0 en el lado de tint_color y 1 en el opuesto.
        // ext es la mitad del panel medida en la dirección del degradado: así va justo de orilla a
        // orilla con cualquier ángulo.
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

    // Brillo especular en el borde según la dirección de la luz
    float ang = radians(light_angle + light_speed * elapsed_time);
    float2 L = float2(cos(ang), -sin(ang));
    // back_light reemplaza al 0.4 fijo: con 0 el reflejo queda solo del lado de la luz
    float facing = max(dot(n, L), 0.0) + back_light * max(dot(n, -L), 0.0);
    float rim = pow(edge, 4.0) * facing;
    float edge_line = 1.0 - smoothstep(0.0, 1.5, -d);   // filo fino de 1-2 px
    col += highlight * (rim * 0.45 + edge_line * 0.25 * (back_light + facing));

    // Borde antialias; con edge_feather > 1 la transición se reparte en más píxeles
    float aa = saturate(0.5 - d / feather);
    return float4(lerp(outside, saturate(col), aa), base.a);
}
