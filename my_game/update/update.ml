open State

let update (s : state) =
  s.position.x <- s.position.x +. 1.;
  if s.position.x > 800. then s.position.x <- 0.;

  let dt = Raylib.get_frame_time() in
  let fps = Raylib.get_fps() in
  s.timer <- s.timer +. dt;
  s.time <- Float.to_int s.timer;
  if s.timer >= (float)fps then
    s.time <- s.time + 1;
  