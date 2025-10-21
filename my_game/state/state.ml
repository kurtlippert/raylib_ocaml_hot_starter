open Yojson.Safe.Util

type point = { mutable x : float; mutable y : float } [@@deriving yojson]
type settings = { color : int; label : string } [@@deriving yojson]

type state = {
  id : int;
  position : point;
  path : point list;
  settings : settings option;
  mutable timer : float;
  mutable time : int;
}
[@@deriving yojson]

let version = 1

let init () =
  {
    id = 1;
    position = { x = 100.; y = 100. };
    path = [];
    settings = None;
    time = 0;
    timer = 0.;
  }

let export_state (s : state) : string =
  let json =
    `Assoc [ ("version", `Int version); ("state", state_to_yojson s) ]
  in
  Yojson.Safe.to_string json

let import_state (str : string) : state option =
  try
    let json = Yojson.Safe.from_string str in
    let state_json =
      match json with
      | `Assoc _ -> ( match member "state" json with `Null -> json | s -> s)
      | _ -> json
    in
    match state_of_yojson state_json with Ok s -> Some s | Error _ -> None
  with _ -> None
