module type GameLogic = sig
  type state

  (* module version number, bump this when you change the state's shape *)
  val version : int

  val init : unit -> state
  val update : state -> unit
  val draw : state -> unit

  (* Export the state's data to a neutral string (JSON, space-separated, etc.). *)
  val export_state : state -> string

  (* Try to import the neutral string into the new state's shape.
     Return Some new_state when possible, or None to indicate "can't import". *)
  val import_state : string -> state option
end

(* Global registry hook shared across dynlinked modules *)
let current_register : ((module GameLogic) -> unit) option ref = ref None
