"""Inventory historical w_float spellings in local CRuby version tags."""
import proof_runtime
import argparse
from collections import defaultdict
import hashlib
import json
from pathlib import Path
import re
import subprocess


def git(*args, data=None):
    return subprocess.check_output(["git", *args], input=data)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", required=True, type=Path)
    args = parser.parse_args()
    tags = git("tag", "-l", "v[0-9]*").decode().splitlines()
    outputs = git("cat-file", "--batch-check=%(objectname)",
                  data="".join(tag + ":marshal.c\n" for tag in tags).encode()).decode().splitlines()
    by_blob = defaultdict(list)
    missing = []
    for tag, obj in zip(tags, outputs, strict=True):
        if obj.endswith(" missing"):
            missing.append(tag)
        else:
            by_blob[obj].append(tag)
    extension_tags = []
    if missing:
        ext = git("cat-file", "--batch-check=%(objectname)",
                  data="".join(t + ":ext/marshal/marshal.c\n" for t in missing).encode()).decode().splitlines()
        absent = []
        for tag, obj in zip(missing, ext, strict=True):
            if obj.endswith(" missing"):
                absent.append(tag)
            else:
                by_blob[obj].append(tag)
                extension_tags.append(tag)
        missing = absent
    groups = defaultdict(list)
    forms = {}
    for sha, versions in by_blob.items():
        text = git("cat-file", "blob", sha).decode("latin1")
        match = re.search(r"^w_float\([^\n]*\n.*?^}", text, re.M | re.S)
        writer = match[0] if match else ""
        defs = re.findall(r"^#\s*define\s+FLOAT_DIG\s+([^\n]+)", text, re.M)
        if "ruby_dbl2cstr" in writer:
            form = "dbl2cstr"
        elif "ruby_dtoa" in writer:
            form = "shortest, possible bare decimal point" if re.search(r"buf\[len\+\+\] = '\.';\s*memcpy\(buf \+ len, p \+ 1, --digs\);",writer) else "shortest"
        elif "save_mantissa" in writer:
            form = "decimal with binary suffix " + " / ".join(defs)
        elif re.search(r"%[.][0-9]+g",writer):
            form = "decimal " + re.search(r"%[.][0-9]+g",writer)[0]
        elif "FLOAT_DIG" in writer:
            form = "decimal " + " / ".join(defs)
        else:
            form = "inspect other format"
        groups[form].extend(versions)
        key = hashlib.sha256((writer+"\n"+" / ".join(defs)).encode()).hexdigest()
        forms.setdefault(key, dict(form=form, example=versions[0], blob=sha))
    report = dict(tags=len(tags), missing_marshal=missing, extension_tags=sorted(extension_tags), groups={k:sorted(v) for k,v in sorted(groups.items())},
                  distinct_writers=forms)
    args.out.write_text(json.dumps(report, indent=2)+"\n")
    print(len(tags), "tags", len(missing), "without marshal.c")
    for k,v in sorted(groups.items()):
        print(len(v), k, v[0], v[-1])


if __name__ == "__main__":
    main()
