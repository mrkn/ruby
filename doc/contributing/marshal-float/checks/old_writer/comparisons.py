"""Extract and verify the five descending word comparisons in the old binary."""
import re
import subprocess

from ir_common import assemble, blocks, clean_attrs, disassemble, function, header, render


NAMES = ("decade", "low", "difference_order", "upper", "twice")


def sections(ir):
    old = blocks(function(ir, "ruby_dtoa")[1], "6")
    diff = blocks(function(ir, "diff")[1], "2")
    assert old["715"][5:7] == [
        "%721 = tail call fastcc i32 @quorem(ptr noundef %716, ptr noundef %598)",
        "%722 = add i32 %721, 48"]
    assert old["748"][1:3] == [
        "%750 = tail call fastcc ptr @diff(ptr noundef %598, ptr noundef %718)",
        "%751 = icmp eq ptr %750, null"]
    assert old["756"][0] == "%757 = load i32, ptr %723, align 4"
    assert old["715"][7] == "%723 = getelementptr i8, ptr %716, i64 20"
    assert old["781"][1].startswith("tail call void @free(")
    assert diff["28"][0].endswith("@malloc(i64 noundef 32) #25")
    assert diff["34"][1] == "%36 = icmp slt i32 %35, 0"
    assert old["626"][0].startswith("%627 = add i32 %113, -1")
    assert old["844"][0] == "%845 = add i32 %721, 49"
    assert "%722, %841" in old["847"][1] and "%845, %844" in old["847"][1]

    def take(cfg, labels):
        return {k: cfg[k].copy() for k in labels.split()}

    before = take(old, "599 605 611 619 621 623")
    before.update({"626": ["ret i32 1"], "634": ["ret i32 0"]})
    low = take(old, "715 729 735 743 746 748")
    low["715"] = low["715"][7:]
    low["748"] = [old["748"][0], "ret i32 %749"]
    delta = take(diff, "2 9 15 23 26 28 34")
    delta["28"] = ["ret i32 0"]
    delta["34"] = [diff["34"][0], "ret i32 %35"]
    up = take(old, "752 756 762 768 776 779 781")
    up["752"] = [old["715"][7], *up["752"]]
    up["781"] = [old["781"][0], "ret i32 %782"]
    tie = take(old, "814 820 826 834 836 838 841")
    tie.update({"844": ["ret i32 1"], "847": ["ret i32 0"]})
    params = ("ptr %592, ptr %598", "ptr %716, ptr %717", "ptr %0, ptr %1",
              "ptr %716, ptr %750", "ptr %812, ptr %598, i32 %721")
    return dict(zip(NAMES, zip(params, (before, low, delta, up, tie)), strict=True))


def named(s):
    return re.sub(r"%(\d+)\b", r"%v\1", clean_attrs(s))


def unequal(name, cfg):
    # A distinct sentinel witnesses that the actual guard would have entered
    # the equal-length descending loop. The symbolic contract must exclude it.
    keep, equal = {"decade": ("599 623 626 634", "605"),
                   "low": ("715 748", "729"),
                   "difference_order": ("2 34", "9"),
                   "upper": ("752 756 781", "762"),
                   "twice": ("814 838 844 847", "820")}[name]
    kept = {k: cfg[k].copy() for k in keep.split()}
    assert any("%" + equal in ops[-1] for ops in kept.values())
    kept[equal] = ["ret i32 -2048"]
    for ops in kept.values():
        if " = phi " in ops[0]:
            prefix, actual = ops[0].split(" [ ", 1)
            edges = re.findall(r"\[ ([^,]+), %(\d+) \]", "[ " + actual)
            assert ", ".join(f"[ {v}, %{p} ]" for v,p in edges) == "[ " + actual
            ops[0] = prefix + " " + ", ".join(f"[ {v}, %{p} ]" for v,p in edges if p in kept)
    return kept


def make(ir, out):
    extracts = sections(ir)
    extracts.update({name+"_unequal": (params,unequal(name, cfg))
                     for name,(params,cfg) in list(extracts.items())})
    text = header(ir) + "\n"
    expected = {}
    for name, (params, cfg) in extracts.items():
        current = {"v" + k: [named(op) for op in ops] for k, ops in cfg.items()}
        expected[name] = current
        text += f"define i32 @{name}({named(params)}) {{\n{render(current)}\n}}\n"
    (out / "comparisons.ll").write_text(text)
    assemble(out / "comparisons.ll", out / "comparisons.bc")
    reread = disassemble(out / "comparisons.bc")
    for name, cfg in expected.items():
        assert blocks(function(reread, name)[1], next(iter(cfg))) == cfg


def observation(name, raw, less, eq):
    if name == "decade":
        return f"if {less} then 1 else 0:[32]"
    if name == "twice":
        return f"if ({less}) || (({eq}) && ((q && 1) == 0)) then 0 else 1:[32]"
    if name == "upper":
        return f"if sign != 0 then 1 else ({raw})"
    return raw


def contract(name, n):
    # On unequal widths only the two length fields and possibly the diff sign
    # may be read. Leave the word arrays absent and all other bytes unspecified.
    unequal = n == 0
    width = 6 if unequal else n + 6
    pre = ["let spec = do {",
           '  q <- llvm_fresh_var "quotient digit" u;',
           '  sign <- llvm_fresh_var "difference sign" u;']
    if unequal:
        pre += ['  nx <- llvm_fresh_var "left length" u;',
                '  ny <- llvm_fresh_var "right length" u;',
                '  llvm_precond {{ (nx <= 128) && (ny <= 128) && (nx != ny) }};']
    for tag, size in (("x", "nx"), ("y", "ny")):
        pre += [f"  {tag}b <- llvm_alloc_readonly (llvm_array {(width+1)//2} (llvm_int 64));",
                f"  let {tag}p = llvm_cast_pointer {tag}b (llvm_array {width} u);",
                f"  llvm_points_to (llvm_elem {tag}p 5) (llvm_term {{{{ {size if unequal else f'{n}:[32]'} }}}});"]
        if name == "upper" and tag == "y":
            pre += ["  llvm_points_to (llvm_elem yp 4) (llvm_term sign);"]
        if not unequal:
            pre += [f'  {tag} <- llvm_fresh_var "{tag} words" (llvm_array {n} u);',
                    f"  llvm_points_to (llvm_cast_pointer (llvm_elem {tag}p 6) (llvm_array {n} u)) (llvm_term {tag});",
                    f"  let {tag}v = {{{{ join (reverse {tag}) }}}};"]
    less, eq = ("nx < ny", "False") if unequal else ("xv < yv", "xv == yv")
    raw = "nx - ny" if unequal else "if xv < yv then 0xffffffff else if xv == yv then 0 else 1:[32]"
    args = "xp,yp,llvm_term q" if name == "twice" else "xp,yp"
    pre += [f"  llvm_execute_func [{args}];",
            f"  llvm_return (llvm_term {{{{ {observation(name, raw, less, eq)} }}}});",
            "};", f'r <- llvm_verify m "{name + ("_unequal" if unequal else "")}" [] false spec bitwuzla;']
    return "\n".join(pre)


def run_width(args):
    out, n, saw, env = args
    d = out / f"words-{n}"
    d.mkdir(exist_ok=True)
    spec = 'm <- llvm_load_module "../comparisons.bc";\nlet u = llvm_int 32;\n'
    (d / "proof.saw").write_text(spec + "\n".join(contract(name, n) for name in NAMES) + "\n")
    with (d / "proof.log").open("w") as log:
        subprocess.run([saw, "proof.saw"], cwd=d, env=env, check=True, stdout=log, stderr=subprocess.STDOUT)
    output = (d / "proof.log").read_text()
    assert all(output.count("Proof succeeded! " + name + ("_unequal" if n==0 else "") + "\n") == 1 for name in NAMES)
    return n
