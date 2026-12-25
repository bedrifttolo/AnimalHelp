shader_type spatial;
render_mode specular_disabled, cull_back;
// Clothes with a lining of their own: only the side that is seen is drawn, so the lining never shines through.
#include "res://shaders/avatar_cloth.gdshaderinc"
