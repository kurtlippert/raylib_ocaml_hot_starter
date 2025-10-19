module type Game = sig
  type state

  (* running state version; bumped automatically during state changes *)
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

(* Global registry hook shared across dynlinked modules.
   NOTE: dont understand this yet. AI genned this *)
let current_register : ((module Game) -> unit) option ref = ref None
