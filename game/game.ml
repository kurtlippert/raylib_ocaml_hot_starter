open Raylib
open Game_interface
open Yojson.Safe.Util

module Logic = struct
  type point = { mutable x : float; mutable y : float } [@@deriving yojson]
  type settings = { color : int; label : string } [@@deriving yojson]

  type state = {
    id : int;
    position : point;
    path : point list;
    settings : settings option;
    time : int;
  }
  [@@deriving yojson]

  let version = 1

  let init () =
    { id = 1; position = { x = 100.; y = 100. }; path = []; settings = None; time = 0 }

  let update s =
    s.position.x <- s.position.x +. 1.;
    if s.position.x > 800. then s.position.x <- 0.

  let draw s =
    begin_drawing ();
    clear_background Color.raywhite;
    draw_text (Printf.sprintf "Id: %i" s.id) 20 20 20 Color.black;
    draw_text (Printf.sprintf "Time: %i" s.time) 20 40 20 Color.black;
    draw_text "Hot Reload Demo!" 200 200 20 Color.black;
    draw_circle (int_of_float s.position.x) (int_of_float s.position.y) 20. Color.red;
    end_drawing ()

  (* Export as {"version":N, "state": <state-json>} *)
  let export_state (s : state) : string =
    let json =
      `Assoc [ ("version", `Int version); ("state", state_to_yojson s) ]
    in
    Yojson.Safe.to_string json

  (* Import supports wrapped {"version":..., "state":...} or bare state JSON. *)
  let import_state (str : string) : state option =
    try
      let json = Yojson.Safe.from_string str in
      (* Try wrapped form first *)
      let state_json =
        match json with
        | `Assoc _ -> (
            match member "state" json with
            | `Null -> json (* maybe the file is already the bare state *)
            | s -> s)
        | _ -> json
      in
      match state_of_yojson state_json with Ok s -> Some s | Error _ -> None
    with _ -> None
end

let () =
  match !Game_interface.current_register with
  | Some register -> register (module Logic : Game)
  | None -> prerr_endline "⚠️ No host loader found to register with!"
