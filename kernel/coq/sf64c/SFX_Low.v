(* SFX_Low.v: the printed functions on pairs of words, beside the model's (SFX_Statement.v, the owner's sha256
   f620361c...). Ruling PO-3 (a). Scratch, private; the lead (Claude Opus 5.6), 2026-12-23. *)
From Coq Require Import ZArith List Bool Lia String Ascii.
From MKF.sf64 Require Import SFW_Model SFW_Statement.
From MKF.sf64c Require Import SFX_C SFX_Add.
From MKF.sf64c Require Import SFX_Sem.
Import ListNotations.
Open Scope string_scope.
Open Scope Z_scope.

Notation P1 := [shl64_c].
Notation P2 := (shr64_c :: P1).
Notation P3 := (jam_c :: P2).
Notation P4 := (add64_c :: P3).
Notation P5 := (sub64_c :: P4).
Notation P6 := (clz_c :: P5).
Notation P7 := (norm_c :: P6).
Notation P8 := (zero_c :: P7).
Notation P9 := (inf_c :: P8).
Notation P10 := (qnan_c :: P9).

Lemma shl64_ok (hi lo n : Z) : wd hi -> wd lo -> wd n -> makes P1 "sfx_shl64" [hi; lo; n] q2 J2 (shl64 32 hi lo n).
Proof. intros H1 H2 H3. into shl64_c. unfold shl64. lock; fin. Qed.

Lemma shr64_ok (hi lo n : Z) : wd hi -> wd lo -> wd n -> makes P2 "sfx_shr64" [hi; lo; n] q2 J2 (shr64 32 hi lo n).
Proof. intros H1 H2 H3. into shr64_c. unfold shr64. lock; fin. Qed.

Lemma jam_ok (hi lo n : Z) : wd hi -> wd lo -> wd n ->
  makes P3 "sfx_shr64_jam" [hi; lo; n] q2 J2 (shr64_jam honest32 32 hi lo n).
Proof.
  intros H1 H2 H3. into jam_c. unfold shr64_jam. change (no_case_w honest32) with false. change b2z with b01.
  change (negb false) with true. rewrite (andb_true_r (n =? 32)).
  lock; fin.
Qed.

Lemma add64_ok (ah al bh bl : Z) : makes P4 "sfx_add64" [ah; al; bh; bl] q2 J2 (ret (add64 32 ah al bh bl)).
Proof.
  into add64_c. unfold add64. change b2z with b01. change (2 ^ 32) with 4294967296. lock.
  rewrite Z.add_mod_idemp_l by discriminate. fin.
Qed.

Lemma sub64_ok (ah al bh bl : Z) : makes P5 "sfx_sub64" [ah; al; bh; bl] q2 J2 (ret (sub64 32 ah al bh bl)).
Proof.
  into sub64_c. unfold sub64. change b2z with b01. change (2 ^ 32) with 4294967296. lock.
  rewrite Zminus_mod_idemp_l. fin.
Qed.

(* the program is ahead of the model here, so a shifted word can be given a name on both sides at once *)
Ltac known ::= lazymatch goal with
  | |- hold (bind (shl 32 _ ?v ?n) _) _ => apply hold_shl; intros _ _; generalize (Z.shiftl v n mod 4294967296);
      let t := fresh "t" in let H := fresh "H" in intros t H;
      repeat match goal with E : (_ <? _) = _ |- _ => clear E end
  end.
Lemma clz_ok (x : Z) : wd x -> makes P6 "sfx_clz32" [x] (fun c => [c]) wd (clz honest32 x).
Proof.
  intro H. into clz_c. change (clz honest32 x) with (clz_steps 16777216 x). unfold clz_steps, step, top. lock; fin.
Qed.
