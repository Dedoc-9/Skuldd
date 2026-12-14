(* PLANT, not the frozen statement: RL7_EXACT without 'or F_4'. One phrase differs from RAYLINE7S_Statement.v. *)
(* RAYLINE7S_Statement.v: the converse of RL7_LIFT, and the two together. A CANDIDATE STATEMENT, scratch.

   Written by the assistant (Fable 5.2), 2026-12-13, after RAYLINE7 was proved and before any proof of this file
   existed. Its sha256 and the time are in FROZEN-S.txt beside it. Nobody but the assistant has read it. It defines;
   it proves nothing and assumes nothing. It uses the definitions of RAYLINE7_Statement.v and changes none of them.

   WHAT IS STATED
     RL7_SOUND7     a table that comes from n points over F_7 passes the four-point test.
     RL7_SOUND4     a table that comes from n points over F_4 passes the four-point test of H_7. This is where the
                    table of F_4 sitting inside the table of H_7 is used.
     RL7_EXACT      a table passes the test exactly when it comes from points over F_7 or over F_4.
     RAYLINE7S      the three together.

   WHAT IT DOES NOT SAY
     What RAYLINE7_Statement.v's header lists, except its second item (the converse), which is stated here.
     In particular: not that F_4 is needed, no count, nothing about words.

   WHERE A PROOF OF IT STOPS, WHAT IT TRUSTS
     As RAYLINE7_Statement.v. *)

From MKF.rayline7 Require Import RAYLINE7_Statement.

Definition RL7_SOUND7 : Prop :=
  forall (n : nat) (chi : nat -> nat -> ray), realized7 n chi -> GP n chi.

Definition RL7_SOUND4 : Prop :=
  forall (n : nat) (chi : nat -> nat -> ray), realized4 n chi -> GP n chi.

Definition RL7_EXACT : Prop :=
  forall (n : nat) (chi : nat -> nat -> ray), GP n chi <-> realized7 n chi.

Definition RAYLINE7S : Prop := RL7_SOUND7 /\ RL7_SOUND4 /\ RL7_EXACT.
