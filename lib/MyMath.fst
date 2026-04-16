module MyMath
open FStar.Mul

(* F* guarantees this only accepts positive integers and terminates *)
// hide function from export to ocaml
private let rec fact (n:nat) : nat =
  if n = 0 then 1
  else n * fact (n - 1)

// (n/2)^(n/2) <= n! <= n^n
let rec pow (a:nat) (b:nat) : GTot nat =
  if b = 0 then 1 else a * pow a (b - 1)

// lemma: Monotonicity of exponentiation base
// a <= b -> a^n <= b^n
let rec pow_mono_base (a:nat) (b:nat) (n:nat) : Lemma
  (requires a <= b)
  (ensures pow a n <= pow b n) =
  if n = 0 then ()
  else pow_mono_base a b (n - 1)

// upper bound: n! <= n^n
// natively using induction.
let rec fact_upper_bound (n:nat) : Lemma
  (ensures fact n <= pow n n) =
  if n = 0 then ()
  else (
    // IH: (n-1)! <= (n-1)^(n-1)
    fact_upper_bound (n - 1);
    
    // n * (n-1)! <= n * (n-1)^(n-1)
    // <=> n! <= n * (n-1)^(n-1)
    
    // from lemma: n-1 <= n => (n-1)^(n-1) <= n^(n-1)
    pow_mono_base (n - 1) n (n - 1);
    
    // (n-1)^(n-1) <= n^(n-1)
    // => n * (n-1)^(n-1) <= n * n^(n-1) = n^n
    // n! <= n * (n-1)^(n-1) <= n^n
    ()
  )

// lower bound: (n/2)^(n/2) <= n!
// first show n! = 1*2*...*n
// split into 1*...*n/2 and (n/2+1)*...*n
// lower half >= 1, upper half >= (n/2)^(n/2) (each term >= n/2)

// e.g., prod_from 3 2 = 3 * 4
// needs Tot (not GTot) to eagerly unroll
let rec prod_from (start:nat) (count:nat) : Tot nat (decreases count) =
  if count = 0 then 1
  else start * prod_from (start + 1) (count - 1)

// Prod >= 1
let rec lemma_prod_pos (start:nat{start >= 1}) (count:nat) : Lemma
  (ensures prod_from start count >= 1) 
  (decreases count) =
  if count = 0 then ()
  else lemma_prod_pos (start + 1) (count - 1)

// split prod is prod of split
#push-options "--split_queries always"
let rec lemma_prod_split (start:nat) (c1:nat) (c2:nat) : Lemma
  (ensures prod_from start (c1 + c2) = prod_from start c1 * prod_from (start + c1) c2) 
  (decreases c1) =
  if c1 = 0 then ()
  else lemma_prod_split (start + 1) (c1 - 1) c2
#pop-options

// n! = 1*2*...*n = prod 1 n
let rec lemma_fact_is_prod (n:nat) : Lemma
  (ensures fact n = prod_from 1 n) =
  if n = 0 then ()
  else (
    lemma_fact_is_prod (n - 1);
    lemma_prod_split 1 (n - 1) 1
  )

// a*(a+1)*...*(a+n-1) >= a^n for a >= 1
let rec lemma_prod_ge_pow (start:nat) (base:nat) (count:nat) : Lemma
  (requires start >= base)
  (ensures prod_from start count >= pow base count) 
  (decreases count) =
  if count = 0 then ()
  else (
    lemma_prod_ge_pow (start + 1) base (count - 1)
  )

let fact_lower_bound_core (n:nat{n >= 2}) : Lemma
  (ensures fact n >= pow (n / 2) (n / 2)) =
  let half = n / 2 in
  let rem = n - half in // rem >= half (n/2 truncates)
  lemma_fact_is_prod n;
  // lower and upper halves: 1*2*...*rem and (rem+1)*...*n (half terms)
  lemma_prod_split 1 rem half;
  // lower >= 1
  lemma_prod_pos 1 rem;
  // top is >= (n/2)^(n/2)
  // (1+rem) > half (rem >= half); half = n/2
  lemma_prod_ge_pow (1 + rem) half half
  // n! >= 1*top_half >= (n/2)^(n/2)

let fact_lower_bound (n:nat) : Lemma
  (ensures fact n >= pow (n / 2) (n / 2)) =
  if n = 0 then ()
  else if n = 1 then ()
  else fact_lower_bound_core n

val factorial (n:nat) : Pure nat
  (requires True)
  (ensures fun result -> pow (n / 2) (n / 2) <= result /\ result <= pow n n)
let factorial n =
  fact_upper_bound n;
  fact_lower_bound n;
  fact n
