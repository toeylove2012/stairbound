// The camera of the big moves: fixed, high, the same for every move. Stage pixel (1600 x 900) -> point on the floor (y = 0).
uniform vec3 cam_pos; uniform mat3 cam_rot; uniform float cam_f = 1679.0;
vec2 ground(vec2 px) { vec3 d = cam_rot * vec3((px.x - 800.0) / cam_f, -(px.y - 450.0) / cam_f, -1.0); return (cam_pos + d * (-cam_pos.y / d.y)).xz; }
