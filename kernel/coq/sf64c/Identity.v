(* The folder's identity check: 3 statements of record. Nothing imported. The definition is typed by the statements'
   own names, so the kernel accepts it only if each theorem has exactly that statement, and coqchk rechecks it from the .vo. *)
From MKF.sf64c Require SFX_Statement SFX_Proof SFX_IEEE_Statement SFX_IEEE.
Definition identity_check :
  MKF.sf64c.SFX_Statement.SFX_ALL /\
  MKF.sf64c.SFX_IEEE_Statement.SFX_PRINTED /\
  MKF.sf64c.SFX_IEEE_Statement.SFX_IEEE :=
  conj MKF.sf64c.SFX_Proof.SFX_ALL_proved
    (conj MKF.sf64c.SFX_IEEE.SFX_PRINTED_proved
          MKF.sf64c.SFX_IEEE.SFX_IEEE_proved).
Print Assumptions identity_check.
