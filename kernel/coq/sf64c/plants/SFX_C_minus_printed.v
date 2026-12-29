(* SFX_C.v: a small piece of C as data: what it means, and how it is printed. A look under ruling PO-3 (a) of 2026-12-23
   ("tries ... to print the C text of the steps from the model"). Scratch, private. The lead (Claude Opus 5.6).

   MEANING. Every value is a whole number from 0 to 2^32 - 1. Sums, differences and products are cut to 32 bits, as C
   does for uint32_t. A shift by 32 places or more has NO value here, because C leaves it undefined; so has a name that
   was never given a value. A comparison gives 0 or 1. A function may call only functions printed before it, so nothing
   recurses. A loop runs a fixed number of times.
   WHAT IS TRUSTED: that this meaning is C's (and a shader language's) for the text the printer makes. It is short so that
   it can be read. *)
From Coq Require Import ZArith List Bool String Ascii DecimalString.
Import ListNotations.
Open Scope string_scope.
Open Scope Z_scope.

Inductive op : Set := Add | Sub | Mul | And | Or | Xor | Shl | Shr | Lt | Le | Gt | Ge | Eq | Ne.
Inductive ex : Set := V (x : string) | N (n : Z) | B (o : op) (a b : ex).

(* a body, read from the front; the last argument is what comes after *)
Inductive cmd : Set :=
  | Fall                                              (* the end of a block that goes on after it *)
  | Ret (es : list ex)                                (* return these values *)
  | Dec (x : string) (e : ex) (k : cmd)               (* uint x = e; *)
  | Asg (x : string) (e : ex) (k : cmd)               (* x = e; *)
  | Cal (xs : list string) (f : string) (es : list ex) (k : cmd)   (* uint xs = f(es); *)
  | Cnd (c : ex) (t e : cmd) (k : cmd)                (* if (c) { t } else { e } *)
  | Rep (n : nat) (b : cmd) (k : cmd).                (* n times { b } *)

Record fn : Set := Fn { f_name : string; f_args : list string; f_outs : nat; f_body : cmd }.

(* ---- meaning ---- *)

Definition W : Z := 2 ^ 32.
Definition env : Set := list (string * Z).
(* look, by list_rect on e: no value for []; at (y, v) :: r, go stands for look x r *)
Definition look (x : string) (e : env) : option Z :=
  @list_rect (string * Z) (fun _ : env => option Z)
    None
    (fun yv _ go => let (y, v) := yv in if String.eqb x y then Some v else go) e.
Definition b01 (b : bool) : Z := if b then 1 else 0.

Definition doop (o : op) (a b : Z) : option Z :=
  match o with
  | Add => Some ((a + b) mod W) | Sub => Some ((a - b) mod W) | Mul => Some ((a * b) mod W)
  | And => Some (Z.land a b) | Or => Some (Z.lor a b) | Xor => Some (Z.lxor a b)
  | Shl => if b <? 32 then Some (Z.shiftl a b mod W) else None
  | Shr => if b <? 32 then Some (Z.shiftr a b) else None
  | Lt => Some (b01 (a <? b)) | Le => Some (b01 (a <=? b)) | Gt => Some (b01 (b <? a)) | Ge => Some (b01 (b <=? a))
  | Eq => Some (b01 (a =? b)) | Ne => Some (b01 (negb (a =? b)))
  end.
(* val, by ex_rect on e, the recursor Coq makes of the type ex: a case for V, one for N, one for B; at B o a b,
   va stands for val a r and vb for val b r *)
Definition val (e : ex) (r : env) : option Z :=
  ex_rect (fun _ : ex => option Z)
    (fun x => look x r)
    (fun n => if (0 <=? n) && (n <? W) then Some n else None)
    (fun o _ va _ vb => match va, vb with Some x, Some y => doop o x y | _, _ => None end) e.
(* vals, by list_rect on es: the empty list for []; at e :: t, go stands for vals t r *)
Definition vals (es : list ex) (r : env) : option (list Z) :=
  @list_rect ex (fun _ : list ex => option (list Z))
    (Some [])
    (fun e _ go => match val e r, go with Some v, Some vs => Some (v :: vs) | _, _ => None end) es.
(* give, by list_rect on xs: for [], r itself when no value is left over; at x :: xt, go vt stands for give xt vt r *)
Definition give (xs : list string) (vs : list Z) (r : env) : option env :=
  @list_rect string (fun _ : list string => list Z -> option env)
    (fun vs => match vs with [] => Some r | _ :: _ => None end)
    (fun x _ go vs => match vs with
                      | v :: vt => match go vt with Some r' => Some ((x, v) :: r') | None => None end
                      | [] => None end) xs vs.

Inductive out : Set := Go (r : env) | Val (vs : list Z).
Definition onward (o : option out) (k : env -> option out) : option out :=
  match o with Some (Go r) => k r | Some (Val vs) => Some (Val vs) | None => None end.
(* times, by nat_rect on n: go on for 0; at S m, go stands for times m f *)
Definition times (n : nat) (f : env -> option out) (r : env) : option out :=
  nat_rect (fun _ : nat => env -> option out)
    (fun r => Some (Go r))
    (fun _ go r => onward (f r) go) n r.

(* does, by cmd_rect on c, the recursor Coq makes of the type cmd: one case for each constructor, in its order above; go
   stands for does call k, dt, de and db for does call t, does call e and does call b *)
Definition does (call : string -> list Z -> option (list Z)) (c : cmd) (r : env) : option out :=
  cmd_rect (fun _ : cmd => env -> option out)
    (* Fall *) (fun r => Some (Go r))
    (* Ret *)  (fun es r => match vals es r with Some vs => Some (Val vs) | None => None end)
    (* Dec *)  (fun x e _ go r => match val e r with Some v => go ((x, v) :: r) | None => None end)
    (* Asg *)  (fun x e _ go r => match val e r with Some v => go ((x, v) :: r) | None => None end)
    (* Cal *)  (fun xs f es _ go r => match vals es r with
                     | Some vs => match call f vs with
                                  | Some ws => match give xs ws r with Some r' => go r' | None => None end
                                  | None => None end
                     | None => None end)
    (* Cnd *)  (fun c _ dt _ de _ go r => match val c r with
                   | Some v => onward (if v =? 0 then de r else dt r) go
                   | None => None end)
    (* Rep *)  (fun n _ db _ go r => onward (times n db r) go) c r.

(* a program is a list of functions, the last one first *)
(* call, by list_rect on p: no value for []; at F :: rest, go stands for call rest *)
Definition call (p : list fn) (f : string) (vs : list Z) : option (list Z) :=
  @list_rect fn (fun _ : list fn => string -> list Z -> option (list Z))
    (fun _ _ => None)
    (fun F _ go f vs =>
                 if String.eqb f (f_name F)
                 then match give (f_args F) vs [] with
                      | Some r => match does go (f_body F) r with Some (Val ws) => Some ws | _ => None end
                      | None => None end
                 else go f vs) p f vs.

(* what the meaning above takes for granted, checked by a computation: in each function every name is declared once, and
   only declared names are assigned to *)
(* decs and asgs, by cmd_rect on c: the cases in the order of cmd; go stands for the names of k, xt, xe and xb for those
   of t, of e and of b *)
Definition decs (c : cmd) : list string :=
  (cmd_rect (fun _ : cmd => list string)
    (* Fall *) []
    (* Ret *)  (fun _ => [])
    (* Dec *)  (fun x _ _ go => x :: go)
    (* Asg *)  (fun _ _ _ go => go)
    (* Cal *)  (fun xs _ _ _ go => xs ++ go)
    (* Cnd *)  (fun _ _ xt _ xe _ go => xt ++ xe ++ go)
    (* Rep *)  (fun _ _ xb _ go => xb ++ go) c)%list.
Definition asgs (c : cmd) : list string :=
  (cmd_rect (fun _ : cmd => list string)
    (* Fall *) []
    (* Ret *)  (fun _ => [])
    (* Dec *)  (fun _ _ _ go => go)
    (* Asg *)  (fun x _ _ go => x :: go)
    (* Cal *)  (fun _ _ _ _ go => go)
    (* Cnd *)  (fun _ _ xt _ xe _ go => xt ++ xe ++ go)
    (* Rep *)  (fun _ _ xb _ go => xb ++ go) c)%list.
Definition mem (x : string) (l : list string) : bool := existsb (String.eqb x) l.
(* once, by list_rect on l: true for []; at x :: t, go stands for once t *)
Definition once (l : list string) : bool :=
  @list_rect string (fun _ : list string => bool) true (fun x t go => negb (mem x t) && go) l.
Definition tidy (F : fn) : bool :=
  let d := (f_args F ++ decs (f_body F))%list in once d && forallb (fun x => mem x d) (asgs (f_body F)).
Definition all_tidy (p : list fn) : bool := once (map f_name p) && forallb tidy p.

(* ---- text ---- *)

Definition nl : string := String (ascii_of_nat 10) "".
Definition num (n : Z) : string := NilEmpty.string_of_uint (N.to_uint (Z.to_N n)) ++ "u".
(* sep, by list_rect on l: no text for []; at x :: t, go stands for sep s t *)
Definition sep (s : string) (l : list string) : string :=
  @list_rect string (fun _ : list string => string)
    ""
    (fun x t go => match t with [] => x | _ :: _ => x ++ s ++ go end) l.
Definition sign (o : op) : string :=
  match o with
  | Add => " + " | Sub => " + " | Mul => " * " | And => " & " | Or => " | " | Xor => " ^ " | Shl => " << " | Shr => " >> "
  | Lt => " < " | Le => " <= " | Gt => " > " | Ge => " >= " | Eq => " == " | Ne => " != "
  end.
Definition asks (o : op) : bool := match o with Lt | Le | Gt | Ge | Eq | Ne => true | _ => false end.
(* pex, by ex_rect on e: a case for V, one for N, one for B; at B o a b, pa stands for pex a and pb for pex b *)
Definition pex (e : ex) : string :=
  ex_rect (fun _ : ex => string)
    (fun x => x)
    (fun n => num n)
    (fun o _ pa _ pb => (if asks o then "U32(" else "(") ++ pa ++ sign o ++ pb ++ ")") e.
(* outs, by list_rect on es: no text for []; at e :: t, go j stands for outs j t *)
Definition outs (i : nat) (es : list string) : string :=
  @list_rect string (fun _ : list string => nat -> string)
    (fun _ => "")
    (fun e _ go i => "sfx_r.r" ++ NilEmpty.string_of_uint (Nat.to_uint i) ++ " = " ++ e ++ "; " ++ go (S i)) es i.
(* ins, by list_rect on xs: no text for []; at x :: t, go j stands for ins tmp j t *)
Definition ins (tmp : string) (i : nat) (xs : list string) : string :=
  @list_rect string (fun _ : list string => nat -> string)
    (fun _ => "")
    (fun x _ go i =>
      " uint " ++ x ++ " = " ++ tmp ++ ".r" ++ NilEmpty.string_of_uint (Nat.to_uint i) ++ ";" ++ go (S i)) xs i.
(* pcmd, by cmd_rect on c: the cases in the order of cmd; go j stands for pcmd j k, pt j, pe j and pb j for the text of
   t, of e and of b *)
Definition pcmd (i : string) (c : cmd) : string :=
  cmd_rect (fun _ : cmd => string -> string)
    (* Fall *) (fun _ => "")
    (* Ret *)  (fun es i => i ++ "{ sfx_t sfx_r = SFX_ZERO; " ++ outs 0 (map pex es) ++ "return sfx_r; }" ++ nl)
    (* Dec *)  (fun x e _ go i => i ++ "uint " ++ x ++ " = " ++ pex e ++ ";" ++ nl ++ go i)
    (* Asg *)  (fun x e _ go i => i ++ x ++ " = " ++ pex e ++ ";" ++ nl ++ go i)
    (* Cal *)  (fun xs f es _ go i => let tmp := "t_" ++ sep "_" xs in
      i ++ "sfx_t " ++ tmp ++ " = " ++ f ++ "(" ++ sep ", " (map pex es) ++ ");" ++ ins tmp 0 xs ++ nl ++ go i)
    (* Cnd *)  (fun c _ pt e pe _ go i =>
      i ++ "if (" ++ pex c ++ " != 0u) {" ++ nl ++ pt (i ++ "  ") ++
      (match e with Fall => i ++ "}" | _ => i ++ "} else {" ++ nl ++ pe (i ++ "  ") ++ i ++ "}" end) ++ nl ++ go i)
    (* Rep *)  (fun n _ pb _ go i =>
      i ++ "for (uint sfx_i = 0u; sfx_i < " ++ num (Z.of_nat n) ++ "; sfx_i++) {" ++ nl ++ pb (i ++ "  ") ++ i ++ "}" ++
      nl ++ go i) c i.
Definition pfn (F : fn) : string :=
  "FN sfx_t " ++ f_name F ++ "(" ++ sep ", " (map (fun x => "uint " ++ x) (f_args F)) ++ ") {" ++ nl ++
  pcmd "  " (f_body F) ++ "}" ++ nl.
Definition ptext (p : list fn) : string := sep nl (map pfn (rev p)).
