"""Compare the inlined -O3 adapter against its four-field and sixteen-lane observers.

The instruction pairing is pinned to the stated Clang translation units. Every
instruction and terminator in the actual public entry is consumed. The reference
for the SIMD conversion is the pre-existing digit proof; this checker connects
its output to the public adapter's two pointers and decimal point.
"""
import argparse
import hashlib
import json
from pathlib import Path
import re

from bind_current import function
from proof_runtime import ContractMismatch


def statements(ir, entry, inputs):
    units = {inputs: []}
    block = inputs
    for line in function(ir, entry).splitlines()[1:-1]:
        line = re.sub(r', ![\w.]+ !\d+| #\d+', '', line.partition(';')[0]).strip()
        if line.endswith(':'):
            block = int(line[:-1])
            units[block] = []
        elif line:
            units[block].append(line)
    return units


def norms(text):
    return [s.strip() for s in text.strip().splitlines()]


def rename(lines, registers):
    def replace(m):
        return '%' + str(registers[int(m[1])])
    return [re.sub(r'%(\d+)',replace,line) for line in lines]


def require(a, b):
    if a != b:
        raise ContractMismatch((a,b))


def check_entrance(b):
    require(b[5], norms("""
      %6 = bitcast double %0 to i64
      %7 = and i64 %6, 4503599627370495
      %8 = lshr i64 %6, 52
      %9 = and i64 %8, 2047
      %10 = lshr i64 %6, 63
      %11 = trunc nuw nsw i64 %10 to i32
      store i32 %11, ptr %3, align 4
      %12 = icmp eq i64 %9, 0
      %13 = icmp eq i64 %7, 0
      %14 = or i64 %9, %7
      %15 = icmp eq i64 %14, 0
      br i1 %15, label %16, label %18"""))
    require(b[16],norms("""
      store i8 48, ptr %1, align 1
      store i32 1, ptr %2, align 4
      %17 = getelementptr i8, ptr %1, i64 1
      store ptr %17, ptr %4, align 8
      br label %246"""))
    require(b[18],norms("""
      %19 = tail call double @llvm.fabs.f64(double %0)
      %20 = tail call ptr @ruby_zmij_integer_digits(double noundef %19, i32 noundef 17, ptr noundef %1, ptr noundef %2, ptr noundef %4)
      %21 = icmp eq ptr %20, null
      br i1 %21, label %22, label %246"""))


def flag_bounds():
    # Every raw biased exponent for the fixed-power arm. The other
    # strengthened flags have fraction-independent bounds below.
    for raw in range(1,2047):
        e=raw-1075
        q=(e*315653-131072)//(1<<20)
        part=((q*16559509+16559509) % (1<<32))>>16
        assert all(-(1<<31)<=x<(1<<31) for x in (e,e*315653-131072,e+7,e+7+part))
        assert 0<=306-q<649
    u64=(1<<64)-1
    sub=((1<<52)-1)<<5
    assert sub<1<<63 and sub*u64<1<<127
    assert (sub*u64>>64)+1 < 1<<63
    # Both round-to-digit upper limbs, including the unsigned maximum
    # in the exact-power arm, fit the narrowed signed/unsigned i8.
    assert (u64*10+u64)>>64 < 128
    assert (10**16-1)*12379400392853802749 < 1<<127


def check_decimal(b, ref):
    reg={0:7,1:9,2:0,3:22,4:12,5:23,6:24,7:9,8:13,9:25,10:26,
         **{i:i+16 for i in range(11,66)},66:83,
         **{i:i+17 for i in range(67,169)}}
    # Only these differences in the value-producing operations are admitted.
    # New poison obligations are discharged by flag_bounds and the 52-bit
    # fraction extraction in check_entrance. Existing observer obligations
    # on inbounds access and overflow remain valid.
    changes={
        24:('or i64','or disjoint i64'),27:('trunc i64','trunc nsw i64'),
        29:('add i32','add nsw i32'),35:('sext i32','zext nneg i32'),
        40:('add i32','add nsw i32'),41:('add i32','add nsw i32'),
        92:('and i64 %7, 1','and i64 %6, 1'),139:('and i64 %7, 1','and i64 %6, 1'),
        131:('to i64','to i8'),135:('phi i64','phi i8'),
        147:('shl i64','shl nuw nsw i64'),149:('zext i64','zext nneg i64'),
        150:('mul nuw i128','mul nuw nsw i128'),153:('mul nuw i128','mul nuw nsw i128'),
        155:('trunc nuw i128','trunc nuw nsw i128'),158:('trunc nuw i128','trunc nuw nsw i128'),
        161:('add nuw i64','add nuw nsw i64'),175:('to i64','to i8'),179:('phi i64','phi i8'),
        183:('phi i64','phi i8')}
    for i in (36,90,96,143):
        changes[i]=('getelementptr inbounds [','getelementptr [')
    for i in (94,141):
        changes[i]=('sub nsw i32','sub i32')
    require(ref[3][0],'%4 = icmp eq i32 %1, 0')
    require(ref[5][1:3],['%7 = sext i32 %1 to i64','%8 = icmp eq i64 %0, 0'])
    require(b[26][-3],'%82 = trunc nuw nsw i64 %81 to i8')
    checked=0
    used=set()
    for before in (3,5,10,67,116,117,120,160,161,164):
        after=reg[before]
        rows=ref[before]
        if before==3: rows=rows[1:]
        if before==5: rows=rows[:1]+rows[3:]
        if before==164: rows=rows[:4]
        target=b[after]
        if after==26: target=target[:-3]+target[-2:]
        if after==181: target=target[:4]
        expected=[]
        for line in rename(rows,reg):
            dest=re.match(r'%(\d+) = ',line)
            k=int(dest[1]) if dest else -1
            if k in changes:
                old,new=changes[k]
                assert old in line
                line=line.replace(old,new,1)
                used.add(k)
            if k==183:
                line=line.replace('[ %81, %26 ]','[ %82, %26 ]')
            expected.append(line)
        require(expected,target)
        checked+=len(target)
    require(used,set(changes))
    require(ref[164][4:],norms("""
      %169 = xor i1 %165, true
      store i64 %168, ptr %2, align 8
      %170 = sext i32 %167 to i64
      %171 = getelementptr inbounds nuw i8, ptr %2, i64 8
      store i64 %170, ptr %171, align 8
      %172 = getelementptr inbounds nuw i8, ptr %2, i64 16
      store i64 %166, ptr %172, align 8
      %173 = zext i1 %169 to i64
      %174 = getelementptr inbounds nuw i8, ptr %2, i64 24
      store i64 %173, ptr %174, align 8
      ret void"""))
    return checked


def check_buffer(b, ref):
    rows=ref[3]
    require(rows[-3:],norms("""
       store <8 x i16> %31, ptr %1, align 1
       store i32 %43, ptr %2, align 4
       ret void"""))
    mapping={0:185,1:1,**{i:i+182 for i in range(4,32)},
             **{i:i+186 for i in range(32,43)}}
    ops=rename(rows[:28],mapping)
    ops[1]=ops[1].replace('zext i64','zext nneg i64')
    ops[2]=ops[2].replace('mul nuw i128','mul nuw nsw i128')
    require(b[181][4:],ops+['store <8 x i16> %213, ptr %1, align 1',
                             'br i1 %182, label %217, label %214'])
    require(b[214],norms("""
      %215 = add nuw nsw i8 %183, 48
      %216 = getelementptr i8, ptr %1, i64 16
      store i8 %215, ptr %216, align 1
      br label %231"""))
    require(b[217][:11],rename(rows[28:39],mapping))
    require(rows[39],'%43 = select i1 %38, i32 0, i32 %42')
    require(b[217][11:],norms("""
      %229 = zext nneg i32 %228 to i64
      %230 = select i1 %224, i64 0, i64 %229
      br label %231"""))
    require(b[231],norms("""
      %232 = phi i64 [ %230, %217 ], [ 17, %214 ]
      %233 = getelementptr i8, ptr %1, i64 %232
      store ptr %233, ptr %4, align 8
      br label %234"""))
    require(b[234],norms("""
      %235 = phi ptr [ %1, %231 ], [ %238, %234 ]
      %236 = load i8, ptr %235, align 1
      %237 = icmp eq i8 %236, 48
      %238 = getelementptr i8, ptr %235, i64 1
      br i1 %237, label %234, label %239"""))
    require(b[239],norms("""
      %240 = add i32 %184, 17
      %241 = ptrtoint ptr %235 to i64
      %242 = ptrtoint ptr %1 to i64
      %243 = sub i64 %242, %241
      %244 = trunc i64 %243 to i32
      %245 = add i32 %240, %244
      store i32 %245, ptr %2, align 4
      br label %246"""))
    require(b[246],['%247 = phi ptr [ %1, %16 ], [ %235, %239 ], [ %20, %18 ]','ret ptr %247'])
    patterns=0
    for mask in range(1<<16):
        for keep in (False,True):
            # Positive coefficient and a nonzero optional digit are the
            # independently proved source_tuple premises.
            if not mask and not keep: continue
            end=17 if keep else mask.bit_length()
            first=0
            while first<16 and not ((mask>>first)&1):
                first+=1
            assert first<end<=17 and 0<=first<=16
            assert 17-first==((17-(mask & -mask).bit_length()+1) if mask else 1)
            patterns+=1
    return patterns


def verify(actual, observed):
    name='ruby_zmij_shortest_digits'
    # Fixed target, actual read-only table and exact data layout.
    for pattern in (r'^target datalayout = .*$',r'^target triple = .*$',r'^%struct.uint128 = .*$',r'^@static_data = .*?constant (.*)$'):
        a=re.search(pattern,actual,re.M)
        r=re.search(pattern,observed,re.M)
        require(a.groups() or a.group(),r.groups() or r.group())
    b=statements(actual,name,5)
    check_entrance(b)
    flag_bounds()
    count=check_decimal(b,statements(observed,'observe_decimal',3))
    patterns=check_buffer(b,statements(observed,'observe_digits',3))
    require(set(b),{5,16,18,22,23,26,84,133,134,137,177,178,181,214,217,231,234,239,246})
    return dict(function_sha256=hashlib.sha256(function(actual,name).encode()).hexdigest(),
                decimal_instructions_compared=count,zero_patterns_with_optional_digit=patterns,
                covered_blocks=sorted(b),bounded_power_exponents=2046)


if __name__=='__main__':
    parser=argparse.ArgumentParser()
    for arg in ('ir','observer','out'):
        parser.add_argument('--'+arg,type=Path,required=True)
    a=parser.parse_args()
    output=verify(a.ir.read_text(),a.observer.read_text())
    a.out.write_text(json.dumps(output,indent=2)+'\n')
    print(json.dumps(output))
