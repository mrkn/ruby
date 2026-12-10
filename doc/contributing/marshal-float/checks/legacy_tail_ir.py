"""Check historical suffix emission and the present Float load call site."""
import argparse
import ctypes
import hashlib
import json
from pathlib import Path
import re
import struct
import subprocess

from bind_current import function
from provenance import LEGACY,blob
from writer_frame_ir import ops
from writer_span_ir import statements,norms,require


def save_check(out):
    text=blob(LEGACY,'marshal.c').decode()
    start=text.index('#define DECIMAL_MANT')
    end=text.index('\nstatic double\nload_mantissa',start)
    c=out/'save.c';ir=out/'save.ll';lib=out/'save.dylib'
    c.write_text('#include <math.h>\n#include <float.h>\n'+text[start:end]+
                 '\nint save_legacy(double d,char *p) { return save_mantissa(d,p); }\n')
    subprocess.run(['clang','-std=gnu89','-Wno-deprecated-non-prototype','-O3','-fno-fast-math','-S','-emit-llvm',c,'-o',ir],check=True)
    subprocess.run(['clang','-O2','-dynamiclib',ir,'-o',lib],check=True)
    machine=ir.read_text()
    bb=statements(machine,'save_legacy',2)
    require(bb[2],norms("""
      %3 = alloca i32, align 4
      call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %3)
      %4 = tail call double @llvm.fabs.f64(double %0)
      %5 = call double @frexp(double noundef %4, ptr noundef nonnull %3)
      %6 = tail call double @ldexp(double noundef %5, i32 noundef 37)
      %7 = tail call { double, double } @llvm.modf.f64(double %6)
      %8 = extractvalue { double, double } %7, 0
      %9 = fcmp ogt double %8, 0.000000e+00
      br i1 %9, label %10, label %46"""))
    # Only the fractional part of the scaled frexp value and the output
    # buffer escape the entry. Its value equals low16 / 65536 exactly.
    for label,ls in bb.items():
        if label==2: continue
        for line in ls:
            if line.startswith('call void @llvm.lifetime.end'):continue
            assert not re.search(r'%(0|3|4|5|6|7)(?!\d)',line)
    handle=ctypes.CDLL(str(lib.resolve()))
    fn=handle.save_legacy; fn.argtypes=[ctypes.c_double,ctypes.c_void_p];fn.restype=ctypes.c_int
    buf=ctypes.create_string_buffer(12)
    hist=[0,0,0,0]
    for low in range(65536):
        val=struct.unpack('>d',struct.pack('>Q',(1023<<52)+low))[0]
        ctypes.memset(buf,0xa5,len(buf)); n=fn(val,buf)
        want=(b'\0'+low.to_bytes(2,'big')).rstrip(b'\0')
        require((n,buf.raw[:n]),(len(want),want))
        assert buf.raw[5:]==b'\xa5'*7
        hist[n]+=1
    return hist


def wire(ir):
    funcs=statements(ir,'r_object_for',6)
    entry=funcs[463]
    call=[line for line in entry if '@ruby_strtod(' in line]
    assert len(call)==1 and entry.index(call[0])==1
    require(entry[1:10],norms("""
      %464 = call double @ruby_strtod(ptr noundef nonnull %454, ptr noundef nonnull %24)
      %465 = load ptr, ptr %24, align 8
      %466 = getelementptr i8, ptr %446, i64 16
      %467 = load i64, ptr %466, align 8
      %468 = ptrtoint ptr %465 to i64
      %469 = ptrtoint ptr %454 to i64
      %470 = sub i64 %469, %468
      %471 = add i64 %470, %467
      %472 = call fastcc double @load_mantissa(double noundef %464, ptr noundef %465, i64 noundef %471)"""))
    for label,s in ((453,'nan'),(457,'inf'),(460,'-inf')):
        c=funcs[label][int(label==453)]
        ptr=re.search(r'(@\.str\.\d+)\)$',c)[1]
        assert re.search(re.escape(ptr)+r' = private unnamed_addr constant \[\d+ x i8\] c"'+re.escape(s)+r'\\00"',ir)
    require(funcs[473][0],'%474 = phi double [ %472, %463 ], [ 0x7FF8000000000000, %453 ], [ 0x7FF0000000000000, %457 ], [ 0xFFF0000000000000, %460 ]')


def load_check(ir):
    b=statements(ir,'load_mantissa',3)
    relevant={
     3:['%4 = alloca i32, align 4','%5 = icmp eq i64 %2, 0','br i1 %5, label %68, label %6'],
     6:['%7 = add i64 %2, -1','%8 = icmp sgt i64 %7, 0','br i1 %8, label %9, label %68'],
     9:['%10 = load i8, ptr %1, align 1','%11 = icmp eq i8 %10, 0','br i1 %11, label %12, label %68'],
     12:norms("""
       call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %4)
       %13 = tail call double @llvm.fabs.f64(double %0)
       %14 = call double @frexp(double noundef %13, ptr noundef nonnull %4)
       %15 = tail call double @ldexp(double noundef %14, i32 noundef 37)
       %16 = tail call { double, double } @llvm.modf.f64(double %15)
       %17 = extractvalue { double, double } %16, 1
       br label %18"""),
     18:norms("""
       %19 = phi double [ %17, %12 ], [ %58, %45 ]
       %20 = phi ptr [ %1, %12 ], [ %46, %45 ]
       %21 = phi i64 [ %7, %12 ], [ %59, %45 ]
       %22 = phi i32 [ 0, %12 ], [ %55, %45 ]
       %23 = getelementptr i8, ptr %20, i64 1
       switch i64 %21, label %24 [
       i64 3, label %29
       i64 2, label %37
       i64 1, label %45
       ]"""),
     37:norms("""
       %38 = phi ptr [ %32, %29 ], [ %23, %18 ]
       %39 = phi i64 [ %36, %29 ], [ 0, %18 ]
       %40 = getelementptr i8, ptr %38, i64 1
       %41 = load i8, ptr %38, align 1
       %42 = zext i8 %41 to i64
       %43 = or disjoint i64 %39, %42
       %44 = shl nuw nsw i64 %43, 8
       br label %45"""),
     45:norms("""
       %46 = phi ptr [ %40, %37 ], [ %23, %18 ]
       %47 = phi i64 [ %44, %37 ], [ 0, %18 ]
       %48 = load i8, ptr %46, align 1
       %49 = zext i8 %48 to i64
       %50 = or disjoint i64 %47, %49
       %51 = icmp slt i64 %21, 4
       %52 = trunc i64 %21 to i32
       %53 = shl i32 %52, 3
       %54 = select i1 %51, i32 %53, i32 32
       %55 = sub i32 %22, %54
       %56 = uitofp nneg i64 %50 to double
       %57 = tail call double @ldexp(double noundef %56, i32 noundef %55)
       %58 = fadd double %19, %57
       %59 = add nsw i64 %21, -4
       %60 = icmp sgt i64 %21, 4
       br i1 %60, label %18, label %61"""),
     61:norms("""
       %62 = fcmp olt double %0, 0.000000e+00
       %63 = load i32, ptr %4, align 4
       %64 = add i32 %63, -37
       %65 = tail call double @ldexp(double noundef %58, i32 noundef %64)
       %66 = fneg double %65
       %67 = select i1 %62, double %66, double %65
       call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %4)
       br label %68"""),
     68:['%69 = phi double [ %0, %3 ], [ %0, %9 ], [ %67, %61 ], [ %0, %6 ]','ret double %69']}
    for k,val in relevant.items():require(b[k],val)
    # For either suffix length, the exponent of the injected fraction
    # is -8 or -16. High37 and that fraction add to at most 53 bits;
    # the final power-of-two scaling yields the original representable word.
    assert ((2**37-1)*2**16+65535)==2**53-1
    return sorted(relevant)


if __name__=='__main__':
    p=argparse.ArgumentParser()
    for n in ('base','current','out'):p.add_argument('--'+n,type=Path,required=True)
    a=p.parse_args();a.out.mkdir(parents=True,exist_ok=True)
    base,current=a.base.read_text(),a.current.read_text()
    for name in ('r_object_for','load_mantissa'):require(ops(base,name),ops(current,name))
    wire(current)
    report=dict(legacy=LEGACY,suffix_length_histogram=save_check(a.out),load_blocks=load_check(current),
                helper_sha256=hashlib.sha256(function(current,'load_mantissa').encode()).hexdigest())
    (a.out/'legacy-tail.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(report))
