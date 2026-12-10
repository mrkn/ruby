; Services for the one-object, no-port call. The Marshal and String instructions
; are linked by record.py. Relocatable Ruby VALUEs are assigned aligned handles.
%struct.dump_call_arg = type { i64, ptr, i32 }
@body_src = global ptr null
@body_len = global i32 0
@wrapper = global [264 x i8] zeroinitializer, align 8
@context = global [232 x i8] zeroinitializer, align 8
@string = global [40 x i8] zeroinitializer, align 8
@float = global [3 x i64] zeroinitializer, align 8
@class = constant i64 2
@rb_cString = constant i64 24576
@dump_arg_data = constant i8 0
@s_mdump = constant i64 1
@s_dump = constant i64 2
@compat_allocator_tbl = constant ptr null
@embedded = global i1 false
@meta = global i64 0
declare ptr @malloc(i64)
declare void @free(ptr)
declare void @llvm.lifetime.start.p0(i64 immarg,ptr)
declare void @llvm.lifetime.end.p0(i64 immarg,ptr)
declare void @llvm.memcpy.p0.p0.i64(ptr,ptr,i64,i1 immarg)
declare void @llvm.memset.p0.i64(ptr,i8,i64,i1 immarg)
declare i64 @llvm.umax.i64(i64,i64)
declare i64 @llvm.fshl.i64(i64,i64,i64)

define ptr @resolve(i64 %id) {
  switch i64 %id, label %bad [ i64 4096, label %s i64 8192, label %f i64 12288, label %w i64 16384, label %c ]
s: ret ptr @string
f: ret ptr @float
w: ret ptr @wrapper
c: ret ptr @class
bad: unreachable
}

define i64 @rb_data_typed_object_zalloc(i64 %klass, i64 %size, ptr %type) {
  %n = icmp eq i64 %size, 232
  br i1 %n, label %alloc, label %bad
bad: unreachable
alloc:
  call void @llvm.memset.p0.i64(ptr @wrapper, i8 0, i64 264, i1 false)
  call void @llvm.memset.p0.i64(ptr @context, i8 0, i64 232, i1 false)
  %mode = load i1, ptr @embedded
  %flags = getelementptr i8, ptr @wrapper, i64 24
  %bits = zext i1 %mode to i64
  store i64 %bits, ptr %flags, align 8
  br i1 %mode, label %done, label %external
external:
  %field = getelementptr i8, ptr @wrapper, i64 32
  store ptr @context, ptr %field, align 8
  br label %done
done: ret i64 12288
}
define ptr @rb_st_init_existing_numtable_with_size(ptr %p,i64 %n) { ret ptr %p }
define void @rb_init_existing_identtable_with_size(ptr %p,i64 %n) { ret void }
define void @rb_st_free_embedded_table(ptr %p) { ret void }
define i32 @rb_st_lookup(ptr %p,i64 %key,ptr %out) { ret i32 0 }
define void @rb_st_add_direct(ptr %p,i64 %key,i64 %n) { ret void }
define i32 @rb_obj_respond_to(i64 %v,i64 %id,i32 %private) { ret i32 0 }
define fastcc i64 @encoding_name(i64 %v,ptr %arg) { ret i64 4 }
define fastcc i64 @has_ivars(i64 %v,i64 %enc,ptr %iv) { ret i64 0 }
define fastcc i64 @rb_class_of(i64 %v) { ret i64 16384 }
define ptr @rb_get_alloc_func(i64 %v) { ret ptr null }

define i1 @rb_gc_size_allocatable_p(i64 %n) {
  %ok = icmp eq i64 %n,40
  ret i1 %ok
}
define ptr @rb_current_ec() { ret ptr null }
define i64 @rb_ec_newobj_of(ptr %ec,i64 %class,i64 %flags,i64 %size) {
  %a = icmp eq i64 %size,40
  %b = icmp eq i64 %flags,5
  %c = and i1 %a,%b
  br i1 %c, label %new, label %bad
bad: unreachable
new:
  %bits = load i64, ptr @meta
  store i64 %bits, ptr @string
  ret i64 4096
}
define i64 @rb_gc_obj_slot_size(i64 %v) { ret i64 40 }
define ptr @ruby_xmalloc2(i64 %size,i64 %unit) {
  %ok = icmp eq i64 %unit,1
  br i1 %ok, label %alloc, label %bad
bad: unreachable
alloc:
  %p = call ptr @malloc(i64 %size)
  ret ptr %p
}

define i64 @observe(ptr %source,i32 %length,i64 %bits,i64 %value,i1 %boxed,i1 %embed,i64 %flags,ptr %bytes,ptr %sizeout) {
  store ptr %source, ptr @body_src
  store i32 %length, ptr @body_len
  store i1 %embed, ptr @embedded
  store i64 %flags, ptr @meta
  store i64 4, ptr @float
  %klass = getelementptr i8, ptr @float, i64 8
  store i64 16384, ptr %klass
  %magnitude = getelementptr i8, ptr @float, i64 16
  store i64 %bits, ptr %magnitude
  %arg = select i1 %boxed, i64 8192, i64 %value
  %argv = alloca i64, align 8
  store i64 %arg, ptr %argv
  %ret = call i64 @marshal_dump(i32 1,ptr %argv,i64 4)
  %saved = alloca i64, align 8
  store i64 %ret, ptr %saved
  %storage = call ptr @rb_string_value_ptr(ptr %saved)
  %fixnum = call i64 @rb_str_bytesize(i64 %ret)
  %n = ashr i64 %fixnum,1
  store i64 %n,ptr %sizeout
  %withnul = add i64 %n,1
  call void @llvm.memcpy.p0.p0.i64(ptr %bytes,ptr %storage,i64 %withnul,i1 false)
  ret i64 %ret
}

