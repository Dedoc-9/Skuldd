(* SFX_Steps.v: the other 64-bit steps of tools/sf64/sf64.h as data of SFX_C.v, written after the draft models
   SFS_Model.v, SFM_Model.v and SFQ_Model.v line by line: subtract, change of sign, absolute value, compare, the
   conversions, multiply, divide and square root. A look under ruling PO-3 (a). Scratch, private. The lead (Claude
   Opus 5.6), 2026-12-23. *)
From Coq Require Import ZArith List Bool String.
From MKF.sf64c Require Import SFX_C SFX_Add.
Import ListNotations.
Open Scope string_scope.
Open Scope Z_scope.

(* ---- sign, subtract, compare ---- *)

Definition flip_c := Fn "sfx_flip" ["hi"; "lo"; "fb"; "eb"] 2
  (Dec "s" ("fb" [+] "eb")
  (Cnd (32 [<=] "s") (Ret ["hi" [|] (1 [<<] ("s" [-] 32)); V "lo"]) (Ret [V "hi"; "lo" [^] (1 [<<] "s")]) Fall)).
Definition mag_c := Fn "sfx_mag" ["hi"; "lo"; "fb"; "eb"] 2
  (Dec "s" ("fb" [+] "eb")
  (Cnd (32 [<=] "s") (Ret ["hi" [&] ((1 [<<] ("s" [-] 32)) [-] 1); V "lo"])
     (Ret [V "hi"; "lo" [&] ((1 [<<] "s") [-] 1)]) Fall)).
Definition sign_c := Fn "sfx_sign" ["hi"; "lo"; "fb"; "eb"] 1
  (Dec "s" ("fb" [+] "eb")
  (Cnd (32 [<=] "s") (Ret [("hi" [>>] ("s" [-] 32)) [&] 1]) (Ret [("lo" [>>] "s") [&] 1]) Fall)).
Definition sub_c := Fn "sfx_sub" ["ah"; "al"; "bh"; "bl"; "fb"; "eb"] 2
  (Cal ["nh"; "nl"] "sfx_flip" [V "bh"; V "bl"; V "fb"; V "eb"]
  (Cal ["rh"; "rl"] "sfx_add" [V "ah"; V "al"; V "nh"; V "nl"; V "fb"; V "eb"] (Ret [V "rh"; V "rl"]))).

Definition above_c (ah al bh bl : ex) : ex := (bh [<] ah) [|] ((ah [==] bh) [&] (bl [<] al)).
Definition under_c (ah al bh bl : ex) : ex := (ah [<] bh) [|] ((ah [==] bh) [&] (al [<] bl)).
(* 0 below, 1 equal, 2 above, 3 no order *)
Definition cmp3_c := Fn "sfx_cmp3" ["ah"; "al"; "bh"; "bl"; "fb"; "eb"] 1
  (Cal ["mh"; "ml"] "sfx_mag" [V "ah"; V "al"; V "fb"; V "eb"]
  (Cal ["nh"; "nl"] "sfx_mag" [V "bh"; V "bl"; V "fb"; V "eb"]
  (Cal ["ph"; "pl"] "sfx_pack_inf" [N 0; V "fb"; V "eb"]
  (Cnd (above_c "mh" "ml" "ph" "pl" [|] above_c "nh" "nl" "ph" "pl") (Ret [N 3]) Fall
  (Cnd ((("mh" [|] "ml") [|] "nh") [|] "nl")
     (Cal ["sa"] "sfx_sign" [V "ah"; V "al"; V "fb"; V "eb"]
     (Cal ["sb"] "sfx_sign" [V "bh"; V "bl"; V "fb"; V "eb"]
     (Cnd ("sa" [!=] "sb") (Cnd "sa" (Ret [N 0]) (Ret [N 2]) Fall) Fall
     (Cnd (under_c "mh" "ml" "nh" "nl") (Cnd "sa" (Ret [N 2]) (Ret [N 0]) Fall) Fall
     (Cnd (("mh" [!=] "nh") [|] ("ml" [!=] "nl")) (Cnd "sa" (Ret [N 0]) (Ret [N 2]) Fall) Fall Fall))))) Fall
  (Ret [N 1])))))).

(* ---- from one format to another ---- *)

Definition conv_c := Fn "sfx_conv" ["hi"; "lo"; "fb"; "eb"; "gb"; "hb"] 2
  (Cal ["sg"; "kind"; "xe"; "mh"; "ml"] "sfx_unpack" [V "hi"; V "lo"; V "fb"; V "eb"]
  (Cnd ("kind" [==] 3) (Cal ["qh"; "ql"] "sfx_pack_qnan" [V "gb"; V "hb"] (Ret [V "qh"; V "ql"])) Fall
  (Cnd ("kind" [==] 2) (Cal ["ih"; "il"] "sfx_pack_inf" [V "sg"; V "gb"; V "hb"] (Ret [V "ih"; V "il"])) Fall
  (Cnd ("kind" [==] 0) (Cal ["oh"; "ol"] "sfx_pack_zero" [V "sg"; V "gb"; V "hb"] (Ret [V "oh"; V "ol"])) Fall
  (Cal ["rh"; "rl"] "sfx_round_pack" [V "sg"; V "xe"; V "mh"; V "ml"; V "gb"; V "hb"] (Ret [V "rh"; V "rl"])))))).

(* ---- multiply ---- *)

Definition mul32_c := Fn "sfx_mul32" ["a"; "b"] 2
  (Dec "a0" ("a" [&] 65535) (Dec "a1" ("a" [>>] 16) (Dec "b0" ("b" [&] 65535) (Dec "b1" ("b" [>>] 16)
  (Dec "p" ("a0" [*] "b0") (Dec "q" ("a0" [*] "b1") (Dec "r" ("a1" [*] "b0") (Dec "s" ("a1" [*] "b1")
  (Dec "m" ("q" [+] ("p" [>>] 16)) (Dec "n" ("r" [+] ("m" [&] 65535))
  (Ret [("s" [+] ("m" [>>] 16)) [+] ("n" [>>] 16); ("n" [<<] 16) [|] ("p" [&] 65535)]))))))))))).

Definition mul64_c := Fn "sfx_mul64" ["ah"; "al"; "bh"; "bl"] 4
  (Cal ["ah0"; "al0"] "sfx_mul32" [V "al"; V "bl"] (Cal ["ah1"; "al1"] "sfx_mul32" [V "al"; V "bh"]
  (Cal ["ah2"; "al2"] "sfx_mul32" [V "ah"; V "bl"] (Cal ["ah3"; "al3"] "sfx_mul32" [V "ah"; V "bh"]
  (Dec "t1" ("ah0" [+] "al1") (Dec "c1" ("t1" [<] "al1") (Dec "u1" ("t1" [+] "al2") (Dec "c2" ("u1" [<] "al2")
  (Dec "t2" ("ah1" [+] "ah2") (Dec "c3" ("t2" [<] "ah2") (Dec "u2" ("t2" [+] "al3") (Dec "c4" ("u2" [<] "al3")
  (Dec "cc" ("c1" [+] "c2") (Dec "v2" ("u2" [+] "cc") (Dec "c5" ("v2" [<] "cc")
  (Ret [(("ah3" [+] "c3") [+] "c4") [+] "c5"; V "v2"; V "u1"; V "al0"])))))))))))))))).

Definition isk (x : string) (n : Z) : ex := V x [==] N n.
Definition qnan_r (h l : string) (fb eb : Z) : cmd := Cal [h; l] "sfx_pack_qnan" [N fb; N eb] (Ret [V h; V l]).
Definition inf_r (h l : string) (fb eb : Z) : cmd := Cal [h; l] "sfx_pack_inf" [V "sg"; N fb; N eb] (Ret [V h; V l]).
Definition zero_r (h l : string) (fb eb : Z) : cmd := Cal [h; l] "sfx_pack_zero" [V "sg"; N fb; N eb] (Ret [V h; V l]).
Definition both (fb eb : Z) (k : cmd) : cmd :=
  Cal ["asg"; "ak"; "ax"; "amh"; "aml"] "sfx_unpack" [V "ah"; V "al"; N fb; N eb]
  (Cal ["bsg"; "bk"; "bx"; "bmh"; "bml"] "sfx_unpack" [V "bh"; V "bl"; N fb; N eb]
  (Dec "sg" ("asg" [^] "bsg") k)).

(* the format is written into the text of the next three: the number of turns depends on it *)
Definition mul_c (fb eb : Z) := Fn "sfx_mul" ["ah"; "al"; "bh"; "bl"] 2
  (both fb eb
  (Cnd (("ak" [!=] 1) [|] ("bk" [!=] 1))
     (Cnd (isk "ak" 3 [|] isk "bk" 3) (qnan_r "qh" "ql" fb eb) Fall
     (Cnd (isk "ak" 2 [|] isk "bk" 2)
        (Cnd (isk "ak" 0 [|] isk "bk" 0) (qnan_r "ph" "pl" fb eb) Fall (inf_r "ih" "il" fb eb)) Fall
     (zero_r "oh" "ol" fb eb))) Fall
  (Cal ["w3"; "w2"; "w1"; "w0"] "sfx_mul64" [V "amh"; V "aml"; V "bmh"; V "bml"]
  (Dec "xe" (("ax" [+] "bx") [-] 16384) (Dec "zh" "w3" (Dec "zl" "w2"
  (Cnd (top [<=] "zh") (Asg "xe" ("xe" [+] 1) Fall)
     (Asg "zh" (("zh" [<<] 1) [|] ("zl" [>>] 31)) (Asg "zl" ("zl" [<<] 1) Fall))
  (Cal ["rh"; "rl"] "sfx_round_pack" [V "sg"; V "xe"; V "zh"; "zl" [|] (("w1" [|] "w0") [!=] 0); N fb; N eb]
  (Ret [V "rh"; V "rl"]))))))))).

(* ---- divide ---- *)

Definition dbl (h l : string) (k : cmd) : cmd := Asg h ((h [<<] 1) [|] (l [>>] 31)) (Asg l (l [<<] 1) k).
Definition div_c (fb eb : Z) := Fn "sfx_div" ["ah"; "al"; "bh"; "bl"] 2
  (both fb eb
  (Cnd (("ak" [!=] 1) [|] ("bk" [!=] 1))
     (Cnd (isk "ak" 3 [|] isk "bk" 3) (qnan_r "qnh" "qnl" fb eb) Fall
     (Cnd (isk "ak" 2) (Cnd (isk "bk" 2) (qnan_r "pnh" "pnl" fb eb) Fall (inf_r "ih" "il" fb eb)) Fall
     (Cnd (isk "bk" 2) (zero_r "oh" "ol" fb eb) Fall
     (Cnd (isk "bk" 0) (Cnd (isk "ak" 0) (qnan_r "onh" "onl" fb eb) Fall (inf_r "jh" "jl" fb eb)) Fall
     (zero_r "zh" "zl" fb eb))))) Fall
  (Dec "rh" ("amh" [>>] 2) (Dec "rl" (("aml" [>>] 2) [|] ("amh" [<<] 30))
  (Dec "dh" ("bmh" [>>] 2) (Dec "dl" (("bml" [>>] 2) [|] ("bmh" [<<] 30))
  (Dec "qh" 0 (Dec "ql" 0 (Dec "i" 0
  (Rep (Z.to_nat (fb + 3))
     (Cal ["th"; "tl"] "sfx_sub64" [V "rh"; V "rl"; V "dh"; V "dl"]
     (Cnd ("th" [<] top)
        (Asg "rh" "th" (Asg "rl" "tl"
        (Cnd ("i" [<] 32) (Asg "qh" ("qh" [|] (top [>>] "i")) Fall) (Asg "ql" ("ql" [|] (top [>>] ("i" [-] 32))) Fall)
         Fall))) Fall
     (dbl "rh" "rl" (Asg "i" ("i" [+] 1) Fall))))
  (Dec "xe" (("ax" [+] 16384) [-] "bx")
  (Cnd ("qh" [<] top) (dbl "qh" "ql" (Asg "xe" ("xe" [-] 1) Fall)) Fall
  (Cal ["sh"; "sl"] "sfx_round_pack" [V "sg"; V "xe"; V "qh"; "ql" [|] (("rh" [|] "rl") [!=] 0); N fb; N eb]
  (Ret [V "sh"; V "sl"])))))))))))))).

(* ---- square root ---- *)

Definition setbit (h l : string) (p : ex) (k : cmd) : cmd :=
  Cnd (32 [<=] p) (Asg h (h [|] (1 [<<] (p [-] 32))) Fall) (Asg l (l [|] (1 [<<] p)) Fall) k.
Definition sqrt_c (fb eb : Z) := Fn "sfx_sqrt" ["ah"; "al"] 2
  (Cal ["sg"; "kind"; "xe"; "mh"; "ml"] "sfx_unpack" [V "ah"; V "al"; N fb; N eb]
  (Cnd (isk "kind" 3) (qnan_r "qnh" "qnl" fb eb) Fall
  (Cnd (isk "kind" 0) (Ret [V "ah"; V "al"]) Fall
  (Cnd ("sg" [!=] 0) (qnan_r "pnh" "pnl" fb eb) Fall
  (Cnd (isk "kind" 2) (Ret [V "ah"; V "al"]) Fall
  (Cal ["wh"; "wl"] "sfx_shr64" [V "mh"; V "ml"; N (62 - fb)]
  (Cnd (("xe" [&] 1) [!=] 0) (dbl "wh" "wl" Fall) Fall
  (Dec "qh" 0 (Dec "ql" 0 (Dec "pos" (N (fb + 1))
  (Rep (Z.to_nat (fb + 2))
     (Dec "th" "qh" (Dec "tl" "ql"
     (setbit "th" "tl" "pos"
     (Cal ["dh"; "dl"] "sfx_sub64" [V "wh"; V "wl"; V "th"; V "tl"]
     (Cnd ("dh" [<] top) (Asg "wh" "dh" (Asg "wl" "dl" (setbit "qh" "ql" ("pos" [+] 1) Fall))) Fall
     (dbl "wh" "wl" (Asg "pos" ("pos" [-] 1) Fall)))))))
  (Cal ["yh"; "yl"] "sfx_shl64" [V "qh"; V "ql"; N (61 - fb)]
  (Cal ["rh"; "rl"] "sfx_round_pack"
     [N 0; ("xe" [>>] 1) [+] 8192; V "yh"; "yl" [|] (("wh" [|] "wl") [!=] 0); N fb; N eb]
  (Ret [V "rh"; V "rl"])))))))))))))).

Definition steps_prog (fb eb : Z) : list fn :=
  [sqrt_c fb eb; div_c fb eb; mul_c fb eb; mul64_c; mul32_c; conv_c; cmp3_c; sub_c; sign_c; mag_c; flip_c] ++ add_prog.
Definition prog64 : list fn := steps_prog 52 11.
