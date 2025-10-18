open Raylib
open Game_logic_loader
open Game_logic_intf


let () =
  init_window 800 600 "Raylib OCaml Hot Reload";
  set_target_fps 60;

  (* Load initial logic *)
  let logic_module = ref (load_logic "_build/default/game_logic/game_logic.cmxs") in
  let module L = (val !logic_module : GameLogic) in
  let state = ref (Obj.repr (L.init ())) in  (* store opaquely *)

  while not (window_should_close ()) do
    if is_key_pressed Key.R then (
      Printf.printf "Reloading game logic...\n%!";
      try
        logic_module := load_logic "_build/default/game_logic/game_logic.cmxs";
        let module L = (val !logic_module : GameLogic) in
        state := Obj.repr (L.init ())  (* reinit opaque state *)
      with Dynlink.Error err ->
        Printf.eprintf "Reload failed: %s\n%!" (Dynlink.error_message err)
    );

    let module L = (val !logic_module : GameLogic) in
    let s = Obj.obj !state in
    L.update s;
    L.draw s;
  done;

  close_window ()
