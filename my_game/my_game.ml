open Game_interface

module MyGame = struct
  type state = State.state

  let version = State.version
  let init = State.init
  let update = Update.update
  let draw = Draw.draw
  let export_state = State.export_state
  let import_state = State.import_state
end

let () =
  match !Game_interface.current_register with
  | Some register -> register (module MyGame : Game)
  | None -> prerr_endline "⚠️ No host loader found to register with!"