"""Rebuild observations from Git blobs and check reachable LLVM text and tables."""
import proof_runtime
import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess


FROZEN_BASE = "11f224ae615f4e9bc84a73c959891be4ef208cd0"
FROZEN_ZMIJ = "2cc5ed8c38e374322df2bd4aa0525b2c9072ee60"
BASE = "86ff446e403d112211e268848875e851044ab21f"
CURRENT = "53613ad77ef65796fdfaaa0e526cb921ec7dec48"
LEGACY = "83c8cd7199f25dfb490934a5227ec26770e292e4"
SOURCE = Path(__file__).resolve().parent


def blob(commit, path):
    return subprocess.check_output(["git", "show", f"{commit}:{path}"])


def digest(data):
    return hashlib.sha256(data if isinstance(data,bytes) else data.encode()).hexdigest()


def body(source, tag):
    start = source.index(tag)
    return source[start:source.index("\n}",start)+2]


def module(ir, names):
    funcs = {m[1]:m[0] for m in re.finditer(r"^define [^\n@]*@([\w.]+)\([^\n]*\n.*?^\}",ir,re.S|re.M)}
    decls = {m[1]:m[0] for m in re.finditer(r"^declare [^\n@]*@([\w.]+)\([^\n]*",ir,re.M)}
    globs = {m[1]:m[0] for m in re.finditer(r"^@([\w.]+) = [^\n]*",ir,re.M)}
    types = dict(re.findall(r"^(%struct\.[\w.]+) = type ([^\n]+)",ir,re.M))
    attr = dict(re.findall(r"^attributes #(\d+) = ([^\n]+)",ir,re.M))
    meta = dict(re.findall(r"^!(\d+) = (.*)",ir,re.M))
    items = funcs | decls | globs
    reached = {}
    pending = list(names)
    meta_ids = {}
    def meta_ref(m):
        k=m[1]
        if k not in meta_ids:
            meta_ids[k]=len(meta_ids)
        return f"!node{meta_ids[k]}"
    while pending:
        n = pending.pop()
        if n in reached:
            continue
        s = items[n]
        s = re.sub(r", !srcloc !(\d+)",lambda m: strip_srcloc(meta[m[1]]),s)
        s = re.sub(r"!(\d+)",meta_ref,s)
        s = re.sub(r"#(\d+)",lambda m:attr[m[1]],s)
        reached[n] = s
        pending.extend(re.findall(r"@([\w.]+)",items[n]))
        for t in re.findall(r"%struct\.[\w.]+",items[n]):
            queue=[t]
            while queue:
                ty=queue.pop()
                if ty in reached:
                    continue
                reached[ty]=types[ty]
                queue.extend(re.findall(r"%struct\.[\w.]+",types[ty]))
    reached["target"] = "\n".join(re.findall(r"^target [^\n]+",ir,re.M))
    flags=re.search(r"^!llvm.module.flags = (.*)",ir,re.M)
    if flags:
        reached["module_flags"]=re.sub(r"!(\d+)",meta_ref,flags[1])
    # Preserve graph sharing, in particular distinct alias scopes.
    processed=0
    while processed<len(meta_ids):
        keys=list(meta_ids)
        for k in keys[processed:]:
            reached[f"!node{meta_ids[k]}"]=re.sub(r"!(\d+)",meta_ref,meta[k])
        processed=len(keys)
    return reached


def strip_srcloc(node):
    assert re.fullmatch(r"!\{i(?:32|64) \d+(?:, i(?:32|64) \d+)*}",node),node
    return ""


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", type=Path, required=True)
    a = parser.parse_args()
    work = a.out.resolve()
    work.mkdir(parents=True,exist_ok=True)
    modules = {}
    for commit in (FROZEN_ZMIJ,CURRENT):
        d = work / commit[:12]
        d.mkdir(exist_ok=True)
        for name in ("zmij-c.h","zmij.c"):
            (d/name).write_bytes(blob(commit,"missing/zmij/"+name))
        (d/"probe.c").write_bytes((SOURCE/"core_probe.c").read_bytes())
        subprocess.run(["clang","-std=c99","-O3","-fno-fast-math","-DNDEBUG","-g0",
                        "-S","-emit-llvm","probe.c","-o","probe.ll"],cwd=d,check=True)
        modules[commit]=module((d/"probe.ll").read_text(),["observe_decimal","observe_digits"])
    old,new=modules.values()
    assert old.keys()==new.keys(),(old.keys()-new.keys(),new.keys()-old.keys())
    for k in old:
        if old[k] != new[k]:
            for prefix,data in (("old",old[k]),("new",new[k])):
                (work/(prefix+"-mismatch")).write_text(data)
            raise ValueError(k)
    pinned=blob(FROZEN_BASE,"missing/dtoa.c")
    base=blob(BASE,"missing/dtoa.c")
    assert pinned.count(b"*mhi = 0, *S;")==1
    assert pinned.replace(b"*mhi = 0, *S;",b"*mhi = 0, *S = 0;")==base
    bm=blob(BASE,"marshal.c").decode()
    cm=blob(CURRENT,"marshal.c").decode()
    pm=blob(FROZEN_BASE,"marshal.c").decode()
    assert body(pm,"w_float(double")==body(bm,"w_float(double")
    old_call="char *e, *p = ruby_dtoa(d, 0, 0, &decpt, &sign, &e);"
    new_call="""char *e, *p, *allocated = NULL;
#if SIZEOF_DOUBLE == 8 && DBL_MANT_DIG == 53 && DBL_MAX_EXP == 1024 && FLT_RADIX == 2
        char scratch[17];
        p = ruby_zmij_shortest_digits(d, scratch, &decpt, &sign, &e);
#else
        p = allocated = ruby_dtoa(d, 0, 0, &decpt, &sign, &e);
#endif"""
    assert bm.count(old_call)==1 and bm.count("free(p);\n        w_bytes(buf, len, arg);")==1
    assert bm.replace(old_call,new_call).replace("free(p);\n        w_bytes(buf, len, arg);",
        "free(allocated);\n        w_bytes(buf, len, arg);")==cm
    assert blob(BASE,"string.c")==blob(CURRENT,"string.c")
    assert blob(BASE,"vsnprintf.c")==blob(CURRENT,"vsnprintf.c")
    fmt=blob(BASE,"sprintf.c")
    assert fmt.count(b"#define BSD__dtoa ruby_dtoa\n")==1
    assert fmt.replace(b"#define BSD__dtoa ruby_dtoa\n",
                       b"#define BSD__dtoa ruby_zmij_dtoa\n")==blob(CURRENT,"sprintf.c")
    tail=body(bm,"load_mantissa(double")
    assert tail==body(cm,"load_mantissa(double")
    def readcase(s):
        start=s.index("case TYPE_FLOAT:",s.index("r_object_for(struct load_arg *arg,"))
        return s[start:s.index("case TYPE_BIGNUM:",start)]
    assert readcase(bm)==readcase(cm)
    pairs=body(blob(CURRENT,"bignum.c").decode(),"const char ruby_decimal_digit_pairs[100][2]")
    assert re.findall(r'"(\d\d)"',pairs)==[f"{i:02}" for i in range(100)]
    result=dict(base=BASE,current=CURRENT,legacy=LEGACY,frozen_base=FROZEN_BASE,frozen_zmij=FROZEN_ZMIJ,
                clang=subprocess.check_output(["clang","--version"],text=True).splitlines()[0],
                vendor_observer_sha256=digest(json.dumps(old,sort_keys=True)),reachable=sorted(old),
                decimal_digit_pairs=100,common_type_float_read_sha256=digest(readcase(cm)),
                complete_marshal_translation_unit_only_differences=["finite dtoa call","free of temporary"],
                common_string_c=digest(blob(BASE,"string.c")),common_vsnprintf_c=digest(blob(BASE,"vsnprintf.c")),
                common_load_mantissa_sha256=digest(tail),common_master_w_float_sha256=digest(body(bm,"w_float(double")),
                dtoa_only_change="local pointer S initialized to null",
                legacy_save_mantissa_sha256=digest(body(blob(LEGACY,"marshal.c").decode(),"save_mantissa(d, buf)")))
    certificate = json.loads((SOURCE / "evidence/writer-contracts.json").read_text())
    assert certificate["revisions"] == {"origin_master": FROZEN_BASE, "zmij": FROZEN_ZMIJ}
    for name, entry in certificate["lean_sources"].items():
        assert digest((SOURCE.parent / "proof" / (name + ".lean")).read_bytes()) == entry["sha256"], name
    result["archived_writer_lean_sources"] = len(certificate["lean_sources"])
    (work/"provenance.json").write_text(json.dumps(result,indent=2)+"\n")
    print(json.dumps(result,sort_keys=True))


if __name__=="__main__":
    main()
