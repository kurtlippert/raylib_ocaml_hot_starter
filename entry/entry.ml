open Raylib
open Game_loader
open Game_interface

(* Force-link a minimal Yojson symbol into the host so dynlinked plugins can resolve Yojson *)
let () = try ignore (Yojson.Safe.to_string `Null) with _ -> ()

(* force-link ppx_deriving_yojson.runtime symbol used by generated code *)
let () =
  try
    (* Reference the runtime value without applying it to avoid type errors.
       This is enough to force the symbol to be linked into the host. *)
    ignore Ppx_deriving_yojson_runtime.map_bind
  with _ -> ()

let () =
  (* raylib startup config *)
  init_window 400 300 "Raylib OCaml Hot Reload";
  set_target_fps 60;

  (* Load initial logic *)
  let cmxs_path = "_build/default/my_game/my_game.cmxs" in
  let game_ref = ref (load_game cmxs_path) in
  let module GameModule = (val !game_ref : Game) in
  let game_version_ref = ref GameModule.version in
  let state = ref (Obj.repr (GameModule.init ())) in

  (* track file modification time *)
  let last_mtime = try (Unix.stat cmxs_path).st_mtime with _ -> 0.0 in
  let last_mtime = ref last_mtime in

  while not (window_should_close ()) do
    (* Reload when the .cmxs on disk changes *)
    (try
       let st = Unix.stat cmxs_path in
       if st.st_mtime > !last_mtime then (
         last_mtime := st.st_mtime;
         try
           (* 1. ask the old module to export a neutral representation *)
           let module Old = (val !game_ref : Game) in
           let serialized =
             try
               let s_old = (Obj.obj !state : Old.state) in
               Old.export_state s_old
             with _ ->
               "" (* if export fails, pass empty string and fall back to init *)
           in

           (* 2. load the new module *)
           game_ref := load_game cmxs_path;
           let module New = (val !game_ref : Game) in
           (match New.import_state serialized with
           | Some migrated -> state := Obj.repr migrated
           | None -> state := Obj.repr (New.init ()));

           game_version_ref := New.version
         with Dynlink.Error err ->
           Printf.eprintf "Reload failed: %s\n%!" (Dynlink.error_message err))
     with Unix.Unix_error _ -> ());

    let module GameModule = (val !game_ref : Game) in
    let new_state = Obj.obj !state in
    GameModule.update new_state;
    GameModule.draw new_state
  done;

  close_window ()
