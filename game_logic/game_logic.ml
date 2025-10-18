open Raylib
open Game_logic_intf

module Logic = struct
  type state = { mutable x : float; mutable y : float }

  let init () = { x = 100.; y = 100. }

  let update s =
    s.x <- s.x +. 1.;
    if s.x > 800. then s.x <- 0.

  let draw s =
    begin_drawing ();
    clear_background Color.raywhite;
    draw_text "Hot Reload Demo! - EDIT" 200 200 20 Color.black;
    draw_circle (int_of_float s.x) (int_of_float s.y) 20. Color.red;
    end_drawing ()
end

let () =
  match !Game_logic_intf.current_register with
  | Some register -> register (module Logic : GameLogic)
  | None -> prerr_endline "⚠️ No host loader found to register with!"
