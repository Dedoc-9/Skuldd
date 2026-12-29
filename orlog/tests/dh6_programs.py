"""The DH-6 programs: each a dependence the court's R10 must see, read by the self-test (its rows S1 to S12 and N1)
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
