# A season for 19 squads that every machine works out for itself (2026-12-29)

`examples/season.orl` makes a calendar from the number 19 alone: who meets whom in which of 19 rounds, at whose home,
and on which of three kinds of place. Nothing is drawn by lot and nothing is sent: whoever runs the text has the whole
season, and every property that it claims is checked in the run itself. `season-18.orl` in this folder says the same
with SPEC §18's sentences: another law, the same calendar. It stands here and not in the corpus, whose programs older
front ends read too (`tests/corpus_seals.py`).

## The rule

- In round t, squad i meets squad j = t − i, counted modulo 19. The squad for which j is i rests.
- The numbers 1 to 18 fall into three classes of six: the powers of 2 modulo 19 by their exponent modulo 3. The kind of
  place of a match is the class of i − j. −1 is a cube modulo 19, so the class is the same from both sides.
- Squad i is at home when i − j, modulo 19, is at most 9.

## What the run claims, each by computation

| claim | clause | in `season-18.orl` |
|---|---|---|
| 2 to the 18th is 1 modulo 19: the walk over the powers of 2 ends where it began | §5 | §5 |
| i meets j in the round in which j meets i, on the same kind of place | §8.3.2.3, §8.3.2.4 | §10.3.2.1, §10.3.2.2 |
| each squad is at home nine times out of eighteen | §8.4 | §10.4 |
| each squad has each kind of place six times | §8.5.1 | §10.5, §10.6 |
| in each round each kind of place is used by six squads, in three matches | §9.1 | §11 |
| any two squads meet exactly once | §10.1.1.1 | §12.1 |
| any two squads get the same kind of place in 5 or in 7 of the 19 rounds, a day of rest counted as the first kind | §10.1.1.4 | §12.4 |

The reference and the Python, C99 and Rust backends agree on both texts byte for byte (MEASURED: a `corpus` row of the
self-test and one of SPEC §18's), and so did the clean-room twin, with the same outputs and the same receipts (MEASURED
once, on 2026-12-29).
What that does not show: that a league would want such a calendar. Halls, travel and dates are not in it. And the claims
are checked for 19. Another number needs a run of its own, and nothing here says that they hold for it.

## What came before it

Nothing in it is new.
- **The rounds** are the circle method for a round robin with an odd number of teams, credited to Kirkman (1847); the
  sum modulo n is its usual formula.
- **The kinds of place** are the cubic residue classes modulo a prime, which are Gauss's.
- **5 or 7:** sequences of this kind, which agree with each of their shifts nearly equally often, are studied in
  Sidel'nikov, *Some k-valued pseudo-random sequences and nearly equidistant codes*, Problems of Information
  Transmission 5:1 (1969), 12–16.
