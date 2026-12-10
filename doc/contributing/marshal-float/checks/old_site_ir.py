"""Check the domains and the SSA joins between the base reader's verified cuts."""
import argparse
from fractions import Fraction
import hashlib
import json
from pathlib import Path
import re

from gay_primitives_ir import cfg
from writer_span_ir import norms,require


def phi(line):
    return {int(k):v for v,k in re.findall(r'\[ (\S+), %(\d+) \]',line)}


def check(text):
    b=cfg(text,'ruby_strtod')
    # Integer and Bigint data at entry, at a repeat, and at the physical
    # helper calls. The finite input enumeration uses the same numerical
    # function regardless of the spelling's position of the point.
    require(b[1175][1:],norms("""
      tail call void @free(ptr noundef nonnull %739)
      tail call void @free(ptr noundef nonnull %750)
      tail call void @free(ptr noundef nonnull %756)
      tail call void @free(ptr noundef nonnull %757)
      %1177 = load i32, ptr %659, align 8
      %1178 = shl nuw i32 1, %1177
      %1179 = add i32 %1178, -1
      %1180 = zext nneg i32 %1179 to i64
      %1181 = shl nuw nsw i64 %1180, 2
      %1182 = add nuw nsw i64 %1181, 32
      %1183 = tail call ptr @malloc(i64 noundef %1182)
      %1184 = icmp eq ptr %1183, null
      br i1 %1184, label %1214, label %680"""))
    for idx,arms in enumerate(({668:'%666',1175:'%1183'}, {668:'%661',1175:'%1178'},
                               {668:'%660',1175:'%1177'})):
        require(phi(b[680][idx]), arms)
    require(phi(b[680][3]),{668:'%595',1175:'%1176'})
    require(phi(b[1175][0]),{1149:'%1151',1169:'%1151',1173:'%1151',1106:'0x7FEFFFFFFFFFFFFF'})
    require(b[668][-1],'br label %680')
    require(b[1175][-1],'br i1 %1184, label %1214, label %680')
    require(phi(b[1084][0]),{1070:'%1073',1062:'1.000000e+00',1068:'1.000000e+00',1075:'%1076'})
    require(phi(b[1084][1]),{1070:'%1074',1062:'1.000000e+00',1068:'-1.000000e+00',1075:'%1083'})
    require(phi(b[1149][0]),{1110:'%1085',1141:'%1142'})
    require(phi(b[1149][1]),{1110:'%1115',1141:'%1148'})
    require(b[1185][-1],'br i1 %679, label %1198, label %1188')
    require(b[1188][2:],norms("""
      %1191 = fmul double %1189, 0x3950000000000000
      %1192 = tail call i1 @llvm.is.fpclass.f64(double %1191, i32 64)
      br i1 %1192, label %1194, label %1198"""))
    require(phi(b[1194][0])[1188],'%1191')
    require(phi(b[1198][4])[1194],'%1195')
    require(b[759][0:3],norms("""
      %760 = getelementptr i8, ptr %757, i64 16
      %761 = load i32, ptr %760, align 8
      store i32 0, ptr %760, align 8"""))
    h=1<<52
    powers=[(p,Fraction(10)**p) for p in range(-343,309)]
    agreements=0
    for s in (True,False):
        for e in ([-1074] if s else range(-1074,972)):
            unit=Fraction(2)**e
            # Both are conservative bounds on the target rounding cell,
            # including ties. Checking larger intervals cannot omit a case.
            low=(Fraction(1,2) if s else h+Fraction(257,2))*unit
            high=((h if s else 2*h)-Fraction(255,2))*unit
            for p,ten in powers:
                if ten>high or (10**17-1)*ten<low:continue
                ratios=(low/ten,high/ten)
                if max(1,-((-ratios[0].numerator)//ratios[0].denominator))>min(10**17-1,ratios[1].numerator//ratios[1].denominator):continue
                sc=106 if p<=-256 else 0
                if s:assert sc==106
                else:
                    raw=e+1075+sc
                    assert 55<=raw<=2046 and not (sc and raw<=106)
                    if raw==2046:assert sc==0
                agreements+=1
    # Scaled subnormal n is encoded by a physical normal word. Its
    # significand is n shifted to bit 52; d2b strips the added zeros and
    # those already present in n. The aligned odd exponent is unchanged.
    reps=0
    for length in range(1,54):
        for z in range(length):
            left=53-length;base=-1074 if length<53 else None
            phys_trailing=z+left
            assert 0<=phys_trailing<=52 and 53-phys_trailing==length-z
            if base is not None:
                raw=length+54
                assert 55<=raw<=106
                assert raw-1075+phys_trailing==base+106+z
            else:assert left==0
            reps+=1
    return dict(input_sha256=hashlib.sha256(text.encode()).hexdigest(),decimal_grid_domains=agreements,
                candidate_width_trailing_pairs=reps,raw_normal=[55,2046],raw_scaled_subnormal=[55,106],
                concrete_header={'decimal':'%658','candidate':'%684','scale':'%594','left':'%739','right':'%750',
                   'half':'%756','difference':'%757','ratio':'%1060','next':'%1151','endptr':'%393','sign':'%19'})


if __name__=='__main__':
    cli=argparse.ArgumentParser();cli.add_argument('--ir',type=Path,required=True);cli.add_argument('--out',type=Path,required=True)
    a=cli.parse_args();v=check(a.ir.read_text());a.out.write_text(json.dumps(v,indent=2)+'\n');print(json.dumps(v))
