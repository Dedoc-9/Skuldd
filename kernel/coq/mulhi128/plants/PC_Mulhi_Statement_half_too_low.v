(* PC_Mulhi_Statement.v: the pilot's stage 1 statement (rulings PC-2 (c), MH-2 (a)), over the word contract
   version 2 (PC_W32_Contract.v, sha256 c1ec02e3ac56427f772606a91f3424c4bc41f4840cce05b49eb62d5744bb6830). A
   statement file: definitions only, no proof. Frozen by sha256 before any program or proof of stage 1 exists; a
   change is a new version beside this one. Who read it before the freeze is written beside the freeze, not here.
   Written by the assistant (Fable 5.2) on 2026-12-14; draft 2, words of the comments only, by the assistant
   (Claude Opus 5.6) on 2026-12-28 after two readings. Scratch. Its plain reading is PC-MULHI-STATEMENT-READING.md.

   What it states, in two parts:
   1. Mulhi_Steps_Statement p: the program p, of 16 inputs and 8 outputs, gives on inputs that are each below 2^16
      the outputs that the steps of mulhi_l give.
   2. Mulhi_Value_Statement: for two lists of eight limbs, each below 2^16, the steps of mulhi_l give the eight
      limbs of the integer part of (the first number times the second) / 2^128.

   mulhi_l is the kernel repository's transcription of crql_mulhi. Its records name the second version of crql.h; at
   the commit below the file is the third version, where crql_mulhi stands on lines 44 to 64. mulhi_l, every
   definition it rests on, and val, limbsn and lim are copied here from three files of that repository at commit
   da9ade0f54518e0e0b24ca05f54841382e02431a, whole lines, nothing changed: the lines between a COPY BEGIN line and
   the next COPY END line are the named lines of the named file, byte for byte (copy_check.py checks it). The
   three files are in that repository's folder kernel/coq/sincos32c/:
     CRQ_Guard.v sha256 272186c7c3b278ead2c2f82fc92f51d62dbf92b2e5fbfcfc9f262a7a808414fc
     CRQL_Limb_Statement.v sha256 f544e13f1f51c4d321617d4ad64db81465dea01c782fbf53d7b1dd0b8510fe2d
     CRQL_Words.v sha256 60359b42ad45d93251a6fdc61da4511ec95766d96f364c18dc7e58aca5e33854
   Outside those spans the text is this file's own: this header, the imports, the section titles and section 4.

   What it does not state: that the C text of crql_mulhi does what the steps of mulhi_l do (that reading is the
   kernel repository's); anything about a printed backend; anything of a program on an input at or above 2^16; that
   the program's own additions do not wrap (the word language takes them modulo 2^32, with no condition). *)
From Coq Require Import ZArith Bool List.
From MKF.mulhi128 Require Import PC_W32_Contract.
Import ListNotations.
Open Scope Z_scope.

(** 1. A guarded word, and guarded steps one after another (CRQ_Guard.v). *)
(* COPY BEGIN CRQ_Guard.v 35-36 *)
(* word w x: Some x if x fits a word of w bits, 0 <= x < 2^w; None otherwise *)
Definition word (w x : Z) : option Z := if (0 <=? x) && (x <? Z.shiftl 1 w) then Some x else None.
(* COPY END *)
(* COPY BEGIN CRQ_Guard.v 40-44 *)
(* bind o f: f on the value of o; None if o is None *)
Definition bind {A B : Type} (o : option A) (f : A -> option B) : option B :=
  match o with Some a => f a | None => None end.
(* do x <- o ; f is bind o (fun x => f): the steps of a guarded program, one after another *)
Notation "'do' x <- o ; f" := (bind o (fun x => f)) (at level 200, x name, o at level 100, f at level 200).
(* COPY END *)

(** 2. The steps of crql_mulhi (CRQL_Limb_Statement.v). *)
(* COPY BEGIN CRQL_Limb_Statement.v 73-76 *)
(* add32: a + b on a 32-bit word with no wrap *)
Definition add32 (a b : Z) : option Z := word 32 (a + b).
(* mul32: a * b on a 32-bit word with no wrap *)
Definition mul32 (a b : Z) : option Z := word 32 (a * b).
(* COPY END *)
(* COPY BEGIN CRQL_Limb_Statement.v 91-140 *)
(* col[j] += v *)
(* addat, by list_rect on the columns: None for no column; at c :: rest, go j' stands for addat j' v rest *)
Definition addat (j : nat) (v : Z) (col : list Z) : option (list Z) :=
  @list_rect Z (fun _ : list Z => nat -> option (list Z))
    (fun _ : nat => @None (list Z))
    (fun (c : Z) (rest : list Z) (go : nat -> option (list Z)) (j0 : nat) =>
       match j0 with
       | O => do s <- add32 c v; Some (s :: rest)
       | S j' => do r <- go j'; Some (c :: r)
       end) col j.
(* carry = (col + carry) >> 16 along a list of columns; the same with each sum's low 16 bits kept as a limb *)
(* carry_of, by list_rect on the columns: the carry itself for no column; at c :: rest, go x stands for
   carry_of rest x *)
Definition carry_of (cols : list Z) (carry : Z) : option Z :=
  @list_rect Z (fun _ : list Z => Z -> option Z)
    (fun cy : Z => Some cy)
    (fun (c : Z) (rest : list Z) (go : Z -> option Z) (cy : Z) =>
       do s <- add32 c cy; go (Z.shiftr s 16)) cols carry.
(* limbs_of, by list_rect on the columns: no limb for no column; at c :: rest, go x stands for limbs_of rest x *)
Definition limbs_of (cols : list Z) (carry : Z) : option (list Z) :=
  @list_rect Z (fun _ : list Z => Z -> option (list Z))
    (fun _ : Z => Some (@nil Z))
    (fun (c : Z) (rest : list Z) (go : Z -> option (list Z)) (cy : Z) =>
       do s <- add32 c cy; do r <- go (Z.shiftr s 16); Some (Z.land s 65535 :: r)) cols carry.

(* crql_mulhi: 64 products of two limbs, each split into 16-bit halves before it is added to its two columns *)
(* mul_step: one product ai * bk, its low half added to column j and its high half to column j + 1 *)
Definition mul_step (ai bk : Z) (j : nat) (col : list Z) : option (list Z) :=
  do p <- mul32 ai bk;
  do c1 <- addat j (Z.land p 65535) col;
  addat (S j) (Z.shiftr p 16) c1.
(* mul_row, by list_rect on the limbs bs: the columns as they are for no limb; at bk :: rest, go j' c stands for
   mul_row ai rest j' c *)
Definition mul_row (ai : Z) (bs : list Z) (j : nat) (col : list Z) : option (list Z) :=
  @list_rect Z (fun _ : list Z => nat -> list Z -> option (list Z))
    (fun (_ : nat) (cl : list Z) => Some cl)
    (fun (bk : Z) (rest : list Z) (go : nat -> list Z -> option (list Z)) (j0 : nat) (cl : list Z) =>
       do c <- mul_step ai bk j0 cl; go (S j0) c) bs j col.
(* mul_cols, by list_rect on the limbs az: the columns as they are for no limb; at ai :: rest, go i' c stands for
   mul_cols rest bs i' c *)
Definition mul_cols (az bs : list Z) (i : nat) (col : list Z) : option (list Z) :=
  @list_rect Z (fun _ : list Z => nat -> list Z -> option (list Z))
    (fun (_ : nat) (cl : list Z) => Some cl)
    (fun (ai : Z) (rest : list Z) (go : nat -> list Z -> option (list Z)) (i0 : nat) (cl : list Z) =>
       do c <- mul_row ai bs i0 cl; go (S i0) c) az i col.
(* mulhi_l: the 16 columns of a * b, the carry out of the low eight, the limbs of the high eight *)
Definition mulhi_l (a b : list Z) : option (list Z) :=
  do col <- mul_cols a b 0 (repeat 0 16);
  do c <- carry_of (firstn 8 col) 0;
  limbs_of (skipn 8 col) c.
(* COPY END *)

(** 3. The value of a limb list, the limbs of a value, a limb (CRQL_Words.v). *)
(* COPY BEGIN CRQL_Words.v 20-27 *)
(* the value of a limb list, least significant first; n limbs of a value; a limb *)
Definition val (l : list Z) : Z := fold_right (fun x acc => x + 65536 * acc) 0 l.
(* limbsn, by nat_rect (version 1 wrote it as a recursive definition of its own): no limb for n = 0; at S n',
   go y stands for limbsn n' y *)
Definition limbsn (n : nat) (x : Z) : list Z :=
  @nat_rect (fun _ : nat => Z -> list Z) (fun _ : Z => @nil Z)
    (fun (_ : nat) (go : Z -> list Z) (y : Z) => y mod 65536 :: go (y / 65536)) n x.
Definition lim (x : Z) : Prop := 0 <= x < 65536.
(* COPY END *)

(** 4. The two statements. This section is this file's own text.
    The sixteen inputs are the eight limbs of the first number, least significant first, then the eight limbs
    of the second; the eight outputs are the eight limbs of the result, least significant first. *)

(** The condition on the inputs beyond the contract's own (sixteen 32-bit words): each is a limb. *)
Definition mulhi_pre (ins : list Z) : Prop := Forall lim ins.

(** What the steps give on the sixteen inputs. A specification of the contract is a list and the steps give an
    option, so a second branch is needed. Part 2 says it is never taken on sixteen inputs that meet mulhi_pre; and
    no program of eight outputs can meet the empty list. *)
Definition mulhi_spec (ins : list Z) : list Z :=
  match mulhi_l (firstn 8 ins) (skipn 8 ins) with
  | Some r => r
  | None => []
  end.

(** Part 1. What stage 1's proof must show of the program it is handed. *)
Definition Mulhi_Steps_Statement (p : program) : Prop :=
  n_in p = 16%nat /\ length (outs p) = 8%nat /\ implements p mulhi_pre mulhi_spec.

(** Part 2. What the steps compute, as integers. It is the kernel repository's theorem mulhi_l_val
    (CRQL_Words.v, line 252), stated again; stage 1 proves it again under this root. *)
Definition Mulhi_Value_Statement : Prop :=
  forall a b : list Z, Forall lim a -> Forall lim b -> length a = 8%nat -> length b = 8%nat ->
  mulhi_l a b = Some (limbsn 8 (val a * val b / 2 ^ 112)).
