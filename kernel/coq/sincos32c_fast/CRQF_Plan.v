(* CRQF_Plan.v, version 1. GENERATED: do not edit; regenerate. Written by the assistant, 2026-11-29 (UTC), through
   the generator crqf_plan_v.py from the C table crqf_plan.inc, each named here by its sha256:
     crqf_plan_v.py   b16055da5400f21a527c9b255be8b656c39cd5b15c6ba3837e9522cdf4120ba6
     crqf_plan.inc    9bd5d8b3dfbd3be65594e30854c9cad4734a1117a29cda6c7164a7ed5181d161
   Definitions only: nothing is proved here and nothing is assumed. It is part of the statement CRQF_FAST, whose
   file names this one by sha256; that file is a statement only under the owner's sha256 of it (R1).

   WHAT IS STATED. Nothing by this file alone. It holds the four tables of crqf_plan.inc as Coq lists of whole
   numbers, every value in the C text's order, so that an entry's place in its list is its index in the C array:
     CRQF_A48   the 14 entries of the C array CRQF_A48 (uint64_t), the sine's constants cut to 2^-48.
     CRQF_B48   the 15 entries of CRQF_B48 (uint64_t), the cosine's constants cut to 2^-48.
     CRQF_ROW   the 20 entries of CRQF_ROW, each (ns, js, nc, jc, bs, bc), the fields of the C struct crqf_par
                in their C order: the sine check's number of terms and range index, the cosine check's, and the
                two allowances.
     CRQF_K26   the 28 entries of CRQF_K26, of the same shape.
   A list of n entries answers the indices 0 to n - 1 and no other (nth_error), as the C array of n entries does.

   WHAT IS NOT STATED.
   - That the values are the right ones for the checks they feed: that the constants are CRQ_A and CRQ_B cut to
     2^-48, that the allowances are 525 + rem48, that each row and cell is the slice plan's. crqf_plan.inc was
     written by another script, gen_plan.py, from the slice plan and the proof files; nothing here repeats that.
   - The C types of the fields (uint8_t for ns, js, nc, jc; uint32_t for bs, bc; uint64_t for the constants). The
     generator refused to write this file if a value were outside its field's type, but a Coq list of whole numbers
     carries no C type.
   - CRQF_NA and CRQF_NB, the two counts of crqf_plan.inc, which crqf.c does not use: the generator compared each
     with the number of entries of its array and took neither into this file.
   - Anything about a compiler or the bytes it places in a binary.
   WHAT IT TRUSTS. The generator's reading of crqf_plan.inc: it accepts only the lines it knows, in the order it
   knows, and writes every value it read. Regenerating this file from the same two files gives the same bytes; that
   is checked outside this file. *)
From Coq Require Import ZArith List.
Import ListNotations.
Local Open Scope Z_scope.

(* CRQF_A48: the C array CRQF_A48, 14 entries *)
Definition CRQF_A48 : list Z :=
  [1768559438007110; (* [0] 0x0006487ed5110b46 *)
   11636654675295397; (* [1] 0x00295779cc4b7ca5 *)
   22969835639450503; (* [2] 0x00519af19dd6ab87 *)
   21590780087563798; (* [3] 0x004cb4b3398af616 *)
   11838469898620675; (* [4] 0x002a0f0690fdcf03 *)
   4248764167766927; (* [5] 0x000f183a7ef4438f *)
   1075221064855980; (* [6] 0x0003d1e869a031ac *)
   202133458168506; (* [7] 0x0000b7d6dcf8aaba *)
   29337901005107; (* [8] 0x00001aaec32af933 *)
   3386590372850; (* [9] 0x00000314808423f2 *)
   318326735700; (* [10] 0x0000004a1dc08354 *)
   24836039143; (* [11] 0x00000005c857e1e7 *)
   1634145874; (* [12] 0x0000000061671652 *)
   91899563]. (* [13] 0x00000000057a46ab *)

(* CRQF_B48: the C array CRQF_B48, 15 entries *)
Definition CRQF_B48 : list Z :=
  [281474976710656; (* [0] 0x0001000000000000 *)
   5556093337880030; (* [1] 0x0013bd3cc9be45de *)
   18278814420134670; (* [2] 0x0040f07c206d6b0e *)
   24053955633020903; (* [3] 0x005574f1f8f2ffe7 *)
   16957359027090805; (* [4] 0x003c3ea0d1237575 *)
   7438330012650123; (* [5] 0x001a6d1f2a204a8b *)
   2224647716048688; (* [6] 0x0007e74e28dd8f30 *)
   482558085476648; (* [7] 0x0001b6e24f44b128 *)
   79377623403359; (* [8] 0x000048318b0bcb5f *)
   10240859363265; (* [9] 0x0000095062c8d7c1 *)
   1063928743606; (* [10] 0x000000f7b71846b6 *)
   90913903119; (* [11] 0x000000152ae4120f *)
   6502059843; (* [12] 0x00000001838d8f43 *)
   394909282; (* [13] 0x000000001789d662 *)
   20622213]. (* [14] 0x00000000013aab85 *)

(* CRQF_ROW: the C array CRQF_ROW, 20 entries (ns, js, nc, jc, bs, bc) *)
Definition CRQF_ROW : list (Z * Z * Z * Z * Z * Z) :=
  [(0, 0, 0, 0, 0, 0); (* [0] row 0: by cell, CRQF_K26 *)
   (6, 0, 7, 0, 16172, 635); (* [1] row 1: k 27, K27_0.sl0 .. K27_7.sl0 *)
   (5, 1, 5, 1, 4390, 7291); (* [2] row 2: k 28, K28_0.sl0 .. K28_7.sl0 *)
   (4, 2, 5, 2, 11293, 532); (* [3] row 3: k 29, K29_0.sl0 .. K29_7.sl0 *)
   (4, 3, 4, 3, 568, 586); (* [4] row 4: k 30, K30_0.sl0 .. K30_7.sl0 *)
   (3, 4, 3, 4, 5435, 5995); (* [5] row 5: k 31, K31_0.sl0 .. K31_7.sl0 *)
   (3, 5, 3, 5, 602, 611); (* [6] row 6: k 32, K32_0.sl0 .. K32_7.sl0 *)
   (3, 6, 3, 6, 527, 527); (* [7] row 7: k 33, K33_0.sl0 .. K33_7.sl0 *)
   (2, 7, 3, 7, 21416, 526); (* [8] row 8: k 34, K34_0.sl0 .. K34_7.sl0 *)
   (2, 8, 2, 8, 1831, 1565); (* [9] row 9: k 35, K35_0.sl0 .. K35_7.sl0 *)
   (2, 9, 2, 9, 607, 590); (* [10] row 10: k 36, K36_0.sl0 .. K36_7.sl0 *)
   (2, 10, 2, 10, 531, 530); (* [11] row 11: k 37, K37_0.sl0 .. K37_7.sl0 *)
   (2, 11, 2, 11, 526, 526); (* [12] row 12: k 38, K38_0.sl0 .. K38_7.sl0 *)
   (2, 12, 2, 12, 526, 526); (* [13] row 13: k 39, K39_0.sl0 .. K39_7.sl0 *)
   (2, 13, 1, 13, 526, 1294154); (* [14] row 14: k 40, S40_0.sl0 .. S40_7.sl0 *)
   (2, 14, 1, 13, 526, 1294154); (* [15] row 15: k 41, S41_0.sl0 .. S41_7.sl0 *)
   (2, 15, 1, 13, 526, 1294154); (* [16] row 16: k 42, S42_0.sl0 .. S42_7.sl0 *)
   (1, 16, 1, 13, 42859, 1294154); (* [17] row 17: k 43, S43_0.sl0 .. S43_7.sl0 *)
   (1, 17, 1, 13, 11109, 1294154); (* [18] row 18: k 44-149 grp, G_0.sl0 .. G_7.sl0 *)
   (1, 30, 1, 13, 526, 1294154)]. (* [19] row 19: k 149 subnormal, U_00.sl0 .. U_07.sl0 *)

(* CRQF_K26: the C array CRQF_K26, 28 entries (ns, js, nc, jc, bs, bc) *)
Definition CRQF_K26 : list (Z * Z * Z * Z * Z * Z) :=
  [(1, 22, 1, 22, 536, 530); (* [0] cell 0: m in [1, 2), F26_00.sl0 *)
   (1, 21, 1, 21, 567, 545); (* [1] cell 1: m in [2, 4), F26_00.sl1 *)
   (1, 20, 1, 20, 691, 604); (* [2] cell 2: m in [4, 8), F26_00.sl2 *)
   (1, 19, 1, 19, 1187, 841); (* [3] cell 3: m in [8, 16), F26_00.sl3 *)
   (1, 18, 1, 18, 3171, 1789); (* [4] cell 4: m in [16, 32), F26_00.sl4 *)
   (1, 17, 1, 17, 11109, 5579); (* [5] cell 5: m in [32, 64), F26_00.sl5 *)
   (1, 16, 2, 16, 42859, 526); (* [6] cell 6: m in [64, 128), F26_00.sl6 *)
   (2, 15, 2, 15, 526, 526); (* [7] cell 7: m in [128, 256), F26_00.sl7 *)
   (2, 14, 2, 14, 526, 526); (* [8] cell 8: m in [256, 512), F26_00.sl8 *)
   (2, 13, 2, 13, 526, 526); (* [9] cell 9: m in [512, 1024), F26_00.sl9 *)
   (2, 12, 2, 12, 526, 526); (* [10] cell 10: m in [1024, 2048), F26_00.sl10 *)
   (2, 11, 2, 11, 526, 526); (* [11] cell 11: m in [2048, 4096), F26_00.sl11 *)
   (2, 10, 2, 10, 531, 530); (* [12] cell 12: m in [4096, 8192), F26_00.sl12 *)
   (2, 9, 2, 9, 607, 590); (* [13] cell 13: m in [8192, 16384), F26_00.sl13 *)
   (2, 8, 2, 8, 1831, 1565); (* [14] cell 14: m in [16384, 32768), F26_00.sl14 *)
   (2, 7, 3, 7, 21416, 526); (* [15] cell 15: m in [32768, 65536), F26_00.sl15 *)
   (3, 6, 3, 6, 527, 527); (* [16] cell 16: m in [65536, 131072), F26_00.sl16 *)
   (3, 5, 3, 5, 602, 611); (* [17] cell 17: m in [131072, 262144), F26_00.sl17 *)
   (3, 4, 3, 4, 5435, 5995); (* [18] cell 18: m in [262144, 524288), F26_00.sl18 *)
   (4, 3, 4, 3, 568, 586); (* [19] cell 19: m in [524288, 1048576), F26_00.sl19 *)
   (4, 2, 5, 2, 11293, 532); (* [20] cell 20: m in [1048576, 2097152), F26_01.sl0 *)
   (5, 1, 5, 1, 4390, 7291); (* [21] cell 21: m in [2097152, 3145728), F26_02.sl0 *)
   (5, 1, 5, 1, 4390, 7291); (* [22] cell 22: m in [3145728, 4194304), F26_03.sl0 *)
   (6, 0, 7, 0, 16172, 635); (* [23] cell 23: m in [4194304, 5242880), F26_04.sl0 *)
   (6, 0, 7, 0, 16172, 635); (* [24] cell 24: m in [5242880, 6291456), F26_05.sl0 *)
   (6, 0, 7, 0, 16172, 635); (* [25] cell 25: m in [6291456, 7340032), F26_06.sl0 *)
   (6, 0, 7, 0, 16172, 635); (* [26] cell 26: m in [7340032, 8388608), F26_07.sl0 *)
   (6, 0, 7, 0, 16172, 635)]. (* [27] cell 27: m in [8388608, 9437184), F26_00.sl20 *)
