open Raylib
open Game_logic_loader
open Game_logic_intf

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
  init_window 800 600 "Raylib OCaml Hot Reload";
  set_target_fps 60;

  (* Load initial logic *)
  let cmxs_path = "_build/default/game_logic/game_logic.cmxs" in
  let logic_module =
    ref (load_logic "_build/default/game_logic/game_logic.cmxs")
  in
  let module L = (val !logic_module : GameLogic) in
  let logic_version = ref L.version in
  let state = ref (Obj.repr (L.init ())) in

  (* track file modification time *)
  let last_mtime = try (Unix.stat cmxs_path).st_mtime with _ -> 0.0 in
  let last_mtime = ref last_mtime in

  while not (window_should_close ()) do
    (* Reload when the .cmxs on disk changes *)
    (try
       let st = Unix.stat cmxs_path in
       if st.st_mtime > !last_mtime then (
         last_mtime := st.st_mtime;
         (* Printf.printf "Detected change, reloading game logic...\n%!"; *)
         try
           (* 1) ask the old module to export a neutral representation *)
           let module Old = (val !logic_module : GameLogic) in
           let serialized =
             try
               let s_old = (Obj.obj !state : Old.state) in
               Old.export_state s_old
             with _ ->
               "" (* if export fails, pass empty string and fall back to init *)
           in

           (* 2) load the new module *)
           logic_module := load_logic cmxs_path;
           let module New = (val !logic_module : GameLogic) in
           (* 3) ask the new module to import the serialized state; fallback to init() *)
           (match New.import_state serialized with
           | Some migrated -> state := Obj.repr migrated
           | None -> state := Obj.repr (New.init ()));

           logic_version := New.version
         with Dynlink.Error err ->
           Printf.eprintf "Reload failed: %s\n%!" (Dynlink.error_message err))
     with Unix.Unix_error _ -> ());

    let module L = (val !logic_module : GameLogic) in
    let s = Obj.obj !state in
    L.update s;
    L.draw s
  done;

  close_window ()
