open Raylib
open Game_logic_loader
open Game_logic_intf


let () =
  init_window 800 600 "Raylib OCaml Hot Reload";
  set_target_fps 60;

  (* Load initial logic *)
  let cmxs_path = "_build/default/game_logic/game_logic.cmxs" in
  let logic_module = ref (load_logic "_build/default/game_logic/game_logic.cmxs") in
  let module L = (val !logic_module : GameLogic) in
  let state = ref (Obj.repr (L.init ())) in  (* store opaquely *)

  (* track file modification time *)
  let last_mtime =
    try (Unix.stat cmxs_path).st_mtime with _ -> 0.0
  in
  let last_mtime = ref last_mtime in

  while not (window_should_close ()) do
    (* Reload when the .cmxs on disk changes *)
    (try
       let st = Unix.stat cmxs_path in
       if st.st_mtime > !last_mtime then begin
         last_mtime := st.st_mtime;
         (* Printf.printf "Detected change, reloading game logic...\n%!"; *)
         try
           (* preserve opaque state across the reload *)
           let prev_state = !state in
           logic_module := load_logic cmxs_path;
           (* keep prev_state rather than reinitializing:
              state stays as Obj.repr of the previous module's state *)
           state := prev_state
         with Dynlink.Error err ->
           Printf.eprintf "Reload failed: %s\n%!" (Dynlink.error_message err)
       end
     with Unix.Unix_error _ -> ());

    let module L = (val !logic_module : GameLogic) in
    let s = Obj.obj !state in
    L.update s;
    L.draw s;
  done;

  close_window ()
