let () =
  (* let result = Test.MyMath.factorial (Z.of_int 5) in *)
  let result = Test.MyMath.factorial 120Z in
  Printf.printf "The factorial of 120 is: %s\n" 
    (Prims.string_of_int result)