"""Check scaling a base reader estimate onto and off the binary64 grid."""
import argparse
import hashlib
import json
from pathlib import Path
import re

import z3 as z
from gay_primitives_ir import cfg
from reader_ssa import Interpreter,Checker,Value,bits
from writer_span_ir import norms,require


def verify(raw):
    bb=cfg(raw,'ruby_strtod')
    require(bb[558],norms("""
      %559 = phi double [ %533, %538 ], [ %554, %553 ]
      br i1 %540, label %588, label %560"""))
    require(bb[538][:3],norms("""
      %539 = and i32 %524, 256
      %540 = icmp eq i32 %539, 0
      %541 = select i1 %540, i32 0, i32 106"""))
    require(bb[588],norms("""
      %589 = phi double [ %579, %571 ], [ %587, %580 ], [ %559, %560 ], [ %559, %558 ]
      %590 = fcmp une double %589, 0.000000e+00
      br i1 %590, label %593, label %591"""))
    require(bb[593][:2],norms("""
      %594 = phi i32 [ 0, %515 ], [ 0, %466 ], [ %541, %588 ], [ 0, %532 ], [ 0, %521 ], [ 0, %513 ], [ 106, %569 ]
      %595 = phi double [ %520, %515 ], [ %467, %466 ], [ %589, %588 ], [ %533, %532 ], [ %454, %521 ], [ 0x7FEFFFFFFFFFFFFF, %513 ], [ 0x370000000000000, %569 ]"""))
    out={1:['br label %560']}
    for k in (560,567,569,571,580):out[k]=bb[k]
    out[588]=[bb[588][0],'ret double %589']
    out[593]=['ret double 0x370000000000000']
    body='\n'.join((str(k)+':\n' if k!=1 else '')+'\n'.join(ls) for k,ls in out.items())
    cut='define double @trim(double %0) {\n'+re.sub(r'%559\b','%0',body)+'\n}'
    vm=Interpreter(cut);checks=Checker()
    frac=z.BitVec('fraction',52);ef=z.BitVec('exponent',11)
    # In units of the least subnormal after removal of the scale, the
    # positive normalized input is (2^52 + f) * 2^(raw_exponent - 107).
    for exp in range(107):
        original=z.Concat(bits(0,1),bits(exp,11),frac)
        distance=107-exp
        units=bits(1,64) if exp<=54 else z.LShR(z.ZeroExt(12,frac)+(1<<52),distance)
        trimmed=bits(55<<52,64) if exp<=54 else original & bits(-1<<distance,64)
        paths=vm.run('trim',[Value(original)])
        checks.check('trim '+str(exp),True,paths,trimmed)
        restored=z.fpMul(z.RNE(),z.fpBVToFP(trimmed,z.Float64()),z.fpBVToFP(bits(0x3950000000000000,64),z.Float64()))
        checks.check('remove scale '+str(exp),True,[(True,Value(z.fpToIEEEBV(restored)),{})],units)
    original=z.Concat(bits(0,1),ef,frac)
    domain=z.And(z.UGE(ef,107),z.ULE(ef,2046))
    checks.check('normal unchanged',domain,vm.run('trim',[Value(original)],assumption=domain,prune=True),original)
    actual=z.fpMul(z.RNE(),z.fpBVToFP(original,z.Float64()),z.fpBVToFP(bits(0x3950000000000000,64),z.Float64()))
    checks.check('normal remove scale',domain,[(domain,Value(z.fpToIEEEBV(actual)),{})],
                 z.Concat(bits(0,1),ef-bits(106,11),frac))
    require(bb[1188][2],'%1191 = fmul double %1189, 0x3950000000000000')
    # The upper-end multiply works in a binade 53 places lower. Read the
    # actual bit adjustment and branch thresholds; the real product is a
    # separate IEEE rounding operation.
    require(bb[496][2:],norms("""
      %499 = bitcast double %498 to i64
      %500 = and i64 %499, -4294967296
      %501 = add i64 %500, -238690780250636288
      %502 = and i64 %499, 4294967295
      %503 = or disjoint i64 %501, %502
      %504 = bitcast i64 %503 to double
      %505 = getelementptr [5 x double], ptr @bigtens, i64 0, i64 %497
      %506 = load double, ptr %505, align 8
      %507 = fmul double %506, %504
      %508 = bitcast double %507 to i64
      %509 = lshr i64 %508, 32
      %510 = trunc nuw i64 %509 to i32
      %511 = and i32 %510, 2146435072
      %512 = icmp samesign ugt i32 %511, 2090860544
      br i1 %512, label %472, label %513"""))
    require(bb[513],['%514 = icmp samesign ugt i32 %511, 2089811968','br i1 %514, label %593, label %515'])
    require(bb[515],norms("""
      %516 = and i64 %508, -4294967296
      %517 = add i64 %516, 238690780250636288
      %518 = and i64 %508, 4294967295
      %519 = or disjoint i64 %517, %518
      %520 = bitcast i64 %519 to double
      br label %593"""))
    def adjust(w,offset):
        return ((w&bits(-4294967296,64))+bits(offset,64)) | (w&bits(4294967295,64))
    lower=z.And(z.UGE(ef,54),z.ULE(ef,2046))
    checks.check('lower before multiplication',lower,[(lower,Value(adjust(original,-238690780250636288)),{})],
                 z.Concat(bits(0,1),ef-53,frac))
    unchanged=z.And(z.UGE(ef,1),z.ULE(ef,1993))
    checks.check('restore exponent after multiplication',unchanged,[(unchanged,Value(adjust(original,238690780250636288)),{})],
                 z.Concat(bits(0,1),ef+53,frac))
    require((2090860544>>20,2089811968>>20),(1994,1993))
    return dict(obligations=len(checks.proved),exponents=[0,2046],arbitrary_fraction_bits=52,
                upper_product=['restore for raw 1..1993','clamp for 1994','overflow for greater'],
                input_sha256=hashlib.sha256(raw.encode()).hexdigest())


if __name__=='__main__':
    cli=argparse.ArgumentParser();cli.add_argument('--ir',type=Path,required=True);cli.add_argument('--out',type=Path,required=True)
    a=cli.parse_args();r=verify(a.ir.read_text());a.out.write_text(json.dumps(r,indent=2)+'\n');print(json.dumps(r))
