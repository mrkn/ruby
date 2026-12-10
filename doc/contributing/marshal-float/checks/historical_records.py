"""Run the scalar C writer bodies from three older Marshal formats."""
import argparse
import ctypes
import hashlib
import json
from pathlib import Path
import re
import subprocess

from provenance import blob


def cfunction(text, name):
    return re.search(r'^static (?:void|int)\n'+name+r'\([^\n]*\n.*?^}',text,re.M|re.S)[0]


def build(rev, directory):
    directory.mkdir(parents=True,exist_ok=True)
    m=blob(rev,'marshal.c').decode()
    wlong=cfunction(m,'w_long')
    writer=cfunction(m,'w_float')
    special='save_mantissa(d,' in writer
    major,minor=(int(re.search(r'^#define MARSHAL_'+k+r'\s+(\d+)',m,re.M)[1]) for k in ('MAJOR','MINOR'))
    assert re.search(r"#define TYPE_FLOAT\s+'f'",m)
    assert 'w_long(n, arg);' in cfunction(m,'w_bytes')
    assert re.search(r'case T_FLOAT:\s*w_byte\(TYPE_FLOAT, arg\);\s*w_float\(',m)
    assert 'w_byte(MARSHAL_MAJOR, &arg);' in m and 'w_byte(MARSHAL_MINOR, &arg);' in m
    prefix='''#include <math.h>
#include <float.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fenv.h>
#define SIZEOF_LONG 8
#define RSHIFT(x,n) ((x)>>(n))
#define rb_raise(type,msg) abort()
struct dump_arg { unsigned char *p; };
static void w_byte(int byte, struct dump_arg *arg) { *arg->p++ = (unsigned char)byte; }
'''
    text=prefix+wlong+'\nstatic void w_bytes(char *p,int n,struct dump_arg *a) { w_long(n,a); memcpy(a->p,p,n); a->p+=n; }\n'
    if special:
        assert '#define FLOAT_DIG (DBL_DIG+1)' in m
        text+='#define FLOAT_DIG (DBL_DIG+1)\n'+cfunction(m,'save_mantissa')+'\n'
    text+=writer+f'''\nint record(uint64_t bits,unsigned char *out) {{
    double x; struct dump_arg a={{out}}; memcpy(&x,&bits,8);
    if (fesetround(FE_TONEAREST) || fegetround()!=FE_TONEAREST) abort();
    w_byte({major},&a);w_byte({minor},&a);w_byte('f',&a);w_float(x,&a);return (int)(a.p-out);
}}\n'''
    src=directory/'writer.c';lib=directory/'writer.dylib'
    src.write_text(text)
    subprocess.run(['clang','-std=gnu89','-Wno-deprecated-non-prototype','-O3','-fno-fast-math','-dynamiclib',src,'-o',lib],check=True)
    handle=ctypes.CDLL(str(lib.resolve()))
    fn=handle.record;fn.argtypes=[ctypes.c_uint64,ctypes.c_void_p];fn.restype=ctypes.c_int
    return fn,(major,minor),hashlib.sha256(writer.encode()).hexdigest()


def main():
    p=argparse.ArgumentParser()
    for k in ('base','current','out'):p.add_argument('--'+k,type=Path,required=True)
    a=p.parse_args();report={}
    read='STDIN.each_line {|x| s=[x.chomp].pack("H*"); puts [Marshal.load(s)].pack("G").unpack1("H*")}'
    for rev in ('v1_6_0','v1_6_8','3f0eab216fb87faec688f772ad7c6cc13b5fdefd'):
        fn,version,digest=build(rev,a.out/rev)
        names=[0x3ff0000000000001,0x3ff000000000ffff]
        names+= [w|(1<<63) for w in names]
        for w in (0,0x7ff0000000000000,0x7ff8000000000000,0x7ff0000000000001):
            names.extend((w,w|(1<<63)))
        buf=ctypes.create_string_buffer(160)
        rec=[]
        for w in names:
            n=fn(w,buf)
            rec.append(buf.raw[:n].hex())
        observations=[subprocess.check_output([exe,'--disable-gems','-e',read],
                          text=True,input='\n'.join(rec)+'\n').splitlines() for exe in (a.base,a.current)]
        assert observations[0]==observations[1]
        if rev.startswith('v1_6'):
            assert observations[0][0]=='3ff0000000000000'
        else:
            assert observations[0][1]=='3ff000000001ffff'
        report[rev]=dict(version=version,writer_sha256=digest,examples=[
            dict(input=f'{w:016x}',record=r,base=x,current=y)
            for w,r,x,y in zip(names,rec,*observations,strict=True)])
    (a.out/'historical-records.json').write_text(json.dumps(report,indent=2)+'\n')
    print(sum(len(version['examples']) for version in report.values()),
          'historical records compared in both builds')


if __name__=='__main__':
    main()
