"""Mutation controls for the current writer, scanner and historical suffix."""
import argparse
import json
from pathlib import Path
from bind_current import function
import reader_scan_ir
import writer_span_ir
import legacy_tail_ir


def local_edit(ir,name,left,right):
    original=function(ir,name)
    assert original.count(left)==1
    return ir.replace(original,original.replace(left,right),1)


def rejected(check):
    try:
        check()
    except (ValueError,AssertionError):
        return True
    raise ValueError('incorrect implementation accepted')


def main():
    p=argparse.ArgumentParser()
    for n in ('adapter','observer','reader','marshal','out'):p.add_argument('--'+n,type=Path,required=True)
    p.add_argument('--base',type=Path)
    a=p.parse_args()
    adap,ob,r,mar=(x.read_text() for x in (a.adapter,a.observer,a.reader,a.marshal))
    results={}
    def run(name,call):results[name]=rejected(call)
    def writer(i):return writer_span_ir.verify(i,ob)
    run('swap_17th_digit_branch',lambda:writer(local_edit(adap,'ruby_zmij_shortest_digits',
        'br i1 %182, label %217, label %214','br i1 %182, label %214, label %217')))
    run('change_decpt_by_one',lambda:writer(local_edit(adap,'ruby_zmij_shortest_digits',
        '%240 = add i32 %184, 17','%240 = add i32 %184, 16')))
    run('drop_fractional_decimal_adjustment',lambda:reader_scan_ir.verify(local_edit(r,'ruby_strtod',
        '%114 = add i64 %94, -1','%114 = add i64 %94, 0')))
    run('return_wrong_end_pointer',lambda:reader_scan_ir.verify(local_edit(r,'ruby_strtod',
        'store ptr %218, ptr %1','store ptr %0, ptr %1')))
    run('reverse_mantissa_byte_offset',lambda:legacy_tail_ir.load_check(local_edit(mar,'load_mantissa',
        '%40 = getelementptr i8, ptr %38, i64 1','%40 = getelementptr i8, ptr %38, i64 0')))
    if a.base:
        import gay_primitives_ir as helpers
        import old_scan_ir,old_grid_ir,old_heap_ir
        import old_site_ir,old_ratio_ir,old_initial_ir,historical_fixed
        old=a.base.read_text()
        ref=helpers.reference_ir()
        run('skip_one_word_on_copy',lambda:helpers.bridge(ref,local_edit(old,'lshift',
            '%73 = getelementptr i8, ptr %71, i64 4','%73 = getelementptr i8, ptr %71, i64 8'),'lshift'))
        run('do_not_flush_pending_zeros',lambda:old_scan_ir.step_contract(helpers.cfg(local_edit(old,'ruby_strtod',
            '%277 = add i32 %271, %265','%277 = add i32 %271, 0'),'ruby_strtod')))
        run('incorrect_scale_floor',lambda:old_grid_ir.verify(local_edit(old,'ruby_strtod',
            '%565 = sub nsw i32 107, %564','%565 = sub nsw i32 106, %564')))
        run('shift_wrong_bigint',lambda:old_heap_ir.check(local_edit(old,'ruby_strtod',
            '@lshift(ptr noundef nonnull %744, i32 noundef %723)',
            '@lshift(ptr noundef nonnull %744, i32 noundef %724)')))
        run('swap_multiword_order',lambda:old_ratio_ir.comparator(helpers.cfg(local_edit(old,'ruby_strtod',
            'br i1 %783, label %790, label %898','br i1 %783, label %898, label %790'),'ruby_strtod')))
        run('use_previous_candidate_at_back_edge',lambda:old_site_ir.check(local_edit(old,'ruby_strtod',
            '%684 = phi double [ %595, %668 ], [ %1176, %1175 ]',
            '%684 = phi double [ %595, %668 ], [ %595, %1175 ]')))
        run('change_initial_decimal_shift',lambda:old_initial_ir.factors(helpers.cfg(local_edit(old,'ruby_strtod',
            '%456 = add i32 %402, %455','%456 = sub i32 %402, %455'),'ruby_strtod'),-287))
        run('double_decimal_exponent_of_discarded_zero',lambda:historical_fixed.scans(old,local_edit(r,'ruby_strtod',
            '%60 = add i64 %44, 1','%60 = add i64 %44, 2')))
        run('initial_approximation_uses_eighteen_digits',lambda:historical_fixed.scans(local_edit(old,'ruby_strtod',
            '@llvm.smin.i32(i32 %321, i32 17)','@llvm.smin.i32(i32 %321, i32 18)'),r))
    a.out.write_text(json.dumps(results,indent=2)+'\n');print(json.dumps(results))


if __name__=='__main__':
    main()
