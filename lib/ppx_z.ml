open Ppxlib

let expander = object
  inherit Ast_traverse.map as super

  method! expression expr =
    (* recursively process sub-expressions *)
    let expr = super#expression expr in
    let loc = expr.pexp_loc in

    match expr.pexp_desc with
    (* pattern match on integer with 'Z' suffix *)
    | Pexp_constant (Pconst_integer (number_string, Some 'Z')) ->
        let string_ast = Ast_builder.Default.estring ~loc number_string in
        [%expr Z.of_string [%e string_ast]]

    | _ -> expr
end

(* register ppxlib *)
let () =
  Driver.register_transformation "zarith_suffix"
    ~impl:expander#structure