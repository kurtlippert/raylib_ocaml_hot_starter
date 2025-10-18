module type GameLogic = sig
  type state
  val init : unit -> state
  val update : state -> unit
  val draw : state -> unit
end

(* Global registry hook shared across dynlinked modules *)
let current_register : ((module GameLogic) -> unit) option ref = ref None
