"""Check the floating add used for a correction on each constant-spacing grid."""
import argparse
import hashlib
import json
from pathlib import Path

import z3 as z
from gay_primitives_ir import cfg
from writer_span_ir import norms,require


def verify(ir):
    b=cfg(ir,'ruby_strtod')
    require(b[1084][2:],norms("""
      %1087 = bitcast double %684 to i64
      %1088 = lshr i64 %1087, 32
      %1089 = trunc nuw i64 %1088 to i32
      %1090 = and i32 %1089, 2146435072
      %1091 = icmp eq i32 %1090, 2145386496
      br i1 %1091, label %1092, label %1116"""))
    require(b[1092],norms("""
      %1093 = and i64 %1087, -4294967296
      %1094 = add i64 %1093, -238690780250636288
      %1095 = and i64 %1087, 4294967295
      %1096 = or disjoint i64 %1094, %1095
      %1097 = bitcast i64 %1096 to double
      %1098 = and i64 %1094, 9218868437227405312
      %1099 = add nsw i64 %1098, -234187180623265792
      %1100 = bitcast i64 %1099 to double
      %1101 = fmul double %1086, %1100
      %1102 = fadd double %1101, %1097
      %1103 = bitcast double %1102 to i64
      %1104 = and i64 %1103, 9214364837600034816
      %1105 = icmp samesign ugt i64 %1104, 8980177652681801728
      br i1 %1105, label %1106, label %1110"""))
    require(b[1116],norms("""
      %1117 = icmp samesign ult i32 %1090, 111149057
      %1118 = select i1 %678, i1 %1117, i1 false
      br i1 %1118, label %1119, label %1141"""))
    require(b[1119][0],'%1120 = fcmp ugt double %1085, 0x41DFFFFFFFC00000')
    require(b[1121],norms("""
      %1122 = fptosi double %1085 to i32
      %1123 = tail call i32 @llvm.umax.i32(i32 %1122, i32 1)
      %1124 = uitofp i32 %1123 to double
      %1125 = icmp eq i32 %761, 0
      %1126 = fneg double %1124
      %1127 = select i1 %1125, double %1126, double %1124
      br label %1128"""))
    require(b[1128],norms("""
      %1129 = phi double [ %1124, %1121 ], [ %1085, %1119 ]
      %1130 = phi double [ %1127, %1121 ], [ %1086, %1119 ]
      %1131 = bitcast double %1130 to i64
      %1132 = lshr i64 %1131, 32
      %1133 = trunc nuw i64 %1132 to i32
      %1134 = sub i32 %1133, %1090
      %1135 = add i32 %1134, 112197632
      %1136 = zext i32 %1135 to i64
      %1137 = shl nuw i64 %1136, 32
      %1138 = and i64 %1131, 4294967295
      %1139 = or disjoint i64 %1137, %1138
      %1140 = bitcast i64 %1139 to double
      br label %1141"""))
    require(b[1141],norms("""
      %1142 = phi double [ %1129, %1128 ], [ %1085, %1116 ]
      %1143 = phi double [ %1140, %1128 ], [ %1086, %1116 ]
      %1144 = and i64 %1087, 9218868437227405312
      %1145 = add nsw i64 %1144, -234187180623265792
      %1146 = bitcast i64 %1145 to double
      %1147 = fmul double %1143, %1146
      %1148 = fadd double %684, %1147
      br label %1149"""))
    require((2145386496>>20,111149057>>20,112197632>>20,234187180623265792>>52),(2046,106,107,52))
    B=z.BitVecVal;R=z.RNE();fraction,af=z.BitVecs('fraction adjustmentFraction',52)
    exp=z.BitVec('rawExponent',11)
    fp=lambda w:z.fpBVToFP(w,z.Float64())
    bits=z.fpToIEEEBV
    word=lambda e,f:z.Concat(B(0,1),e,f)
    checks=[]
    def prove(name,premises,claim):
        solver=z.Solver();solver.set(timeout=20000);solver.add(*premises,z.Not(claim));status=solver.check()
        if status!=z.unsat:raise ValueError((name,status,solver.reason_unknown() if status==z.unknown else solver.model()))
        checks.append(name)
    sig=z.Concat(B(1,1),af)
    v=word(exp,fraction);u=fp(word(exp-52,B(0,52)))
    normal=[z.UGE(exp,55),z.ULE(exp,2045),z.UGE(fraction,64),z.ULE(fraction,(1<<52)-65)]
    for e in range(6):
        mag=fp(word(B(1023+e,11),af))
        k=z.LShR(sig,52-e);rem=sig & ((1<<(52-e))-1);half=1<<(51-e)
        odd=(z.Extract(0,0,k)^z.Extract(0,0,fraction))==1
        move=z.ZeroExt(11,k+z.If(z.Or(z.UGT(rem,half),z.And(rem==half,odd)),B(1,53),B(0,53)))
        for minus in (False,True):
            step=z.fpMul(R,z.fpNeg(mag) if minus else mag,u)
            actual=bits(z.fpAdd(R,fp(v),step))
            prove(f'normal {e} {minus}',normal,actual==(v-move if minus else v+move))
    # The top binade executes the same addition at biased exponent 1993.
    # The normal check above keeps its exponent, so neither overflow guard
    # can fire before the original top exponent is restored.
    lowered=word(B(1993,11),fraction)
    prove('upper guard for unchanged binade',[],z.ULE(lowered & 9214364837600034816,8980177652681801728))
    require(b[1110],norms("""
      %1111 = and i64 %1103, -4294967296
      %1112 = add i64 %1111, 238690780250636288
      %1113 = and i64 %1103, 4294967295
      %1114 = or disjoint i64 %1112, %1113
      %1115 = bitcast i64 %1114 to double
      br label %1149"""))
    top=word(B(2046,11),fraction)
    prove('top exponent minus 53',[],(((top & B(-4294967296,64))-238690780250636288)|(top & 4294967295))==lowered)
    prove('recover top exponent',[],(((lowered & B(-4294967296,64))+238690780250636288)|(lowered & 4294967295))==top)
    # In the scaled subnormal path the integer adjustment is exactly
    # representable. The result in original units can cross a power of
    # two inside the subnormal range or the seam at the smallest normal.
    k6=z.BitVec('integerAdjustment',6);k64=z.ZeroExt(58,k6)
    kfp=z.fpUnsignedToFP(R,k6,z.Float64())
    unscale=fp(B(0x3950000000000000,64))
    for e in range(55,107):
        w=word(B(e,11),fraction);u=fp(word(B(e-52,11),B(0,52)))
        units=z.LShR(z.Concat(B(1,12),fraction),107-e)
        domain=[k6!=0,(w&((1<<(107-e))-1))==0]
        for minus in (False,True):
            signed=z.fpNeg(kfp) if minus else kfp
            sw=bits(signed)
            adjusted=z.Concat(z.Extract(63,32,sw)-B(e<<20,32)+B(112197632,32),z.Extract(31,0,sw))
            next_scaled=z.fpAdd(R,fp(w),z.fpMul(R,fp(adjusted),u))
            actual=z.fpMul(R,next_scaled,unscale)
            pre=domain+([z.UGE(units,k64)] if minus else [])
            expected=units-k64 if minus else units+k64
            prove(f'scaled {e} {minus}',pre,bits(actual)==expected)
            # The loop carries the scaled candidate itself to d2b. Check
            # exact representation before the optional 2^-106 return.
            lattice=z.fpMul(R,z.fpUnsignedToFP(R,expected,z.Float64()),fp(B((1023-968)<<52,64)))
            prove(f'scaled back edge {e} {minus}',pre,bits(next_scaled)==bits(lattice))
    return dict(obligations=len(checks),normal_adjustment='1 <= magnitude < 64, both signs, arbitrary fraction',
                normal_margin=64,scaled_adjustment='1..63 on the nonnegative subnormal grid',scaled_exponents=[55,106],
                input_sha256=hashlib.sha256(ir.encode()).hexdigest())


if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--ir',type=Path,required=True);p.add_argument('--out',type=Path,required=True)
    a=p.parse_args();r=verify(a.ir.read_text());a.out.write_text(json.dumps(r,indent=2)+'\n');print(json.dumps(r))
