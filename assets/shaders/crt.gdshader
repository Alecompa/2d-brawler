shader_type canvas_item;
render_mode unshaded;
uniform bool wide=false;
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;

// Sample the center of each original pixel, then reconstruct a scanning beam
// at the physical display resolution. Keep the integer letterbox outside it.
void fragment() {
 vec2 size = wide ? vec2(640.0,360.0) : vec2(320.0,180.0);
 vec2 step_uv = fwidth(SCREEN_UV) / fwidth(UV) / size;
 vec2 origin = SCREEN_UV - UV*size*step_uv;
 vec2 q = UV*2.0-1.0;
 vec2 curved = q*(1.0+0.016*q.yx*q.yx);
 vec2 pos = (curved*0.5+0.5)*size;
 vec2 uv = origin + (floor(pos)+0.5)*step_uv;
 // Preserve the filtered arena edges through the curved glass. The mask
 // and scanlines still follow the CRT grid, independent of camera motion.
 if (wide) { uv = origin + pos * step_uv; }
 vec2 x = vec2(step_uv.x,0.0);
 vec2 y = vec2(0.0,step_uv.y);
 vec3 center=texture(screen,uv).rgb;
 vec3 left=texture(screen,uv-x).rgb;
 vec3 right=texture(screen,uv+x).rgb;
 vec3 halo=(left+right+texture(screen,uv+y).rgb+texture(screen,uv-y).rgb)*0.25;
 vec3 beam=mix(center,mix(left,right,step(0.5,fract(pos.x))),0.33*pow(abs(fract(pos.x)*2.0-1.0),3.0));
 beam.r=mix(beam.r,left.r,0.075);
 beam.b=mix(beam.b,right.b,0.075);
 float power_scale=smoothstep(1.0,3.0,step_uv.y/SCREEN_PIXEL_SIZE.y);
 float scan=0.5+0.5*cos(6.2831853*pos.y);
 vec3 mask=cos(2.0943951*(floor(FRAGCOORD.x)+vec3(0.0,1.0,2.0)));
 vec3 light=beam*(1.08-power_scale*(0.27*scan+0.09*mask))+0.23*halo*halo;
 float vignette=1.0-0.12*dot(q*q,q*q);
 vec2 edge=abs(curved)-vec2(0.965,0.94);
 float corner=length(max(edge*vec2(1.778,1.0),vec2(0.0)));
 COLOR=vec4(light*vignette*(1.0-smoothstep(0.055,0.062,corner)),1.0);
}
