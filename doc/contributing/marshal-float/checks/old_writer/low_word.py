"""Cryptol reference used for the physical low-word contracts, for one width."""


def reference(n):
    def words(tag):
        return "[" + ", ".join(f"{tag}{i}" for i in range(n)) + "]"

    def trim(xs):
        # The historical wire conversion preserves a one-word zero after a multiword sweep.
        out = "0" if n == 1 else "1"
        for i in range(n):
            out = f"(if {xs} @ {i} != 0 then {i + 1} else {out})"
        return out

    cr = [
        "module Reference where",
        "type W = [32]",
        "type D = [64]",
        "step : W -> W -> W -> D -> D -> (W,D,D)",
        "step x s q cin borrow = (drop raw, t >> 32, (raw >> 32) && 1)",
        "  where",
        "    t : D",
        "    t = (zext s) * (zext q) + cin",
        "    raw : D",
        "    raw = (zext x) - (borrow + zext (drop\x60{32} t : W))",
        f"reference : [{n}]W -> [{n}]W -> (W,W,[{n}]W)",
        "reference xs ys = (q + (if correct then 1 else 0), count, out)",
        "  where",
        f"    q = (xs @ {n - 1}) / ((ys @ {n - 1})+1)",
    ]
    cr.extend(
        [
            f"    skip = (xs @ {n - 1}) < ((ys @ {n - 1})+1)",
            f"    sameLength = skip || ((first @ {n - 1}) != 0)",
        ]
    )
    ge = "True"
    for i in range(n):
        ge = f"(if (first @ {i}) == (ys @ {i}) then {ge} else (first @ {i}) > (ys @ {i}))"
    cr.append("    geWords = " + ge)
    for pref, src, m in [("a", "xs", "q"), ("b", "first", "1")]:
        for i in range(n):
            carry = "0" if not i else f"{pref}c{i - 1}"
            borrow = "0" if not i else f"{pref}b{i - 1}"
            cr.append(
                f"    ({pref}{i},{pref}c{i},{pref}b{i}) = step ({src} @ {i}) (ys @ {i}) {m} {carry} {borrow}"
            )
        if pref == "a":
            cr += [
                "    first = if skip then xs else " + words("a"),
                "    correct = sameLength && geWords",
            ]
    cr += [
        "    out = if correct then " + words("b") + " else first",
        f"    count = if skip && ~correct then {n} else " + trim("out"),
    ]
    return "\n".join(cr) + "\n"
