open Raylib
open State

let draw (s : state) =
  begin_drawing ();
  clear_background Color.raywhite;
  draw_text (Printf.sprintf "time: %d" s.time) 10 30 20 Color.black;
  draw_circle (int_of_float s.position.x) (int_of_float s.position.y) 20. Color.blue;
  end_drawing ()
