"""The DH-6 programs: each a dependence the court's R10 must see, read by the self-test (its rows S1 to S26 and N1)
and by the reference oracle (tests/slice_oracle.py). A program is (name, lines, the claim's clause, the clauses its
UNDECLARED-DEPENDENCY reading must name, the given that declares them); "%s" marks where the given goes."""

PROGRAMS = [
    ("S1-assignment", ["§1 Let k be 7.", "§2 Let y be 0.", "§3 Set y to k.",
                       "§4 We claim that y equals 7, by the owner%s."], "§4", ["§1"], ", given §1"),
    ("S2-binding", ["§1 Let k be 7.", "§2 Let y be k.", "§3 We claim that y equals 7, by the owner%s."],
     "§3", ["§1"], ", given §1"),
    # the constant decides an If that sets the claimed flag several clauses later: a control dependence
    ("S3-control", ["§1 Let k be 3.", "§2 Let n be 5.", "§3 Increase n by 1.", "§4 Let flag be n equals 0.",
                    "§5 If n is greater than k, do the following.", "§5.1 Set flag to n equals 6.",
                    "§6 We claim that flag is true, by the owner%s."], "§6", ["§1"], ", given §1"),
    ("S4-rule", ["§1 Let k be 10.", "§2 Define limit as k times 2.",
                 "§3 We claim that limit equals 20, by the owner%s."], "§3", ["§1", "§2"], ", given §1 and §2"),
    ("S8-procedure", ["§1 Let k be 9.", "§2 Let y be 0.", "§3 To fill, do the following.", "§3.1 Set y to k.",
                      "§4 Perform fill.", "§5 We claim that y equals 9, by the owner%s."], "§5", ["§1"],
     ", given §1"),
    # a later append: only a weak update keeps the first append's dependence
    ("S9-list", ["§1 Let k be 7.", "§2 Let xs be a list of 1 copies of 0.", "§3 Append k to xs.",
                 "§4 Append 5 to xs.", "§5 We claim that item 2 of xs equals 7, by the owner%s."], "§5", ["§1"],
     ", given §1"),
    # the constant reaches b on the second iteration only
    ("S10-loop", ["§1 Let k be 7.", "§2 Let a be 0.", "§3 Let b be 0.",
                  "§4 For each i from 1 to 3, do the following.", "§4.1 Set b to a.", "§4.2 Set a to k.",
                  "§5 We claim that b equals 7, by the owner%s."], "§5", ["§1"], ", given §1"),
    # the constant decides which call evaluates the claim, and so which y it reads: a claim depends on its calls
    ("S11-call", ["§1 Let k be 1.", "§2 Let y be 0.", "§3 To check, do the following.",
                  "§3.1 We claim that y is zero, by the owner%s.", "§4 If k equals 1, perform check.",
                  "§5 Increase y by 1.", "§6 If k equals 2, perform check."], "§3.1", ["§1"], ", given §1"),
    # the same through a call made in a procedure
    ("S12-call-in-a-procedure", ["§1 Let k be 1.", "§2 Let y be 0.", "§3 To check, do the following.",
                                 "§3.1 We claim that y is zero, by the owner%s.", "§4 To twice, do the following.",
                                 "§4.1 Perform check.", "§5 If k equals 1, perform twice.", "§6 Increase y by 1.",
                                 "§7 If k equals 2, perform twice."], "§3.1", ["§1"], ", given §1"),
    # SPEC §18: an item of a list, the sum of a list, a value by cases, a number with decimals, a value handed to a
    # procedure (a constant at its call, and one named there), a value handed to a rule
    ("S13-item", ["§1 Let k be 7.", "§2 Let xs be a list of 1 copies of 0.", "§3 Append k to xs.", "§4 Let y be k.",
                  "§5 For each x in xs, do the following.", "§5.1 Set y to x.",
                  "§6 We claim that y equals 7, by the owner%s."], "§6", ["§1"], ", given §1"),
    ("S14-sum", ["§1 Let k be 7.", "§2 Let xs be a list of 1 copies of 0.", "§3 Append k to xs.",
                 "§4 We claim that the sum of the items of xs equals 7, by the owner%s."], "§4", ["§1"],
     ", given §1"),
    ("S15-cases", ["§1 Let k be 1.", "§2 Let n be 5.", "§3 Increase n by 1.",
                   "§4 Let y be n if k equals 1, otherwise 0.", "§5 We claim that y equals 6, by the owner%s."],
     "§5", ["§1"], ", given §1"),
    ("S16-decimals", ["§1 Let k be 7.", "§2 Let t be k divided by 2 to 1 decimals.",
                      "§3 We claim that t is \"3.5\", by the owner%s."], "§3", ["§1"], ", given §1"),
    ("S17-value", ["§1 Let ys be a list of 1 copies of 0.", "§2 To fill with n, do the following.",
                   "§2.1 Set item 1 of ys to n.", "§3 Perform fill with 9.",
                   "§4 We claim that item 1 of ys equals 9, by the owner%s."], "§4", ["§3"], ", given §3"),
    ("S18-value-by-name", ["§1 Let k be 9.", "§2 Let ys be a list of 1 copies of 0.",
                           "§3 To fill with n, do the following.", "§3.1 Set item 1 of ys to n.", "§4 Fill with n: k.",
                           "§5 We claim that item 1 of ys equals 9, by the owner%s."], "§5", ["§1"], ", given §1"),
    ("S19-rule-with-a-value", ["§1 Let k be 10.", "§2 Define the double of n as n times 2.",
                               "§3 We claim that the double of k equals 20, by the owner%s."], "§3", ["§1", "§2"],
     ", given §1 and §2"),
    # the claim rests on the second value of a call, whose first is a variable
    ("S20-second-value", ["§1 Let ys be a list of 1 copies of 0.", "§2 To fill with text word and n, do the following.",
                          "§2.1 Set item 1 of ys to n.", "§3 Let w be \"a\".", "§4 Fill with w and 9.",
                          "§5 We claim that item 1 of ys equals 9, by the owner%s."], "§5", ["§4"], ", given §4"),
    # SPEC §19: a value of a row, the second of two, one stored by the loop's own statement, how many rows there are;
    # a text read by its characters
    ("S21-row", ["§1 Let ys be a list of 1 copies of 0.", "§2 For each n of the rows (8) and (9), do the following.",
                 "§2.1 Set item 1 of ys to n.", "§3 We claim that item 1 of ys equals 9, by the owner%s."],
     "§3", ["§2"], ", given §2"),
    ("S22-second-of-a-row", ["§1 Let ys be a list of 1 copies of 0.",
                             '§2 For each word and n of the rows ("a", 9), do the following.',
                             "§2.1 Set item 1 of ys to n.",
                             "§3 We claim that item 1 of ys equals 9, by the owner%s."], "§3", ["§2"], ", given §2"),
    ("S23-set-by-a-row's-loop", ["§1 Let y be 0.", "§2 For each n of the rows (1) and (2), set y to 7.",
                                 "§3 We claim that y equals 7, by the owner%s."], "§3", ["§1", "§2"],
     ", given §1 and §2"),
    ("S24-character", ['§1 Let t be "abc".', "§2 Let c be item 2 of t.",
                       '§3 We claim that c is "b", by the owner%s.'], "§3", ["§1"], ", given §1"),
    ("S25-length-of-a-text", ['§1 Let t be "abc".', "§2 We claim that the length of t is 3, by the owner%s."], "§2",
     ["§1"], ", given §1"),
    ("S26-loop-over-a-text", ['§1 Let t be "abc".', '§2 Let y be "" followed by the length of t.',
                              "§3 For each c in t, set y to c.", '§4 We claim that y is "c", by the owner%s.'], "§4",
     ["§1"], ", given §1"),
]
# S5: the undeclared constant enters through a premise; the claim resting on it is covered by the premise's slice
S5 = ["§1 Let k be 4.", "§2 Let y be k.", "§3 We claim that y is even, by the owner%s.",
      "§4 We claim that y is positive, by the owner, given §3."]


def text(lines, given=""):
    return ("\n".join(x % given if "%s" in x else x for x in lines) + "\n").encode("utf-8")


def texts():
    """name -> bytes: each program as written, and with its constant declared (N1)."""
    out = {}
    for name, lines, k, names, given in PROGRAMS:
        out[name] = text(lines)
        out[name + "-n1"] = text(lines, given)
    out["S5-premise"] = text(S5)
    out["S5-premise-n1"] = text(S5, ", given §1")
    return out
