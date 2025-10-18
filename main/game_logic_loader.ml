open Game_logic_intf

let registry : (module GameLogic) option ref = ref None

let register (m : (module GameLogic)) =
  registry := Some m

let get_registered () : (module GameLogic) =
  match !registry with
  | Some m -> m
  | None -> failwith "No game logic registered"

let copy_file src dst =
  let ic = open_in_bin src in
  let oc = open_out_bin dst in
  really_input_string ic (in_channel_length ic)
  |> output_string oc;
  close_in ic;
  close_out oc

let load_logic path : (module GameLogic) =
  Game_logic_intf.current_register := Some register;  (* 👈 make it visible to plugin *)

  let unique_path = Printf.sprintf "%s_%f.cmxs" path (Unix.gettimeofday ()) in
  copy_file path unique_path;
  Dynlink.loadfile_private unique_path;
  get_registered ()
