(* SFX_Add.v: the 64-bit addition of tools/sf64/sf64.h as data of SFX_C.v, written after the model SFW_Model.v line by
   line, with its text printed. The formats are arguments, as in sf64.h. A look under ruling PO-3 (a). Scratch, private.
   The lead (Claude Opus 5.6), 2026-12-23. *)
From Coq Require Import ZArith List Bool String.
From MKF.sf64c Require Import SFX_C.
Import ListNotations.
Open Scope string_scope.
Open Scope Z_scope.
Coercion V : string >-> ex.
Coercion N : Z >-> ex.
Notation "a [+] b" := (B Add a b) (at level 50, left associativity).
Notation "a [-] b" := (B Sub a b) (at level 50, left associativity).
Notation "a [*] b" := (B Mul a b) (at level 40, left associativity).
Notation "a [&] b" := (B And a b) (at level 55, left associativity).
Notation "a [|] b" := (B Or a b) (at level 56, left associativity).
Notation "a [^] b" := (B Xor a b) (at level 56, left associativity).
Notation "a [<<] b" := (B Shl a b) (at level 52, left associativity).
Notation "a [>>] b" := (B Shr a b) (at level 52, left associativity).
Notation "a [<] b" := (B Lt a b) (at level 54).
Notation "a [<=] b" := (B Le a b) (at level 54).
Notation "a [>=] b" := (B Ge a b) (at level 54).
Notation "a [==] b" := (B Eq a b) (at level 54).
Notation "a [!=] b" := (B Ne a b) (at level 54).
Definition n0 : ex := N 0. Definition n1 : ex := N 1. Definition top : ex := N 2147483648.

Definition shl64_c := Fn "sfx_shl64" ["hi"; "lo"; "n"] 2
  (Cnd (B Lt "n" 32)
     (Cnd (B Eq "n" 0) (Ret [V "hi"; V "lo"])
        (Ret [("hi" [<<] "n") [|] ("lo" [>>] (32 [-] "n")); "lo" [<<] "n"]) Fall)
     (Cnd (B Lt "n" 64) (Ret ["lo" [<<] ("n" [-] 32); N 0]) (Ret [N 0; N 0]) Fall) Fall).

Definition shr64_c := Fn "sfx_shr64" ["hi"; "lo"; "n"] 2
  (Cnd (B Lt "n" 32)
     (Cnd (B Eq "n" 0) (Ret [V "hi"; V "lo"])
        (Ret ["hi" [>>] "n"; ("lo" [>>] "n") [|] ("hi" [<<] (32 [-] "n"))]) Fall)
     (Cnd (B Lt "n" 64) (Ret [N 0; "hi" [>>] ("n" [-] 32)]) (Ret [N 0; N 0]) Fall) Fall).

Definition jam_c := Fn "sfx_shr64_jam" ["hi"; "lo"; "n"] 2
  (Cnd (B Lt "n" 32)
     (Cnd (B Eq "n" 0) (Ret [V "hi"; V "lo"])
        (Dec "m" (32 [-] "n")
        (Ret ["hi" [>>] "n"; (("lo" [>>] "n") [|] ("hi" [<<] "m")) [|] (("lo" [<<] "m") [!=] 0)])) Fall)
     (Cnd (B Lt "n" 64)
        (Cnd (B Eq "n" 32) (Ret [N 0; "hi" [|] ("lo" [!=] 0)])
           (Ret [N 0; ("hi" [>>] ("n" [-] 32)) [|] ((("hi" [<<] (64 [-] "n")) [|] "lo") [!=] 0)]) Fall)
        (Ret [N 0; ("hi" [|] "lo") [!=] 0]) Fall) Fall).

Definition add64_c := Fn "sfx_add64" ["ah"; "al"; "bh"; "bl"] 2
  (Dec "l" ("al" [+] "bl") (Ret [("ah" [+] "bh") [+] ("l" [<] "al"); V "l"])).
Definition sub64_c := Fn "sfx_sub64" ["ah"; "al"; "bh"; "bl"] 2
  (Ret [("ah" [-] "bh") [-] ("al" [<] "bl"); "al" [-] "bl"]).

Definition step (lim s : Z) (k : cmd) : cmd :=
  Cnd ("t" [<] N lim) (Asg "c" ("c" [+] N s) (Asg "t" ("t" [<<] N s) Fall)) Fall k.
Definition clz_c := Fn "sfx_clz32" ["x"] 1
  (Dec "c" 0 (Dec "t" "x" (step 65536 16 (step 16777216 8 (step 268435456 4 (step 1073741824 2
  (Cnd ("t" [<] top) (Asg "c" ("c" [+] 1) Fall) Fall (Ret [V "c"])))))))).

Definition norm_c := Fn "sfx_norm64" ["hi"; "lo"] 3
  (Dec "h" "hi" (Dec "l" "lo" (Dec "n" 0
  (Cnd ("h" [==] 0) (Asg "h" "l" (Asg "l" 0 (Asg "n" 32 Fall))) Fall
  (Cal ["c"] "sfx_clz32" [V "h"]
  (Cnd ("c" [!=] 0)
     (Asg "h" (("h" [<<] "c") [|] ("l" [>>] (32 [-] "c"))) (Asg "l" ("l" [<<] "c") Fall)) Fall
  (Ret [V "h"; V "l"; "n" [+] "c"]))))))).

Definition zero_c := Fn "sfx_pack_zero" ["sg"; "fb"; "eb"] 2
  (Cal ["h"; "l"] "sfx_shl64" [N 0; V "sg"; "fb" [+] "eb"] (Ret [V "h"; V "l"])).
Definition inf_c := Fn "sfx_pack_inf" ["sg"; "fb"; "eb"] 2
  (Cal ["h"; "l"] "sfx_shl64" [N 0; ("sg" [<<] "eb") [|] ((1 [<<] "eb") [-] 1); V "fb"] (Ret [V "h"; V "l"])).
Definition qnan_c := Fn "sfx_pack_qnan" ["fb"; "eb"] 2
  (Cal ["h"; "l"] "sfx_shl64" [N 0; (((1 [<<] "eb") [-] 1) [<<] 1) [|] 1; "fb" [-] 1] (Ret [V "h"; V "l"])).

(* the kinds: 0 a zero, 1 a number, 2 an infinity, 3 a NaN; what comes back: sign, kind, exponent, high, low *)
Definition unpack_c := Fn "sfx_unpack" ["hi"; "lo"; "fb"; "eb"] 5
  (Dec "emaxf" ((1 [<<] "eb") [-] 1)
  (Cal ["seh"; "sel"] "sfx_shr64" [V "hi"; V "lo"; V "fb"]
  (Cal ["ssh"; "ssl"] "sfx_shr64" [V "hi"; V "lo"; "fb" [+] "eb"]
  (Cal ["mh"; "ml"] "sfx_shl64" [V "hi"; V "lo"; 63 [-] "fb"]
  (Dec "e" ("sel" [&] "emaxf") (Dec "sg" ("ssl" [&] 1)
  (Cnd ("e" [==] "emaxf")
     (Ret [V "sg"; 2 [+] ((("mh" [<<] 1) [|] "ml") [!=] 0); N 0; V "mh"; V "ml"])
     (Cnd ("e" [==] 0)
        (Cnd (("mh" [|] "ml") [==] 0) (Ret [V "sg"; N 0; N 0; V "mh"; V "ml"])
           (Cal ["nh"; "nl"; "n"] "sfx_norm64" [V "mh"; V "ml"]
           (Ret [V "sg"; N 1; (16386 [-] (1 [<<] ("eb" [-] 1))) [-] "n"; V "nh"; V "nl"])) Fall)
        (Ret [V "sg"; N 1; "e" [+] (16385 [-] (1 [<<] ("eb" [-] 1))); "mh" [|] top; V "ml"]) Fall) Fall))))))).

Definition round_c := Fn "sfx_round_pack" ["sg"; "xe"; "hi"; "lo"; "fb"; "eb"] 2
  (Dec "hb" (1 [<<] ("eb" [-] 1)) (Dec "eminx" (16386 [-] "hb") (Dec "emaxx" ((16384 [+] "hb") [-] 1)
  (Dec "sh" (61 [-] "fb") (Dec "ebase" 0
  (Cnd ("emaxx" [<] "xe") (Cal ["ih"; "il"] "sfx_pack_inf" [V "sg"; V "fb"; V "eb"] (Ret [V "ih"; V "il"])) Fall
  (Cnd ("eminx" [<=] "xe") (Asg "ebase" ("xe" [-] "eminx") Fall)
     (Asg "sh" ("sh" [+] ("eminx" [-] "xe")) (Cnd (63 [<] "sh") (Asg "sh" 63 Fall) Fall Fall))
  (Cal ["th"; "tl"] "sfx_shr64_jam" [V "hi"; V "lo"; V "sh"]
  (Dec "so" (("tl" [|] ("tl" [>>] 2)) [&] 1) (Dec "inc" (("tl" [>>] 1) [&] "so")
  (Cal ["kh"; "kl"] "sfx_shr64" [V "th"; V "tl"; N 2]
  (Cal ["oh"; "ol"] "sfx_shl64" [N 0; ("sg" [<<] "eb") [|] "ebase"; V "fb"]
  (Cal ["rh"; "rl"] "sfx_add64" [V "kh"; V "kl"; V "oh"; "ol" [|] "inc"] (Ret [V "rh"; V "rl"])))))))))))))).

Definition pack (xe h l : ex) : cmd :=
  Asg "xe" xe (Asg "zh" h (Asg "zl" l Fall)).
Definition add_c := Fn "sfx_add" ["ah"; "al"; "bh"; "bl"; "fb"; "eb"] 2
  (Cal ["asg"; "ak"; "ax"; "amh"; "aml"] "sfx_unpack" [V "ah"; V "al"; V "fb"; V "eb"]
  (Cal ["bsg"; "bk"; "bx"; "bmh"; "bml"] "sfx_unpack" [V "bh"; V "bl"; V "fb"; V "eb"]
  (Cnd (("ak" [==] 3) [|] ("bk" [==] 3))
     (Cal ["qh"; "ql"] "sfx_pack_qnan" [V "fb"; V "eb"] (Ret [V "qh"; V "ql"])) Fall
  (Cnd ("ak" [==] 2)
     (Cnd (("bk" [==] 2) [&] ("asg" [!=] "bsg"))
        (Cal ["ph"; "pl"] "sfx_pack_qnan" [V "fb"; V "eb"] (Ret [V "ph"; V "pl"])) Fall (Ret [V "ah"; V "al"])) Fall
  (Cnd ("bk" [==] 2) (Ret [V "bh"; V "bl"]) Fall
  (Cnd ("ak" [==] 0)
     (Cnd ("bk" [==] 0)
        (Cal ["oh"; "ol"] "sfx_pack_zero" ["asg" [&] "bsg"; V "fb"; V "eb"] (Ret [V "oh"; V "ol"])) Fall
        (Ret [V "bh"; V "bl"])) Fall
  (Cnd ("bk" [==] 0) (Ret [V "ah"; V "al"]) Fall
  (Dec "gs" "asg" (Dec "gx" "ax" (Dec "gh" "amh" (Dec "gl" "aml"
  (Dec "ss" "bsg" (Dec "sx" "bx" (Dec "sh" "bmh" (Dec "sl" "bml"
  (Cnd (("ax" [<] "bx") [|] (("ax" [==] "bx") [&] (("amh" [<] "bmh") [|] (("amh" [==] "bmh") [&] ("aml" [<] "bml")))))
     (Asg "gs" "bsg" (Asg "gx" "bx" (Asg "gh" "bmh" (Asg "gl" "bml"
     (Asg "ss" "asg" (Asg "sx" "ax" (Asg "sh" "amh" (Asg "sl" "aml" Fall)))))))) Fall
  (Dec "d" ("gx" [-] "sx") (Dec "xe" "gx" (Dec "zh" 0 (Dec "zl" 0
  (Cnd ("gs" [==] "ss")
     (Cal ["uh"; "ul"] "sfx_shr64_jam" [V "sh"; V "sl"; "d" [+] 1]
     (Cal ["vh"; "vl"] "sfx_add64" ["gh" [>>] 1; ("gl" [>>] 1) [|] ("gh" [<<] 31); V "uh"; V "ul"]
     (Cnd (top [<=] "vh") (pack ("xe" [+] 1) "vh" "vl")
        (pack "xe" (("vh" [<<] 1) [|] ("vl" [>>] 31)) ("vl" [<<] 1)) Fall)))
     (Cal ["wh"; "wl"] "sfx_shr64_jam" [V "sh"; V "sl"; V "d"]
     (Cal ["yh"; "yl"] "sfx_sub64" [V "gh"; V "gl"; V "wh"; V "wl"]
     (Cnd ("yh" [<] top)
        (Cnd (("yh" [|] "yl") [==] 0) (Cal ["eh"; "el"] "sfx_pack_zero" [N 0; V "fb"; V "eb"] (Ret [V "eh"; V "el"])) Fall
        (Cnd (1073741824 [<=] "yh") (pack ("xe" [-] 1) (("yh" [<<] 1) [|] ("yl" [>>] 31)) ("yl" [<<] 1))
           (Cal ["nh"; "nl"; "n"] "sfx_norm64" [V "yh"; V "yl"] (pack ("xe" [-] "n") "nh" "nl")) Fall))
        (pack "xe" "yh" "yl") Fall)))
  (Cal ["rh"; "rl"] "sfx_round_pack" [V "gs"; V "xe"; V "zh"; V "zl"; V "fb"; V "eb"]
  (Ret [V "rh"; V "rl"]))))))))))))))))))))))).

Definition add_prog : list fn :=
  [add_c; round_c; unpack_c; qnan_c; inf_c; zero_c; norm_c; clz_c; sub64_c; add64_c; jam_c; shr64_c; shl64_c].
