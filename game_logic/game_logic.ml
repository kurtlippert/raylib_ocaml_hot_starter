open Raylib
open Game_logic_intf

module Logic = struct
  type state = { mutable x : float; mutable y : float }

  let version = 1
  let init () = { x = 100.; y = 100. }

  let update s =
    s.x <- s.x +. 1.;
    if s.x > 800. then s.x <- 0.

  let draw s =
    begin_drawing ();
    clear_background Color.raywhite;
    draw_text "Hot Reload Demo!" 200 200 20 Color.black;
    draw_circle (int_of_float s.x) (int_of_float s.y) 20. Color.red;
    end_drawing ()

  (* Export to a neutral text format: "x y time" *)
  let export_state s =
    (* Printf.sprintf "%f %f %d" s.x s.y s.time *)
    Printf.sprintf "%f %f" s.x s.y

  (* Try to parse the neutral format. Return None on parse failure. *)
  let import_state str =
    try
      (* Scanf.sscanf str "%f %f %d" (fun x y t -> Some { x; y; time = t }) *)
      Scanf.sscanf str "%f %f" (fun x y -> Some { x; y })
    with _ -> None
end

let () =
  match !Game_logic_intf.current_register with
  | Some register -> register (module Logic : GameLogic)
  | None -> prerr_endline "⚠️ No host loader found to register with!"
