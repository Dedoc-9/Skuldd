(* The folder's identity check: 7 statements of record. Nothing imported. The definition is typed by the statements'
   own names, so the kernel accepts it only if each theorem has exactly that statement, and coqchk rechecks it from the .vo. *)
From MKF.sf64f Require SFC_Statement SFC_Carry SFC_Proof.
Definition identity_check :
  MKF.sf64f.SFC_Statement.SFC_CARRY /\
  MKF.sf64f.SFC_Statement.SFC_TEXT /\
  MKF.sf64f.SFC_Statement.SFC_ROUND /\
  MKF.sf64f.SFC_Statement.SFC_MATCH /\
  MKF.sf64f.SFC_Statement.SFC_TMATCH /\
  MKF.sf64f.SFC_Statement.SFC_NINE /\
  MKF.sf64f.SFC_Statement.SFC_PATH :=
  conj MKF.sf64f.SFC_Carry.SFC_CARRY_proved
    (conj MKF.sf64f.SFC_Carry.SFC_TEXT_proved
    (conj MKF.sf64f.SFC_Proof.SFC_ROUND_proved
    (conj MKF.sf64f.SFC_Proof.SFC_MATCH_proved
    (conj MKF.sf64f.SFC_Proof.SFC_TMATCH_proved
    (conj MKF.sf64f.SFC_Proof.SFC_NINE_proved MKF.sf64f.SFC_Proof.SFC_PATH_proved))))).
Print Assumptions identity_check.
