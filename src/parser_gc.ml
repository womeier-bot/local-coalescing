(* Minor collections scan the parser's deep stack. Give larger inputs
   more room between collections, capped at 128 MiB on 64-bit OCaml.
   Respect an explicit runtime heap setting. *)
let tune bytes =
  let explicit_size name =
    match Sys.getenv_opt name with
    | None -> false
    | Some opts ->
        String.split_on_char ',' opts
        |> List.exists (fun opt -> String.starts_with ~prefix:"s=" opt)
  in
  if not (explicit_size "OCAMLRUNPARAM" || explicit_size "CAMLRUNPARAM") then
    let gc = Gc.get () in
    let words = min bytes (1 lsl 19) * 32 in
    if words > gc.minor_heap_size then
      Gc.set { gc with minor_heap_size = words }
