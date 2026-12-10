; ModuleID = 'util.c'
source_filename = "../util.c"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx26.0.0"

%struct.bsd_qsort_r_args = type { ptr, ptr }

@ruby_hexdigits = constant [33 x i8] c"0123456789abcdef0123456789ABCDEF\00", align 1, !dbg !0
@ruby_digit36_to_number_table = local_unnamed_addr constant [256 x i8] c"\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\00\01\02\03\04\05\06\07\08\09\FF\FF\FF\FF\FF\FF\FF\0A\0B\0C\0D\0E\0F\10\11\12\13\14\15\16\17\18\19\1A\1B\1C\1D\1E\1F !\22#\FF\FF\FF\FF\FF\FF\0A\0B\0C\0D\0E\0F\10\11\12\13\14\15\16\17\18\19\1A\1B\1C\1D\1E\1F !\22#\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF", align 1, !dbg !63
@.str = private unnamed_addr constant [7 x i8] c"getcwd\00", align 1, !dbg !70
@tens = internal unnamed_addr constant [23 x double] [double 1.000000e+00, double 1.000000e+01, double 1.000000e+02, double 1.000000e+03, double 1.000000e+04, double 1.000000e+05, double 1.000000e+06, double 1.000000e+07, double 1.000000e+08, double 1.000000e+09, double 1.000000e+10, double 1.000000e+11, double 1.000000e+12, double 1.000000e+13, double 1.000000e+14, double 1.000000e+15, double 1.000000e+16, double 1.000000e+17, double 1.000000e+18, double 1.000000e+19, double 1.000000e+20, double 1.000000e+21, double 1.000000e+22], align 8, !dbg !75
@bigtens = internal unnamed_addr constant [5 x double] [double 1.000000e+16, double 1.000000e+32, double 1.000000e+64, double 1.000000e+128, double 1.000000e+256], align 8, !dbg !81
@tinytens = internal unnamed_addr constant [5 x double] [double 0x3C9CD2B297D889BC, double 1.000000e-32, double 0x32A50FFD44F4A73D, double 1.000000e-128, double 0x1168062864AC6F43], align 8, !dbg !86
@NANSTR = internal unnamed_addr constant [4 x i8] c"NaN\00", align 1, !dbg !120
@pow5mult.p05 = internal unnamed_addr constant [3 x i32] [i32 5, i32 25, i32 125], align 4, !dbg !88
@p5s = internal global ptr null, align 8, !dbg !113

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(argmem: readwrite) uwtable(sync)
define i64 @ruby_scan_oct(ptr noundef nonnull %0, i64 noundef %1, ptr noundef nonnull writeonly captures(none) %2) local_unnamed_addr #0 !dbg !142 {
    #dbg_value(ptr %0, !147, !DIExpression(), !152)
    #dbg_value(i64 %1, !148, !DIExpression(), !152)
    #dbg_value(ptr %2, !149, !DIExpression(), !152)
    #dbg_value(ptr %0, !153, !DIExpression(), !169)
    #dbg_value(i64 %1, !159, !DIExpression(), !169)
    #dbg_value(i32 8, !160, !DIExpression(), !169)
    #dbg_value(ptr %2, !161, !DIExpression(), !169)
    #dbg_value(ptr poison, !162, !DIExpression(), !169)
    #dbg_value(ptr %0, !163, !DIExpression(), !169)
    #dbg_value(i64 0, !164, !DIExpression(), !169)
    #dbg_value(i64 poison, !166, !DIExpression(), !169)
    #dbg_value(i32 0, !150, !DIExpression(), !152)
  %4 = icmp eq i64 %1, 0, !dbg !171
  br i1 %4, label %49, label %5, !dbg !173

5:                                                ; preds = %3
  %6 = getelementptr i8, ptr %0, i64 %1, !dbg !174
  br label %7, !dbg !174

7:                                                ; preds = %36, %5
  %8 = phi i64 [ %40, %36 ], [ 0, %5 ]
  %9 = phi i64 [ %41, %36 ], [ %1, %5 ]
  %10 = phi ptr [ %37, %36 ], [ %0, %5 ]
  %11 = icmp slt i64 %9, 0
    #dbg_value(i64 %9, !159, !DIExpression(), !169)
    #dbg_value(i64 %9, !159, !DIExpression(), !169)
    #dbg_value(ptr %10, !153, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !169)
    #dbg_value(ptr %10, !153, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !169)
  %12 = load i8, ptr %10, align 1, !dbg !175, !tbaa !176
  %13 = zext i8 %12 to i64, !dbg !179
  %14 = getelementptr [256 x i8], ptr @ruby_digit36_to_number_table, i64 0, i64 %13, !dbg !179
  %15 = load i8, ptr %14, align 1, !dbg !179, !tbaa !176
  %16 = icmp ne i8 %15, -1, !dbg !180
  %17 = icmp slt i8 %15, 8
  %18 = and i1 %16, %17, !dbg !182
  br i1 %11, label %19, label %35

19:                                               ; preds = %7
    #dbg_value(i64 %8, !164, !DIExpression(), !169)
  br i1 %18, label %20, label %43, !dbg !182

20:                                               ; preds = %19, %20
  %21 = phi i8 [ %31, %20 ], [ %15, %19 ]
  %22 = phi ptr [ %24, %20 ], [ %10, %19 ]
  %23 = phi i64 [ %27, %20 ], [ %8, %19 ]
    #dbg_value(ptr %22, !153, !DIExpression(), !169)
    #dbg_value(i64 %23, !164, !DIExpression(), !169)
  %24 = getelementptr i8, ptr %22, i64 1, !dbg !183
    #dbg_value(ptr %24, !153, !DIExpression(), !169)
  %25 = shl i64 %23, 3, !dbg !184
    #dbg_value(i64 %25, !164, !DIExpression(), !169)
    #dbg_value(i64 %25, !165, !DIExpression(), !169)
  %26 = sext i8 %21 to i64, !dbg !185
  %27 = add i64 %25, %26, !dbg !186
    #dbg_value(i64 %9, !159, !DIExpression(), !169)
    #dbg_value(i64 %27, !164, !DIExpression(), !169)
    #dbg_value(ptr %24, !153, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !169)
  %28 = load i8, ptr %24, align 1, !dbg !175, !tbaa !176
  %29 = zext i8 %28 to i64, !dbg !179
  %30 = getelementptr [256 x i8], ptr @ruby_digit36_to_number_table, i64 0, i64 %29, !dbg !179
  %31 = load i8, ptr %30, align 1, !dbg !179, !tbaa !176
    #dbg_value(i8 %31, !167, !DIExpression(DW_OP_LLVM_convert, 8, DW_ATE_signed, DW_OP_LLVM_convert, 32, DW_ATE_signed, DW_OP_stack_value), !187)
  %32 = icmp ne i8 %31, -1, !dbg !180
  %33 = icmp slt i8 %31, 8
  %34 = and i1 %32, %33, !dbg !182
  br i1 %34, label %20, label %43, !dbg !182

35:                                               ; preds = %7
    #dbg_value(i64 poison, !164, !DIExpression(), !169)
    #dbg_value(i8 %15, !167, !DIExpression(DW_OP_LLVM_convert, 8, DW_ATE_signed, DW_OP_LLVM_convert, 32, DW_ATE_signed, DW_OP_stack_value), !187)
  br i1 %18, label %36, label %43, !dbg !182

36:                                               ; preds = %35
  %37 = getelementptr i8, ptr %10, i64 1, !dbg !183
    #dbg_value(ptr %37, !153, !DIExpression(), !169)
  %38 = shl i64 %8, 3, !dbg !184
    #dbg_value(i64 %38, !164, !DIExpression(), !169)
    #dbg_value(i64 %38, !165, !DIExpression(), !169)
  %39 = sext i8 %15 to i64, !dbg !185
  %40 = add i64 %38, %39, !dbg !186
    #dbg_value(i64 %40, !164, !DIExpression(), !169)
  %41 = add nsw i64 %9, -1, !dbg !188
    #dbg_value(i64 %41, !159, !DIExpression(), !169)
  %42 = icmp eq i64 %41, 0, !dbg !189
  br i1 %42, label %43, label %7, !dbg !190, !llvm.loop !191

43:                                               ; preds = %36, %35, %20, %19
  %44 = phi ptr [ %10, %19 ], [ %24, %20 ], [ %6, %36 ], [ %10, %35 ]
  %45 = phi i64 [ %8, %19 ], [ %27, %20 ], [ %40, %36 ], [ %8, %35 ]
  %46 = ptrtoint ptr %44 to i64, !dbg !194
  %47 = ptrtoint ptr %0 to i64, !dbg !194
  %48 = sub i64 %46, %47, !dbg !194
  br label %49, !dbg !195

49:                                               ; preds = %3, %43
  %50 = phi i64 [ %48, %43 ], [ 0, %3 ], !dbg !169
  %51 = phi i64 [ %45, %43 ], [ 0, %3 ], !dbg !169
  store i64 %50, ptr %2, align 8, !dbg !169, !tbaa !196
    #dbg_value(i64 %51, !151, !DIExpression(), !152)
  ret i64 %51, !dbg !198
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(i64 immarg, ptr captures(none)) #1

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(argmem: readwrite) uwtable(sync)
define i64 @ruby_scan_digits(ptr noundef %0, i64 noundef %1, i32 noundef %2, ptr noundef writeonly captures(none) %3, ptr noundef writeonly captures(none) initializes((0, 4)) %4) local_unnamed_addr #0 !dbg !154 {
    #dbg_value(ptr %0, !153, !DIExpression(), !199)
    #dbg_value(i64 %1, !159, !DIExpression(), !199)
    #dbg_value(i32 %2, !160, !DIExpression(), !199)
    #dbg_value(ptr %3, !161, !DIExpression(), !199)
    #dbg_value(ptr %4, !162, !DIExpression(), !199)
    #dbg_value(ptr %0, !163, !DIExpression(), !199)
    #dbg_value(i64 0, !164, !DIExpression(), !199)
  %6 = sext i32 %2 to i64, !dbg !200
    #dbg_value(i64 poison, !166, !DIExpression(), !199)
  store i32 0, ptr %4, align 4, !dbg !201, !tbaa !202
  %7 = icmp eq i64 %1, 0, !dbg !204
  br i1 %7, label %74, label %8, !dbg !205

8:                                                ; preds = %5
  %9 = getelementptr i8, ptr %0, i64 %1, !dbg !206
  br label %10, !dbg !206

10:                                               ; preds = %8, %65
  %11 = phi i64 [ %61, %65 ], [ 0, %8 ]
  %12 = phi i64 [ %66, %65 ], [ %1, %8 ]
  %13 = phi ptr [ %47, %65 ], [ %0, %8 ]
  %14 = icmp slt i64 %12, 0
  br i1 %14, label %15, label %46

15:                                               ; preds = %10
    #dbg_value(ptr %13, !153, !DIExpression(), !199)
    #dbg_value(i64 %12, !159, !DIExpression(), !199)
    #dbg_value(i64 %11, !164, !DIExpression(), !199)
  %16 = load i8, ptr %13, align 1, !dbg !207, !tbaa !176
  %17 = zext i8 %16 to i64, !dbg !208
  %18 = getelementptr [256 x i8], ptr @ruby_digit36_to_number_table, i64 0, i64 %17, !dbg !208
  %19 = load i8, ptr %18, align 1, !dbg !208, !tbaa !176
  %20 = icmp ne i8 %19, -1, !dbg !209
  %21 = sext i8 %19 to i32
  %22 = icmp sgt i32 %2, %21
  %23 = and i1 %20, %22, !dbg !210
  br i1 %23, label %24, label %68, !dbg !210

24:                                               ; preds = %15, %37
  %25 = phi i8 [ %41, %37 ], [ %19, %15 ]
  %26 = phi ptr [ %28, %37 ], [ %13, %15 ]
  %27 = phi i64 [ %33, %37 ], [ %11, %15 ]
  %28 = getelementptr i8, ptr %26, i64 1, !dbg !211
    #dbg_value(i64 %27, !164, !DIExpression(), !199)
  %29 = tail call { i64, i1 } @llvm.umul.with.overflow.i64(i64 %6, i64 %27), !dbg !212
  %30 = extractvalue { i64, i1 } %29, 1, !dbg !212
  %31 = mul i64 %27, %6, !dbg !214
    #dbg_value(i64 %31, !164, !DIExpression(), !199)
    #dbg_value(i64 %31, !165, !DIExpression(), !199)
  %32 = sext i8 %25 to i64, !dbg !215
  %33 = add i64 %31, %32, !dbg !216
    #dbg_value(i64 %33, !164, !DIExpression(), !199)
  %34 = icmp ult i64 %33, %31, !dbg !217
  %35 = or i1 %30, %34, !dbg !219
  br i1 %35, label %36, label %37, !dbg !219

36:                                               ; preds = %24
  store i32 1, ptr %4, align 4, !dbg !219, !tbaa !202
  br label %37, !dbg !219

37:                                               ; preds = %36, %24
    #dbg_value(ptr %28, !153, !DIExpression(), !199)
    #dbg_value(i64 %12, !159, !DIExpression(), !199)
    #dbg_value(i64 %33, !164, !DIExpression(), !199)
    #dbg_value(ptr %28, !153, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !199)
  %38 = load i8, ptr %28, align 1, !dbg !207, !tbaa !176
  %39 = zext i8 %38 to i64, !dbg !208
  %40 = getelementptr [256 x i8], ptr @ruby_digit36_to_number_table, i64 0, i64 %39, !dbg !208
  %41 = load i8, ptr %40, align 1, !dbg !208, !tbaa !176
    #dbg_value(i8 %41, !167, !DIExpression(DW_OP_LLVM_convert, 8, DW_ATE_signed, DW_OP_LLVM_convert, 32, DW_ATE_signed, DW_OP_stack_value), !220)
  %42 = icmp ne i8 %41, -1, !dbg !209
  %43 = sext i8 %41 to i32
    #dbg_value(i32 %43, !167, !DIExpression(), !220)
  %44 = icmp sgt i32 %2, %43
  %45 = and i1 %42, %44, !dbg !210
  br i1 %45, label %24, label %68, !dbg !210

46:                                               ; preds = %10
    #dbg_value(ptr poison, !153, !DIExpression(), !199)
    #dbg_value(i64 %12, !159, !DIExpression(), !199)
    #dbg_value(i64 poison, !164, !DIExpression(), !199)
  %47 = getelementptr i8, ptr %13, i64 1, !dbg !211
    #dbg_value(ptr %47, !153, !DIExpression(), !199)
  %48 = load i8, ptr %13, align 1, !dbg !207, !tbaa !176
  %49 = zext i8 %48 to i64, !dbg !208
  %50 = getelementptr [256 x i8], ptr @ruby_digit36_to_number_table, i64 0, i64 %49, !dbg !208
  %51 = load i8, ptr %50, align 1, !dbg !208, !tbaa !176
    #dbg_value(i8 %51, !167, !DIExpression(DW_OP_LLVM_convert, 8, DW_ATE_signed, DW_OP_LLVM_convert, 32, DW_ATE_signed, DW_OP_stack_value), !220)
  %52 = icmp ne i8 %51, -1, !dbg !209
  %53 = sext i8 %51 to i32
    #dbg_value(i32 %53, !167, !DIExpression(), !220)
  %54 = icmp sgt i32 %2, %53
  %55 = and i1 %52, %54, !dbg !210
  br i1 %55, label %56, label %68, !dbg !210

56:                                               ; preds = %46
  %57 = tail call { i64, i1 } @llvm.umul.with.overflow.i64(i64 %6, i64 %11), !dbg !212
  %58 = extractvalue { i64, i1 } %57, 1, !dbg !212
  %59 = mul i64 %11, %6, !dbg !214
    #dbg_value(i64 %59, !164, !DIExpression(), !199)
    #dbg_value(i64 %59, !165, !DIExpression(), !199)
  %60 = sext i8 %51 to i64, !dbg !215
  %61 = add i64 %59, %60, !dbg !216
    #dbg_value(i64 %61, !164, !DIExpression(), !199)
  %62 = icmp ult i64 %61, %59, !dbg !217
  %63 = or i1 %58, %62, !dbg !219
  br i1 %63, label %64, label %65, !dbg !219

64:                                               ; preds = %56
  store i32 1, ptr %4, align 4, !dbg !219, !tbaa !202
  br label %65, !dbg !219

65:                                               ; preds = %56, %64
    #dbg_value(ptr %47, !153, !DIExpression(), !199)
    #dbg_value(i64 %61, !164, !DIExpression(), !199)
  %66 = add nsw i64 %12, -1, !dbg !221
    #dbg_value(i64 %66, !159, !DIExpression(), !199)
  %67 = icmp eq i64 %66, 0, !dbg !222
  br i1 %67, label %68, label %10, !dbg !223, !llvm.loop !224

68:                                               ; preds = %65, %46, %37, %15
  %69 = phi ptr [ %13, %15 ], [ %28, %37 ], [ %13, %46 ], [ %9, %65 ]
  %70 = phi i64 [ %11, %15 ], [ %33, %37 ], [ %11, %46 ], [ %61, %65 ]
  %71 = ptrtoint ptr %69 to i64, !dbg !226
  %72 = ptrtoint ptr %0 to i64, !dbg !226
  %73 = sub i64 %71, %72, !dbg !226
  br label %74, !dbg !227

74:                                               ; preds = %5, %68
  %75 = phi i64 [ %73, %68 ], [ 0, %5 ], !dbg !199
  %76 = phi i64 [ %70, %68 ], [ 0, %5 ], !dbg !199
  store i64 %75, ptr %3, align 8, !dbg !199, !tbaa !196
  ret i64 %76, !dbg !228
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(i64 immarg, ptr captures(none)) #1

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(argmem: readwrite) uwtable(sync)
define i64 @ruby_scan_hex(ptr noundef nonnull %0, i64 noundef %1, ptr noundef nonnull writeonly captures(none) %2) local_unnamed_addr #0 !dbg !229 {
    #dbg_value(ptr %0, !231, !DIExpression(), !236)
    #dbg_value(i64 %1, !232, !DIExpression(), !236)
    #dbg_value(ptr %2, !233, !DIExpression(), !236)
    #dbg_value(ptr %0, !153, !DIExpression(), !237)
    #dbg_value(i64 %1, !159, !DIExpression(), !237)
    #dbg_value(i32 16, !160, !DIExpression(), !237)
    #dbg_value(ptr %2, !161, !DIExpression(), !237)
    #dbg_value(ptr poison, !162, !DIExpression(), !237)
    #dbg_value(ptr %0, !163, !DIExpression(), !237)
    #dbg_value(i64 0, !164, !DIExpression(), !237)
    #dbg_value(i64 poison, !166, !DIExpression(), !237)
    #dbg_value(i32 0, !234, !DIExpression(), !236)
  %4 = icmp eq i64 %1, 0, !dbg !239
  br i1 %4, label %49, label %5, !dbg !240

5:                                                ; preds = %3
  %6 = getelementptr i8, ptr %0, i64 %1, !dbg !241
  br label %7, !dbg !241

7:                                                ; preds = %36, %5
  %8 = phi i64 [ %40, %36 ], [ 0, %5 ]
  %9 = phi i64 [ %41, %36 ], [ %1, %5 ]
  %10 = phi ptr [ %37, %36 ], [ %0, %5 ]
  %11 = icmp slt i64 %9, 0
    #dbg_value(i64 %9, !159, !DIExpression(), !237)
    #dbg_value(i64 %9, !159, !DIExpression(), !237)
    #dbg_value(ptr %10, !153, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !237)
    #dbg_value(ptr %10, !153, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !237)
  %12 = load i8, ptr %10, align 1, !dbg !242, !tbaa !176
  %13 = zext i8 %12 to i64, !dbg !243
  %14 = getelementptr [256 x i8], ptr @ruby_digit36_to_number_table, i64 0, i64 %13, !dbg !243
  %15 = load i8, ptr %14, align 1, !dbg !243, !tbaa !176
  %16 = icmp ne i8 %15, -1, !dbg !244
  %17 = icmp slt i8 %15, 16
  %18 = and i1 %16, %17, !dbg !245
  br i1 %11, label %19, label %35

19:                                               ; preds = %7
    #dbg_value(i64 %8, !164, !DIExpression(), !237)
  br i1 %18, label %20, label %43, !dbg !245

20:                                               ; preds = %19, %20
  %21 = phi i8 [ %31, %20 ], [ %15, %19 ]
  %22 = phi ptr [ %24, %20 ], [ %10, %19 ]
  %23 = phi i64 [ %27, %20 ], [ %8, %19 ]
    #dbg_value(ptr %22, !153, !DIExpression(), !237)
    #dbg_value(i64 %23, !164, !DIExpression(), !237)
  %24 = getelementptr i8, ptr %22, i64 1, !dbg !246
    #dbg_value(ptr %24, !153, !DIExpression(), !237)
  %25 = shl i64 %23, 4, !dbg !247
    #dbg_value(i64 %25, !164, !DIExpression(), !237)
    #dbg_value(i64 %25, !165, !DIExpression(), !237)
  %26 = sext i8 %21 to i64, !dbg !248
  %27 = add i64 %25, %26, !dbg !249
    #dbg_value(i64 %9, !159, !DIExpression(), !237)
    #dbg_value(i64 %27, !164, !DIExpression(), !237)
    #dbg_value(ptr %24, !153, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !237)
  %28 = load i8, ptr %24, align 1, !dbg !242, !tbaa !176
  %29 = zext i8 %28 to i64, !dbg !243
  %30 = getelementptr [256 x i8], ptr @ruby_digit36_to_number_table, i64 0, i64 %29, !dbg !243
  %31 = load i8, ptr %30, align 1, !dbg !243, !tbaa !176
    #dbg_value(i8 %31, !167, !DIExpression(DW_OP_LLVM_convert, 8, DW_ATE_signed, DW_OP_LLVM_convert, 32, DW_ATE_signed, DW_OP_stack_value), !250)
  %32 = icmp ne i8 %31, -1, !dbg !244
  %33 = icmp slt i8 %31, 16
  %34 = and i1 %32, %33, !dbg !245
  br i1 %34, label %20, label %43, !dbg !245

35:                                               ; preds = %7
    #dbg_value(i64 poison, !164, !DIExpression(), !237)
    #dbg_value(i8 %15, !167, !DIExpression(DW_OP_LLVM_convert, 8, DW_ATE_signed, DW_OP_LLVM_convert, 32, DW_ATE_signed, DW_OP_stack_value), !250)
  br i1 %18, label %36, label %43, !dbg !245

36:                                               ; preds = %35
  %37 = getelementptr i8, ptr %10, i64 1, !dbg !246
    #dbg_value(ptr %37, !153, !DIExpression(), !237)
  %38 = shl i64 %8, 4, !dbg !247
    #dbg_value(i64 %38, !164, !DIExpression(), !237)
    #dbg_value(i64 %38, !165, !DIExpression(), !237)
  %39 = sext i8 %15 to i64, !dbg !248
  %40 = add i64 %38, %39, !dbg !249
    #dbg_value(i64 %40, !164, !DIExpression(), !237)
  %41 = add nsw i64 %9, -1, !dbg !251
    #dbg_value(i64 %41, !159, !DIExpression(), !237)
  %42 = icmp eq i64 %41, 0, !dbg !252
  br i1 %42, label %43, label %7, !dbg !253, !llvm.loop !254

43:                                               ; preds = %36, %35, %20, %19
  %44 = phi ptr [ %10, %19 ], [ %24, %20 ], [ %6, %36 ], [ %10, %35 ]
  %45 = phi i64 [ %8, %19 ], [ %27, %20 ], [ %40, %36 ], [ %8, %35 ]
  %46 = ptrtoint ptr %44 to i64, !dbg !256
  %47 = ptrtoint ptr %0 to i64, !dbg !256
  %48 = sub i64 %46, %47, !dbg !256
  br label %49, !dbg !257

49:                                               ; preds = %3, %43
  %50 = phi i64 [ %48, %43 ], [ 0, %3 ], !dbg !237
  %51 = phi i64 [ %45, %43 ], [ 0, %3 ], !dbg !237
  store i64 %50, ptr %2, align 8, !dbg !237, !tbaa !196
    #dbg_value(i64 %51, !235, !DIExpression(), !236)
  ret i64 %51, !dbg !258
}

; Function Attrs: nounwind sspstrong uwtable(sync)
define i64 @ruby_strtoul(ptr noundef nonnull %0, ptr noundef writeonly captures(address_is_null) %1, i32 noundef %2) local_unnamed_addr #2 !dbg !259 {
    #dbg_value(ptr %0, !264, !DIExpression(), !274)
    #dbg_value(ptr %1, !265, !DIExpression(), !274)
    #dbg_value(i32 %2, !266, !DIExpression(), !274)
    #dbg_value(i32 0, !270, !DIExpression(), !274)
    #dbg_value(ptr %0, !273, !DIExpression(), !274)
  %4 = icmp slt i32 %2, 0, !dbg !275
  br i1 %4, label %5, label %7, !dbg !275

5:                                                ; preds = %3
  %6 = tail call ptr @rb_errno_ptr() #21, !dbg !277
  store i32 22, ptr %6, align 4, !dbg !279, !tbaa !202
  br label %108, !dbg !280

7:                                                ; preds = %3
  %8 = icmp eq i32 %2, 1, !dbg !281
  %9 = icmp samesign ugt i32 %2, 36
  %10 = or i1 %8, %9, !dbg !283
  br i1 %10, label %14, label %11, !dbg !283

11:                                               ; preds = %7
    #dbg_value(ptr %0, !264, !DIExpression(), !274)
  %12 = load i8, ptr %0, align 1, !dbg !284, !tbaa !176
  %13 = icmp eq i8 %12, 0, !dbg !285
  br i1 %13, label %47, label %16, !dbg !285

14:                                               ; preds = %7
  %15 = tail call ptr @rb_errno_ptr() #21, !dbg !286
  store i32 22, ptr %15, align 4, !dbg !288, !tbaa !202
  br label %108, !dbg !289

16:                                               ; preds = %11, %24
  %17 = phi i8 [ %26, %24 ], [ %12, %11 ]
  %18 = phi ptr [ %25, %24 ], [ %0, %11 ]
    #dbg_value(ptr %18, !264, !DIExpression(), !274)
  %19 = sext i8 %17 to i32, !dbg !284
    #dbg_value(i32 %19, !267, !DIExpression(), !274)
    #dbg_value(i32 %19, !290, !DIExpression(), !296)
  %20 = icmp ne i8 %17, 32, !dbg !298
  %21 = add nsw i32 %19, -14, !dbg !299
  %22 = icmp ult i32 %21, -5, !dbg !299
  %23 = select i1 %20, i1 %22, i1 false, !dbg !285
  br i1 %23, label %28, label %24, !dbg !300

24:                                               ; preds = %16
  %25 = getelementptr i8, ptr %18, i64 1, !dbg !301
    #dbg_value(ptr %25, !264, !DIExpression(), !274)
  %26 = load i8, ptr %25, align 1, !dbg !284, !tbaa !176
    #dbg_value(i8 %26, !267, !DIExpression(DW_OP_LLVM_convert, 8, DW_ATE_signed, DW_OP_LLVM_convert, 32, DW_ATE_signed, DW_OP_stack_value), !274)
  %27 = icmp eq i8 %26, 0, !dbg !285
  br i1 %27, label %47, label %16, !dbg !285, !llvm.loop !302

28:                                               ; preds = %16
  switch i8 %17, label %33 [
    i8 43, label %29
    i8 45, label %31
  ], !dbg !303

29:                                               ; preds = %28
    #dbg_value(i32 1, !270, !DIExpression(), !274)
  %30 = getelementptr i8, ptr %18, i64 1, !dbg !305
    #dbg_value(ptr %30, !264, !DIExpression(), !274)
  br label %33, !dbg !307

31:                                               ; preds = %28
    #dbg_value(i32 -1, !270, !DIExpression(), !274)
  %32 = getelementptr i8, ptr %18, i64 1, !dbg !308
    #dbg_value(ptr %32, !264, !DIExpression(), !274)
  br label %33, !dbg !311

33:                                               ; preds = %28, %31, %29
  %34 = phi ptr [ %18, %28 ], [ %32, %31 ], [ %30, %29 ]
  %35 = phi i1 [ false, %28 ], [ true, %31 ], [ false, %29 ]
  %36 = load i8, ptr %34, align 1, !dbg !312, !tbaa !176
    #dbg_value(i32 poison, !270, !DIExpression(), !274)
    #dbg_value(ptr %34, !264, !DIExpression(), !274)
  %37 = icmp eq i8 %36, 48, !dbg !314
  br i1 %37, label %38, label %47, !dbg !314

38:                                               ; preds = %33
  %39 = getelementptr i8, ptr %34, i64 1, !dbg !315
    #dbg_value(ptr %39, !273, !DIExpression(), !274)
  %40 = icmp eq i32 %2, 0, !dbg !317
  switch i32 %2, label %52 [
    i32 16, label %41
    i32 0, label %41
  ], !dbg !319

41:                                               ; preds = %38, %38
  %42 = load i8, ptr %39, align 1, !dbg !320, !tbaa !176
  switch i8 %42, label %45 [
    i8 120, label %43
    i8 88, label %43
  ], !dbg !323

43:                                               ; preds = %41, %41
    #dbg_value(i32 16, !268, !DIExpression(), !274)
  %44 = getelementptr i8, ptr %34, i64 2, !dbg !324
    #dbg_value(ptr %44, !264, !DIExpression(), !274)
  br label %52, !dbg !326

45:                                               ; preds = %41
  %46 = select i1 %40, i32 8, i32 16, !dbg !327
    #dbg_value(i32 %46, !268, !DIExpression(), !274)
    #dbg_value(ptr %39, !264, !DIExpression(), !274)
  br label %52

47:                                               ; preds = %24, %11, %33
  %48 = phi i1 [ %35, %33 ], [ false, %11 ], [ false, %24 ]
  %49 = phi ptr [ %34, %33 ], [ %0, %11 ], [ %25, %24 ]
  %50 = icmp eq i32 %2, 0, !dbg !329
  %51 = select i1 %50, i32 10, i32 %2, !dbg !331
    #dbg_value(i32 %51, !268, !DIExpression(), !274)
  br label %52

52:                                               ; preds = %38, %45, %43, %47
  %53 = phi i1 [ %35, %43 ], [ %35, %45 ], [ %48, %47 ], [ %35, %38 ]
  %54 = phi ptr [ %44, %43 ], [ %39, %45 ], [ %49, %47 ], [ %39, %38 ], !dbg !274
  %55 = phi i32 [ 16, %43 ], [ %46, %45 ], [ %51, %47 ], [ %2, %38 ], !dbg !332
  %56 = phi ptr [ %39, %43 ], [ %39, %45 ], [ %0, %47 ], [ %39, %38 ], !dbg !274
    #dbg_value(ptr %56, !273, !DIExpression(), !274)
    #dbg_value(i32 %55, !268, !DIExpression(), !274)
    #dbg_value(ptr %54, !264, !DIExpression(), !274)
    #dbg_value(ptr %54, !153, !DIExpression(), !333)
    #dbg_value(i64 -1, !159, !DIExpression(), !333)
    #dbg_value(i32 %55, !160, !DIExpression(), !333)
    #dbg_value(ptr poison, !161, !DIExpression(), !333)
    #dbg_value(ptr poison, !162, !DIExpression(), !333)
    #dbg_value(ptr %54, !163, !DIExpression(), !333)
    #dbg_value(i64 0, !164, !DIExpression(), !333)
  %57 = sext i32 %55 to i64, !dbg !335
    #dbg_value(i64 poison, !166, !DIExpression(), !333)
    #dbg_value(i32 0, !269, !DIExpression(), !274)
    #dbg_value(ptr %54, !153, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !333)
  %58 = load i8, ptr %54, align 1, !dbg !336, !tbaa !176
  %59 = zext i8 %58 to i64, !dbg !337
  %60 = getelementptr [256 x i8], ptr @ruby_digit36_to_number_table, i64 0, i64 %59, !dbg !337
  %61 = load i8, ptr %60, align 1, !dbg !337, !tbaa !176
  %62 = icmp ne i8 %61, -1, !dbg !338
  %63 = sext i8 %61 to i32
  %64 = icmp sgt i32 %55, %63
  %65 = and i1 %62, %64, !dbg !339
  br i1 %65, label %66, label %90, !dbg !339

66:                                               ; preds = %52, %66
  %67 = phi i8 [ %83, %66 ], [ %61, %52 ]
  %68 = phi ptr [ %71, %66 ], [ %54, %52 ]
  %69 = phi i64 [ %76, %66 ], [ 0, %52 ]
  %70 = phi i32 [ %79, %66 ], [ 0, %52 ]
    #dbg_value(ptr %68, !153, !DIExpression(), !333)
    #dbg_value(i64 %69, !164, !DIExpression(), !333)
    #dbg_value(i32 %70, !269, !DIExpression(), !274)
  %71 = getelementptr i8, ptr %68, i64 1, !dbg !340
    #dbg_value(ptr %71, !153, !DIExpression(), !333)
  %72 = tail call { i64, i1 } @llvm.umul.with.overflow.i64(i64 %57, i64 %69), !dbg !341
  %73 = extractvalue { i64, i1 } %72, 1, !dbg !341
  %74 = mul i64 %69, %57, !dbg !342
    #dbg_value(i64 %74, !164, !DIExpression(), !333)
    #dbg_value(i64 %74, !165, !DIExpression(), !333)
  %75 = sext i8 %67 to i64, !dbg !343
  %76 = add i64 %74, %75, !dbg !344
    #dbg_value(i64 %76, !164, !DIExpression(), !333)
  %77 = icmp ult i64 %76, %74, !dbg !345
  %78 = or i1 %73, %77, !dbg !346
  %79 = select i1 %78, i32 1, i32 %70, !dbg !346
    #dbg_value(i32 %79, !269, !DIExpression(), !274)
    #dbg_value(i64 -1, !159, !DIExpression(), !333)
    #dbg_value(ptr %71, !153, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !333)
  %80 = load i8, ptr %71, align 1, !dbg !336, !tbaa !176
  %81 = zext i8 %80 to i64, !dbg !337
  %82 = getelementptr [256 x i8], ptr @ruby_digit36_to_number_table, i64 0, i64 %81, !dbg !337
  %83 = load i8, ptr %82, align 1, !dbg !337, !tbaa !176
    #dbg_value(i8 %83, !167, !DIExpression(DW_OP_LLVM_convert, 8, DW_ATE_signed, DW_OP_LLVM_convert, 32, DW_ATE_signed, DW_OP_stack_value), !347)
  %84 = icmp ne i8 %83, -1, !dbg !338
  %85 = sext i8 %83 to i32
    #dbg_value(i32 %85, !167, !DIExpression(), !347)
  %86 = icmp sgt i32 %55, %85
  %87 = and i1 %84, %86, !dbg !339
  br i1 %87, label %66, label %88, !dbg !339

88:                                               ; preds = %66
  %89 = icmp eq i32 %79, 0, !dbg !348
  br label %90, !dbg !350

90:                                               ; preds = %88, %52
  %91 = phi i1 [ true, %52 ], [ %89, %88 ], !dbg !333
  %92 = phi i64 [ 0, %52 ], [ %76, %88 ], !dbg !352
  %93 = phi ptr [ %54, %52 ], [ %71, %88 ]
    #dbg_value(!DIArgList(ptr %93, ptr %54), !271, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_arg, 1, DW_OP_minus, DW_OP_stack_value), !274)
    #dbg_value(i64 %92, !272, !DIExpression(), !274)
    #dbg_value(ptr poison, !273, !DIExpression(), !274)
  %94 = icmp eq ptr %1, null, !dbg !350
  br i1 %94, label %102, label %95, !dbg !350

95:                                               ; preds = %90
  %96 = icmp eq ptr %93, %54, !dbg !353
  %97 = ptrtoint ptr %93 to i64, !dbg !355
    #dbg_value(!DIArgList(i64 %97, ptr %54), !271, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_arg, 1, DW_OP_minus, DW_OP_stack_value), !274)
  %98 = ptrtoint ptr %54 to i64, !dbg !355
    #dbg_value(!DIArgList(i64 %97, i64 %98), !271, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_arg, 1, DW_OP_minus, DW_OP_stack_value), !274)
  %99 = sub i64 %97, %98, !dbg !355
    #dbg_value(i64 %99, !271, !DIExpression(), !274)
  %100 = getelementptr i8, ptr %54, i64 %99
  %101 = select i1 %96, ptr %56, ptr %100, !dbg !353
    #dbg_value(ptr %101, !273, !DIExpression(), !274)
  store ptr %101, ptr %1, align 8, !dbg !356, !tbaa !357
  br label %102, !dbg !360

102:                                              ; preds = %95, %90
  br i1 %91, label %105, label %103, !dbg !348

103:                                              ; preds = %102
  %104 = tail call ptr @rb_errno_ptr() #21, !dbg !361
  store i32 34, ptr %104, align 4, !dbg !363, !tbaa !202
  br label %108, !dbg !364

105:                                              ; preds = %102
  %106 = sub i64 0, %92
  %107 = select i1 %53, i64 %106, i64 %92, !dbg !365
  br label %108, !dbg !365

108:                                              ; preds = %105, %103, %14, %5
  %109 = phi i64 [ 0, %5 ], [ 0, %14 ], [ -1, %103 ], [ %107, %105 ], !dbg !274
  ret i64 %109, !dbg !367
}

declare !dbg !368 ptr @rb_errno_ptr() local_unnamed_addr #3

; Function Attrs: nounwind sspstrong uwtable(sync)
define void @ruby_qsort(ptr noundef %0, i64 noundef %1, i64 noundef %2, ptr noundef %3, ptr noundef %4) local_unnamed_addr #2 !dbg !372 {
  %6 = alloca %struct.bsd_qsort_r_args, align 8, !DIAssignID !393
    #dbg_assign(i1 poison, !388, !DIExpression(), !393, ptr %6, !DIExpression(), !394)
    #dbg_value(ptr %0, !383, !DIExpression(), !394)
    #dbg_value(i64 %1, !384, !DIExpression(), !394)
    #dbg_value(i64 %2, !385, !DIExpression(), !394)
    #dbg_value(ptr %3, !386, !DIExpression(), !394)
    #dbg_value(ptr %4, !387, !DIExpression(), !394)
  call void @llvm.lifetime.start.p0(i64 16, ptr nonnull %6) #21, !dbg !395
  store ptr %3, ptr %6, align 8, !dbg !396, !tbaa !397, !DIAssignID !399
    #dbg_assign(ptr %3, !388, !DIExpression(DW_OP_LLVM_fragment, 0, 64), !399, ptr %6, !DIExpression(), !394)
  %7 = getelementptr inbounds nuw i8, ptr %6, i64 8, !dbg !400
  store ptr %4, ptr %7, align 8, !dbg !401, !tbaa !402, !DIAssignID !403
    #dbg_assign(ptr %4, !388, !DIExpression(DW_OP_LLVM_fragment, 64, 64), !403, ptr %7, !DIExpression(), !394)
  call void @qsort_r(ptr noundef %0, i64 noundef %1, i64 noundef %2, ptr noundef nonnull %6, ptr noundef nonnull @cmp_bsd_qsort) #21, !dbg !404
  call void @llvm.lifetime.end.p0(i64 16, ptr nonnull %6) #21, !dbg !405
  ret void, !dbg !405
}

declare !dbg !406 void @qsort_r(ptr noundef, i64 noundef, i64 noundef, ptr noundef, ptr noundef) local_unnamed_addr #3

; Function Attrs: nounwind sspstrong uwtable(sync)
define internal i32 @cmp_bsd_qsort(ptr noundef readonly captures(none) %0, ptr noundef %1, ptr noundef %2) #2 !dbg !413 {
    #dbg_value(ptr %0, !415, !DIExpression(), !421)
    #dbg_value(ptr %1, !416, !DIExpression(), !421)
    #dbg_value(ptr %2, !417, !DIExpression(), !421)
    #dbg_value(ptr %0, !418, !DIExpression(), !421)
  %4 = load ptr, ptr %0, align 8, !dbg !422, !tbaa !397
  %5 = getelementptr i8, ptr %0, i64 8, !dbg !423
  %6 = load ptr, ptr %5, align 8, !dbg !423, !tbaa !402
  %7 = tail call i32 %4(ptr noundef %1, ptr noundef %2, ptr noundef %6) #21, !dbg !424
  ret i32 %7, !dbg !425
}

; Function Attrs: nounwind sspstrong uwtable(sync)
define noalias nonnull ptr @ruby_strdup(ptr noundef nonnull readonly captures(none) %0) local_unnamed_addr #2 !dbg !426 {
    #dbg_value(ptr %0, !430, !DIExpression(), !433)
  %2 = tail call i64 @strlen(ptr noundef nonnull dereferenceable(1) %0) #21, !dbg !434
  %3 = add i64 %2, 1, !dbg !435
    #dbg_value(i64 %3, !432, !DIExpression(), !433)
  %4 = tail call noalias nonnull ptr @ruby_xmalloc(i64 noundef %3) #22, !dbg !436
    #dbg_value(ptr %4, !431, !DIExpression(), !433)
    #dbg_value(ptr %4, !437, !DIExpression(), !445)
    #dbg_value(ptr %0, !443, !DIExpression(), !445)
    #dbg_value(i64 %3, !444, !DIExpression(), !445)
  %5 = icmp eq i64 %3, 0, !dbg !447
  br i1 %5, label %7, label %6, !dbg !447

6:                                                ; preds = %1
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %4, ptr noundef nonnull readonly align 1 %0, i64 noundef %3, i1 noundef false) #21, !dbg !449
  br label %7, !dbg !451

7:                                                ; preds = %1, %6
  ret ptr %4, !dbg !452
}

; Function Attrs: mustprogress nocallback nofree nounwind willreturn memory(argmem: read)
declare !dbg !453 i64 @strlen(ptr noundef captures(none)) local_unnamed_addr #4

; Function Attrs: allocsize(0)
declare !dbg !457 noalias nonnull ptr @ruby_xmalloc(i64 noundef) local_unnamed_addr #5

; Function Attrs: nounwind sspstrong uwtable(sync)
define noalias nonnull ptr @ruby_getcwd() local_unnamed_addr #2 !dbg !461 {
  %1 = tail call ptr @getcwd(ptr noundef null, i64 noundef 0) #21, !dbg !466
    #dbg_value(ptr %1, !465, !DIExpression(), !467)
  %2 = icmp eq ptr %1, null, !dbg !468
  br i1 %2, label %3, label %4, !dbg !470

3:                                                ; preds = %0
  tail call void @rb_sys_fail(ptr noundef nonnull @.str) #23, !dbg !471
  unreachable, !dbg !471

4:                                                ; preds = %0
  %5 = ptrtoint ptr %1 to i64, !dbg !472
  %6 = tail call i64 @rb_ensure(ptr noundef nonnull @getcwd_strdup, i64 noundef %5, ptr noundef nonnull @getcwd_free, i64 noundef %5) #21, !dbg !473
  %7 = inttoptr i64 %6 to ptr, !dbg !474
  ret ptr %7, !dbg !475
}

declare !dbg !476 ptr @getcwd(ptr noundef, i64 noundef) local_unnamed_addr #3

; Function Attrs: noreturn
declare !dbg !480 void @rb_sys_fail(ptr noundef) local_unnamed_addr #6

declare !dbg !484 i64 @rb_ensure(ptr noundef, i64 noundef, ptr noundef, i64 noundef) local_unnamed_addr #3

; Function Attrs: nounwind sspstrong uwtable(sync)
define internal i64 @getcwd_strdup(i64 noundef %0) #2 !dbg !491 {
    #dbg_value(i64 %0, !493, !DIExpression(), !494)
  %2 = inttoptr i64 %0 to ptr, !dbg !495
    #dbg_value(ptr %2, !430, !DIExpression(), !496)
  %3 = tail call i64 @strlen(ptr noundef nonnull readonly dereferenceable(1) %2) #21, !dbg !498
  %4 = add i64 %3, 1, !dbg !499
    #dbg_value(i64 %4, !432, !DIExpression(), !496)
  %5 = tail call noalias nonnull ptr @ruby_xmalloc(i64 noundef %4) #22, !dbg !500
    #dbg_value(ptr %5, !431, !DIExpression(), !496)
    #dbg_value(ptr %5, !437, !DIExpression(), !501)
    #dbg_value(ptr %2, !443, !DIExpression(), !501)
    #dbg_value(i64 %4, !444, !DIExpression(), !501)
  %6 = icmp eq i64 %4, 0, !dbg !503
  br i1 %6, label %8, label %7, !dbg !503

7:                                                ; preds = %1
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %5, ptr noundef nonnull readonly align 1 %2, i64 noundef %4, i1 noundef false) #21, !dbg !504
  br label %8, !dbg !505

8:                                                ; preds = %1, %7
  %9 = ptrtoint ptr %5 to i64, !dbg !506
  ret i64 %9, !dbg !507
}

; Function Attrs: mustprogress nounwind sspstrong willreturn uwtable(sync)
define internal noundef i64 @getcwd_free(i64 noundef %0) #7 !dbg !508 {
    #dbg_value(i64 %0, !510, !DIExpression(), !511)
  %2 = inttoptr i64 %0 to ptr, !dbg !512
  tail call void @free(ptr noundef %2), !dbg !513
  ret i64 4, !dbg !514
}

; Function Attrs: nounwind sspstrong uwtable(sync)
define void @ruby_each_words(ptr noundef %0, ptr noundef nonnull readonly captures(none) %1, ptr noundef %2) local_unnamed_addr #2 !dbg !515 {
    #dbg_value(ptr %0, !522, !DIExpression(), !527)
    #dbg_value(ptr %1, !523, !DIExpression(), !527)
    #dbg_value(ptr %2, !524, !DIExpression(), !527)
  %4 = icmp eq ptr %0, null, !dbg !528
  br i1 %4, label %32, label %5, !dbg !530

5:                                                ; preds = %3
    #dbg_value(ptr %0, !522, !DIExpression(), !527)
  %6 = load i8, ptr %0, align 1, !dbg !531, !tbaa !176
  %7 = icmp eq i8 %6, 0, !dbg !534
  br i1 %7, label %32, label %8, !dbg !534

8:                                                ; preds = %5, %15
  %9 = phi i8 [ %16, %15 ], [ %6, %5 ], !dbg !535
  %10 = phi ptr [ %17, %15 ], [ %0, %5 ]
    #dbg_value(ptr %10, !522, !DIExpression(), !527)
  %11 = freeze i8 %9
  switch i8 %11, label %18 [
    i8 44, label %12
    i8 32, label %12
    i8 13, label %12
    i8 12, label %12
    i8 11, label %12
    i8 10, label %12
    i8 9, label %12
    i8 0, label %32
  ], !dbg !537

12:                                               ; preds = %8, %8, %8, %8, %8, %8, %8
  %13 = getelementptr i8, ptr %10, i64 1, !dbg !538
    #dbg_value(ptr %13, !522, !DIExpression(), !527)
  %14 = load i8, ptr %13, align 1, !dbg !535, !tbaa !176
  br label %15, !dbg !539

15:                                               ; preds = %12, %25
  %16 = phi i8 [ %14, %12 ], [ %30, %25 ]
  %17 = phi ptr [ %13, %12 ], [ %20, %25 ]
  br label %8, !llvm.loop !540

18:                                               ; preds = %8, %22
  %19 = phi i8 [ %24, %22 ], [ %11, %8 ], !dbg !542
  %20 = phi ptr [ %23, %22 ], [ %10, %8 ], !dbg !543
    #dbg_value(ptr %20, !525, !DIExpression(), !527)
  %21 = freeze i8 %19
  switch i8 %21, label %22 [
    i8 0, label %25
    i8 44, label %25
    i8 32, label %25
    i8 13, label %25
    i8 12, label %25
    i8 11, label %25
    i8 10, label %25
    i8 9, label %25
  ], !dbg !544

22:                                               ; preds = %18
  %23 = getelementptr i8, ptr %20, i64 1, !dbg !545
    #dbg_value(ptr %23, !525, !DIExpression(), !527)
  %24 = load i8, ptr %23, align 1, !dbg !542, !tbaa !176
  br label %18, !dbg !546, !llvm.loop !547

25:                                               ; preds = %18, %18, %18, %18, %18, %18, %18, %18
  %26 = ptrtoint ptr %20 to i64, !dbg !548
  %27 = ptrtoint ptr %10 to i64, !dbg !548
  %28 = sub i64 %26, %27, !dbg !548
  %29 = trunc i64 %28 to i32, !dbg !549
    #dbg_value(i32 %29, !526, !DIExpression(), !527)
  tail call void %1(ptr noundef nonnull %10, i32 noundef %29, ptr noundef %2) #21, !dbg !550
    #dbg_value(ptr %20, !522, !DIExpression(), !527)
  %30 = load i8, ptr %20, align 1, !dbg !531, !tbaa !176
  %31 = icmp eq i8 %30, 0, !dbg !534
  br i1 %31, label %32, label %15, !dbg !534

32:                                               ; preds = %25, %8, %5, %3
  ret void, !dbg !551
}

; Function Attrs: nounwind sspstrong uwtable(sync)
define double @ruby_strtod(ptr noundef nonnull %0, ptr noundef writeonly captures(address_is_null) %1) local_unnamed_addr #2 !dbg !552 {
  %3 = alloca i32, align 4, !DIAssignID !643
    #dbg_assign(i1 poison, !561, !DIExpression(), !643, ptr %3, !DIExpression(), !644)
  %4 = alloca i32, align 4, !DIAssignID !645
    #dbg_assign(i1 poison, !564, !DIExpression(), !645, ptr %4, !DIExpression(), !644)
    #dbg_value(ptr %0, !556, !DIExpression(), !644)
    #dbg_value(ptr %1, !557, !DIExpression(), !644)
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %3) #21, !dbg !646
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %4) #21, !dbg !646
  %5 = tail call ptr @rb_errno_ptr() #21, !dbg !647
  store i32 0, ptr %5, align 4, !dbg !648, !tbaa !202
    #dbg_value(i32 0, !577, !DIExpression(), !644)
    #dbg_value(i32 0, !578, !DIExpression(), !644)
    #dbg_value(i32 0, !579, !DIExpression(), !644)
    #dbg_value(double 0.000000e+00, !593, !DIExpression(), !644)
    #dbg_value(ptr %0, !580, !DIExpression(), !644)
  br label %6, !dbg !649

6:                                                ; preds = %15, %2
  %7 = phi ptr [ %0, %2 ], [ %16, %15 ], !dbg !651
    #dbg_value(ptr %7, !580, !DIExpression(), !644)
  %8 = load i8, ptr %7, align 1, !dbg !652, !tbaa !176
  switch i8 %8, label %17 [
    i8 45, label %10
    i8 43, label %9
    i8 0, label %1221
    i8 9, label %15
    i8 10, label %15
    i8 11, label %15
    i8 12, label %15
    i8 13, label %15
    i8 32, label %15
  ], !dbg !654

9:                                                ; preds = %6
  br label %10, !dbg !655

10:                                               ; preds = %6, %9
  %11 = phi i32 [ 0, %9 ], [ 1, %6 ], !dbg !644
    #dbg_value(i32 %11, !579, !DIExpression(), !644)
  %12 = getelementptr i8, ptr %7, i64 1, !dbg !655
    #dbg_value(ptr %12, !580, !DIExpression(), !644)
  %13 = load i8, ptr %12, align 1, !dbg !658, !tbaa !176
  %14 = icmp eq i8 %13, 0, !dbg !658
  br i1 %14, label %1221, label %17, !dbg !658

15:                                               ; preds = %6, %6, %6, %6, %6, %6
  %16 = getelementptr i8, ptr %7, i64 1, !dbg !659
    #dbg_value(ptr %16, !580, !DIExpression(), !644)
  br label %6, !dbg !660, !llvm.loop !661

17:                                               ; preds = %6, %10
  %18 = phi i8 [ %13, %10 ], [ %8, %6 ], !dbg !664
  %19 = phi i32 [ %11, %10 ], [ 0, %6 ], !dbg !644
  %20 = phi ptr [ %12, %10 ], [ %7, %6 ], !dbg !666
    #dbg_value(ptr %20, !580, !DIExpression(), !644)
    #dbg_value(i32 %19, !579, !DIExpression(), !644)
    #dbg_label(!604, !667)
  %21 = icmp eq i8 %18, 48, !dbg !668
  br i1 %21, label %22, label %186, !dbg !668

22:                                               ; preds = %17
  %23 = getelementptr i8, ptr %20, i64 1, !dbg !669
  %24 = load i8, ptr %23, align 1, !dbg !669, !tbaa !176
  switch i8 %24, label %182 [
    i8 120, label %25
    i8 88, label %25
  ], !dbg !672

25:                                               ; preds = %22, %22
    #dbg_value(ptr %23, !580, !DIExpression(), !644)
    #dbg_value(ptr %23, !581, !DIExpression(), !644)
    #dbg_value(double 0.000000e+00, !584, !DIExpression(), !644)
    #dbg_value(double 1.000000e+00, !583, !DIExpression(), !644)
    #dbg_value(i32 -4, !575, !DIExpression(), !644)
  %26 = getelementptr i8, ptr %20, i64 2, !dbg !673
    #dbg_value(ptr %26, !580, !DIExpression(), !644)
  %27 = load i8, ptr %26, align 1, !dbg !676, !tbaa !176
  %28 = icmp eq i8 %27, 0, !dbg !676
  br i1 %28, label %1221, label %29, !dbg !677

29:                                               ; preds = %25
  %30 = sext i8 %27 to i32, !dbg !678
  %31 = tail call ptr @memchr(ptr noundef nonnull dereferenceable(1) @ruby_hexdigits, i32 %30, i64 33), !dbg !679
    #dbg_value(ptr %31, !582, !DIExpression(), !644)
  %32 = icmp ne ptr %31, null, !dbg !680
  %33 = icmp eq i8 %27, 46
  %34 = or i1 %33, %32, !dbg !681
  br i1 %34, label %35, label %1221, !dbg !681

35:                                               ; preds = %29
  %36 = icmp eq i8 %27, 48, !dbg !682
  br i1 %36, label %37, label %44, !dbg !682

37:                                               ; preds = %35, %37
  %38 = phi ptr [ %39, %37 ], [ %26, %35 ], !dbg !684
    #dbg_value(ptr %38, !580, !DIExpression(), !644)
  %39 = getelementptr i8, ptr %38, i64 1, !dbg !685
    #dbg_value(ptr %39, !580, !DIExpression(), !644)
  %40 = load i8, ptr %39, align 1, !dbg !687, !tbaa !176
  switch i8 %40, label %41 [
    i8 48, label %37
    i8 0, label %1221
  ], !dbg !688

41:                                               ; preds = %37
  %42 = sext i8 %40 to i32, !dbg !687
  %43 = tail call ptr @memchr(ptr noundef nonnull dereferenceable(1) @ruby_hexdigits, i32 %42, i64 33), !dbg !689
    #dbg_value(ptr %43, !582, !DIExpression(), !644)
  br label %44, !dbg !690

44:                                               ; preds = %41, %35
  %45 = phi i8 [ %40, %41 ], [ %27, %35 ]
  %46 = phi ptr [ %39, %41 ], [ %26, %35 ], !dbg !684
  %47 = phi ptr [ %43, %41 ], [ %31, %35 ], !dbg !684
    #dbg_value(ptr %47, !582, !DIExpression(), !644)
    #dbg_value(ptr %46, !580, !DIExpression(), !644)
  %48 = icmp eq ptr %47, null, !dbg !691
  br i1 %48, label %69, label %49, !dbg !691

49:                                               ; preds = %44, %64
  %50 = phi i32 [ %60, %64 ], [ -4, %44 ], !dbg !684
  %51 = phi ptr [ %61, %64 ], [ %46, %44 ], !dbg !684
  %52 = phi ptr [ %67, %64 ], [ %47, %44 ], !dbg !684
  %53 = phi double [ %65, %64 ], [ 1.000000e+00, %44 ], !dbg !684
  %54 = phi double [ %59, %64 ], [ 0.000000e+00, %44 ], !dbg !684
    #dbg_value(double %54, !584, !DIExpression(), !644)
    #dbg_value(double %53, !583, !DIExpression(), !644)
    #dbg_value(ptr %52, !582, !DIExpression(), !644)
    #dbg_value(ptr %51, !580, !DIExpression(), !644)
    #dbg_value(i32 %50, !575, !DIExpression(), !644)
  %55 = ptrtoint ptr %52 to i64, !dbg !693
  %56 = sub i64 %55, ptrtoint (ptr @ruby_hexdigits to i64), !dbg !693
  %57 = and i64 %56, 15, !dbg !696
  %58 = uitofp nneg i64 %57 to double, !dbg !697
  %59 = tail call double @llvm.fmuladd.f64(double %53, double %58, double %54), !dbg !698
    #dbg_value(double %59, !584, !DIExpression(), !644)
  %60 = add i32 %50, 4, !dbg !699
    #dbg_value(i32 %60, !575, !DIExpression(), !644)
    #dbg_value(double poison, !583, !DIExpression(), !644)
  %61 = getelementptr i8, ptr %51, i64 1, !dbg !700
    #dbg_value(ptr %61, !580, !DIExpression(), !644)
  %62 = load i8, ptr %61, align 1, !dbg !701, !tbaa !176
  %63 = icmp eq i8 %62, 0, !dbg !701
  br i1 %63, label %177, label %64, !dbg !702

64:                                               ; preds = %49
  %65 = fmul double %53, 6.250000e-02, !dbg !703
    #dbg_value(double %65, !583, !DIExpression(), !644)
  %66 = sext i8 %62 to i32, !dbg !701
  %67 = tail call ptr @memchr(ptr noundef nonnull dereferenceable(1) @ruby_hexdigits, i32 %66, i64 33), !dbg !704
    #dbg_value(ptr %67, !582, !DIExpression(), !644)
  %68 = icmp eq ptr %67, null, !dbg !702
  br i1 %68, label %69, label %49, !dbg !705, !llvm.loop !706

69:                                               ; preds = %64, %44
  %70 = phi i8 [ %45, %44 ], [ %62, %64 ], !dbg !709
  %71 = phi i32 [ -4, %44 ], [ %60, %64 ]
  %72 = phi ptr [ %46, %44 ], [ %61, %64 ]
  %73 = phi double [ 1.000000e+00, %44 ], [ %65, %64 ]
  %74 = phi double [ 0.000000e+00, %44 ], [ %59, %64 ]
    #dbg_value(double %74, !584, !DIExpression(), !644)
    #dbg_value(double %73, !583, !DIExpression(), !644)
    #dbg_value(ptr %72, !580, !DIExpression(), !644)
    #dbg_value(i32 %71, !575, !DIExpression(), !644)
  %75 = icmp eq i8 %70, 46, !dbg !711
  br i1 %75, label %76, label %127, !dbg !712

76:                                               ; preds = %69
  %77 = getelementptr i8, ptr %72, i64 1, !dbg !713
    #dbg_value(ptr %77, !580, !DIExpression(), !644)
  %78 = load i8, ptr %77, align 1, !dbg !714, !tbaa !176
  %79 = icmp eq i8 %78, 0, !dbg !714
  br i1 %79, label %177, label %80, !dbg !715

80:                                               ; preds = %76
  %81 = sext i8 %78 to i32, !dbg !714
  %82 = tail call ptr @memchr(ptr noundef nonnull dereferenceable(1) @ruby_hexdigits, i32 %81, i64 33), !dbg !716
    #dbg_value(ptr %82, !582, !DIExpression(), !644)
  %83 = icmp eq ptr %82, null, !dbg !717
  br i1 %83, label %127, label %84, !dbg !715

84:                                               ; preds = %80
  %85 = icmp slt i32 %71, 0, !dbg !718
    #dbg_value(ptr %77, !580, !DIExpression(), !644)
    #dbg_value(i32 %71, !575, !DIExpression(), !644)
  %86 = icmp eq i8 %78, 48
  %87 = and i1 %85, %86, !dbg !718
  br i1 %87, label %88, label %94, !dbg !718

88:                                               ; preds = %84, %88
  %89 = phi ptr [ %91, %88 ], [ %77, %84 ]
  %90 = phi i32 [ %92, %88 ], [ %71, %84 ]
    #dbg_value(ptr %89, !580, !DIExpression(), !644)
    #dbg_value(i32 %90, !575, !DIExpression(), !644)
  %91 = getelementptr i8, ptr %89, i64 1, !dbg !721
    #dbg_value(ptr %91, !580, !DIExpression(), !644)
  %92 = add i32 %90, -4, !dbg !724
    #dbg_value(i32 %92, !575, !DIExpression(), !644)
  %93 = load i8, ptr %91, align 1, !dbg !725, !tbaa !176
  switch i8 %93, label %94 [
    i8 48, label %88
    i8 0, label %177
  ], !dbg !726

94:                                               ; preds = %88, %84
  %95 = phi ptr [ %77, %84 ], [ %91, %88 ]
  %96 = phi i32 [ %71, %84 ], [ %92, %88 ]
  %97 = phi i8 [ %78, %84 ], [ %93, %88 ]
  br label %98, !dbg !727

98:                                               ; preds = %94, %123
  %99 = phi i8 [ %125, %123 ], [ %97, %94 ]
  %100 = phi double [ %111, %123 ], [ %74, %94 ]
  %101 = phi double [ %112, %123 ], [ %73, %94 ]
  %102 = phi ptr [ %124, %123 ], [ %95, %94 ]
    #dbg_value(double %100, !584, !DIExpression(), !644)
    #dbg_value(double %101, !583, !DIExpression(), !644)
    #dbg_value(ptr %102, !580, !DIExpression(), !644)
  %103 = sext i8 %99 to i32, !dbg !729
  %104 = tail call ptr @memchr(ptr noundef nonnull dereferenceable(1) @ruby_hexdigits, i32 %103, i64 33), !dbg !731
    #dbg_value(ptr %104, !582, !DIExpression(), !644)
  %105 = icmp eq ptr %104, null, !dbg !732
  br i1 %105, label %127, label %106, !dbg !727

106:                                              ; preds = %98
  %107 = ptrtoint ptr %104 to i64, !dbg !733
  %108 = sub i64 %107, ptrtoint (ptr @ruby_hexdigits to i64), !dbg !733
  %109 = and i64 %108, 15, !dbg !735
  %110 = uitofp nneg i64 %109 to double, !dbg !736
  %111 = tail call double @llvm.fmuladd.f64(double %101, double %110, double %100), !dbg !737
    #dbg_value(double %111, !584, !DIExpression(), !644)
  %112 = fmul double %101, 6.250000e-02, !dbg !738
    #dbg_value(double %112, !583, !DIExpression(), !644)
  %113 = fcmp oeq double %112, 0.000000e+00, !dbg !740
  br i1 %113, label %114, label %123, !dbg !740

114:                                              ; preds = %106, %119
  %115 = phi ptr [ %116, %119 ], [ %102, %106 ], !dbg !741
    #dbg_value(ptr %115, !580, !DIExpression(), !644)
  %116 = getelementptr i8, ptr %115, i64 1, !dbg !742
    #dbg_value(ptr %116, !580, !DIExpression(), !644)
  %117 = load i8, ptr %116, align 1, !dbg !744, !tbaa !176
  %118 = icmp eq i8 %117, 0, !dbg !744
  br i1 %118, label %177, label %119, !dbg !745

119:                                              ; preds = %114
  %120 = sext i8 %117 to i32, !dbg !744
  %121 = tail call ptr @memchr(ptr noundef nonnull dereferenceable(1) @ruby_hexdigits, i32 %120, i64 33), !dbg !746
  %122 = icmp eq ptr %121, null, !dbg !745
  br i1 %122, label %127, label %114, !dbg !747, !llvm.loop !748

123:                                              ; preds = %106
  %124 = getelementptr i8, ptr %102, i64 1, !dbg !750
    #dbg_value(double %111, !584, !DIExpression(), !644)
    #dbg_value(double %112, !583, !DIExpression(), !644)
    #dbg_value(ptr %124, !580, !DIExpression(), !644)
  %125 = load i8, ptr %124, align 1, !dbg !729, !tbaa !176
  %126 = icmp eq i8 %125, 0, !dbg !729
  br i1 %126, label %177, label %98, !dbg !732, !llvm.loop !751

127:                                              ; preds = %98, %119, %80, %69
  %128 = phi i8 [ %70, %69 ], [ %78, %80 ], [ %117, %119 ], [ %99, %98 ], !dbg !753
  %129 = phi i32 [ %71, %69 ], [ %71, %80 ], [ %96, %119 ], [ %96, %98 ], !dbg !699
  %130 = phi ptr [ %72, %69 ], [ %77, %80 ], [ %116, %119 ], [ %102, %98 ], !dbg !684
  %131 = phi double [ %74, %69 ], [ %74, %80 ], [ %111, %119 ], [ %100, %98 ], !dbg !684
    #dbg_value(double %131, !584, !DIExpression(), !644)
    #dbg_value(ptr %130, !580, !DIExpression(), !644)
    #dbg_value(i32 %129, !575, !DIExpression(), !644)
  switch i8 %128, label %177 [
    i8 80, label %132
    i8 112, label %132
  ], !dbg !755

132:                                              ; preds = %127, %127
  %133 = getelementptr i8, ptr %130, i64 1, !dbg !756
    #dbg_value(ptr %133, !580, !DIExpression(), !644)
  %134 = load i8, ptr %133, align 1, !dbg !758, !tbaa !176
  %135 = sext i8 %134 to i32, !dbg !758
  %136 = sub nsw i32 44, %135, !dbg !759
    #dbg_value(i32 %136, !567, !DIExpression(), !644)
  %137 = tail call i32 @llvm.abs.i32(i32 %136, i1 true), !dbg !760
  %138 = icmp eq i32 %137, 1, !dbg !762
  %139 = getelementptr i8, ptr %130, i64 2, !dbg !762
  %140 = select i1 %138, i32 %136, i32 1, !dbg !762
  %141 = select i1 %138, ptr %139, ptr %133, !dbg !762
    #dbg_value(ptr %141, !580, !DIExpression(), !644)
    #dbg_value(i32 %140, !567, !DIExpression(), !644)
    #dbg_value(i32 0, !574, !DIExpression(), !644)
  %142 = load i8, ptr %141, align 1, !dbg !763, !tbaa !176
    #dbg_value(i8 %142, !566, !DIExpression(DW_OP_LLVM_convert, 8, DW_ATE_unsigned, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_stack_value), !644)
  %143 = add i8 %142, -58, !dbg !764
  %144 = icmp ult i8 %143, -10, !dbg !764
  br i1 %144, label %1221, label %145, !dbg !764

145:                                              ; preds = %132
  %146 = zext nneg i8 %142 to i32, !dbg !763
    #dbg_value(i32 %146, !566, !DIExpression(), !644)
  %147 = mul i32 %140, %129
  br label %148, !dbg !766

148:                                              ; preds = %145, %170
  %149 = phi i32 [ %157, %170 ], [ %146, %145 ], !dbg !767
  %150 = phi i32 [ %154, %170 ], [ 0, %145 ], !dbg !767
  %151 = phi ptr [ %155, %170 ], [ %141, %145 ], !dbg !767
    #dbg_value(ptr %151, !580, !DIExpression(), !644)
    #dbg_value(i32 %150, !574, !DIExpression(), !644)
    #dbg_value(i32 %149, !566, !DIExpression(), !644)
  %152 = mul i32 %150, 10, !dbg !768
    #dbg_value(i32 poison, !574, !DIExpression(), !644)
  %153 = add nsw i32 %149, -48, !dbg !770
  %154 = add i32 %153, %152, !dbg !771
    #dbg_value(i32 %154, !574, !DIExpression(), !644)
  %155 = getelementptr i8, ptr %151, i64 1, !dbg !772
    #dbg_value(ptr %155, !580, !DIExpression(), !644)
  %156 = load i8, ptr %155, align 1, !dbg !773, !tbaa !176
  %157 = sext i8 %156 to i32, !dbg !773
    #dbg_value(i32 %157, !566, !DIExpression(), !644)
  %158 = add i32 %154, %147, !dbg !774
  %159 = icmp sgt i32 %158, 2095, !dbg !776
  br i1 %159, label %160, label %170, !dbg !776

160:                                              ; preds = %148
    #dbg_value(ptr %155, !580, !DIExpression(), !644)
    #dbg_value(i32 %157, !566, !DIExpression(), !644)
  %161 = add nsw i32 %157, -48, !dbg !777
  %162 = icmp ult i32 %161, 10, !dbg !777
  br i1 %162, label %163, label %173, !dbg !779

163:                                              ; preds = %160, %163
  %164 = phi ptr [ %165, %163 ], [ %155, %160 ]
    #dbg_value(ptr %164, !580, !DIExpression(), !644)
  %165 = getelementptr i8, ptr %164, i64 1, !dbg !780
    #dbg_value(ptr %165, !580, !DIExpression(), !644)
  %166 = load i8, ptr %165, align 1, !dbg !781, !tbaa !176
  %167 = sext i8 %166 to i32, !dbg !781
    #dbg_value(i32 %167, !566, !DIExpression(), !644)
  %168 = add nsw i32 %167, -48, !dbg !777
  %169 = icmp ult i32 %168, 10, !dbg !777
  br i1 %169, label %163, label %173, !dbg !779, !llvm.loop !782

170:                                              ; preds = %148
  %171 = add i8 %156, -48, !dbg !784
  %172 = icmp ult i8 %171, 10, !dbg !784
  br i1 %172, label %148, label %173, !dbg !785, !llvm.loop !786

173:                                              ; preds = %170, %163, %160
  %174 = phi ptr [ %155, %160 ], [ %165, %163 ], [ %155, %170 ], !dbg !772
    #dbg_value(ptr %174, !580, !DIExpression(), !644)
  %175 = mul i32 %154, %140, !dbg !788
  %176 = add i32 %175, %129, !dbg !789
    #dbg_value(i32 %176, !575, !DIExpression(), !644)
  br label %177, !dbg !790

177:                                              ; preds = %49, %88, %123, %114, %76, %127, %173
  %178 = phi double [ %131, %173 ], [ %131, %127 ], [ %74, %76 ], [ %111, %114 ], [ %111, %123 ], [ %74, %88 ], [ %59, %49 ]
  %179 = phi i32 [ %176, %173 ], [ %129, %127 ], [ %71, %76 ], [ %96, %114 ], [ %96, %123 ], [ %92, %88 ], [ %60, %49 ], !dbg !684
  %180 = phi ptr [ %174, %173 ], [ %130, %127 ], [ %77, %76 ], [ %116, %114 ], [ %124, %123 ], [ %91, %88 ], [ %61, %49 ], !dbg !684
    #dbg_value(ptr %180, !580, !DIExpression(), !644)
    #dbg_value(i32 %179, !575, !DIExpression(), !644)
  %181 = tail call double @ldexp(double noundef %178, i32 noundef %179) #24, !dbg !791
    #dbg_value(double %181, !593, !DIExpression(), !644)
  br label %1221, !dbg !792

182:                                              ; preds = %22, %182
  %183 = phi ptr [ %184, %182 ], [ %20, %22 ], !dbg !644
    #dbg_value(ptr %183, !580, !DIExpression(), !644)
  %184 = getelementptr i8, ptr %183, i64 1, !dbg !793
    #dbg_value(ptr %184, !580, !DIExpression(), !644)
  %185 = load i8, ptr %184, align 1, !dbg !794, !tbaa !176
  switch i8 %185, label %186 [
    i8 48, label %182
    i8 0, label %1221
  ], !dbg !795

186:                                              ; preds = %182, %17
  %187 = phi i8 [ %18, %17 ], [ %185, %182 ], !dbg !796
  %188 = phi ptr [ %20, %17 ], [ %184, %182 ], !dbg !644
    #dbg_value(ptr %188, !580, !DIExpression(), !644)
    #dbg_value(i32 poison, !578, !DIExpression(), !644)
    #dbg_value(ptr %188, !581, !DIExpression(), !644)
    #dbg_value(i32 0, !597, !DIExpression(), !644)
    #dbg_value(i32 0, !596, !DIExpression(), !644)
    #dbg_value(i32 0, !576, !DIExpression(), !644)
    #dbg_value(i32 0, !574, !DIExpression(), !644)
  %189 = sext i8 %187 to i32, !dbg !796
  %190 = add i8 %187, -48, !dbg !799
  %191 = icmp ult i8 %190, 10, !dbg !799
  br i1 %191, label %192, label %218, !dbg !800

192:                                              ; preds = %186, %209
  %193 = phi i32 [ %215, %209 ], [ %189, %186 ]
  %194 = phi i32 [ %211, %209 ], [ 0, %186 ]
  %195 = phi i32 [ %210, %209 ], [ 0, %186 ]
  %196 = phi ptr [ %213, %209 ], [ %188, %186 ]
  %197 = phi i32 [ %212, %209 ], [ 0, %186 ]
    #dbg_value(i32 %194, !597, !DIExpression(), !644)
    #dbg_value(i32 %195, !596, !DIExpression(), !644)
    #dbg_value(ptr %196, !580, !DIExpression(), !644)
    #dbg_value(i32 %197, !574, !DIExpression(), !644)
  %198 = icmp slt i32 %197, 9, !dbg !801
  br i1 %198, label %199, label %203, !dbg !801

199:                                              ; preds = %192
  %200 = mul i32 %195, 10, !dbg !803
  %201 = add i32 %200, -48, !dbg !804
  %202 = add i32 %201, %193, !dbg !805
    #dbg_value(i32 %202, !596, !DIExpression(), !644)
  br label %209, !dbg !806

203:                                              ; preds = %192
  %204 = icmp samesign ult i32 %197, 17, !dbg !807
  br i1 %204, label %205, label %209, !dbg !807

205:                                              ; preds = %203
  %206 = mul i32 %194, 10, !dbg !809
  %207 = add i32 %206, -48, !dbg !810
  %208 = add i32 %207, %193, !dbg !811
    #dbg_value(i32 %208, !597, !DIExpression(), !644)
  br label %209, !dbg !812

209:                                              ; preds = %199, %205, %203
  %210 = phi i32 [ %202, %199 ], [ %195, %205 ], [ %195, %203 ], !dbg !644
  %211 = phi i32 [ %194, %199 ], [ %208, %205 ], [ %194, %203 ], !dbg !644
    #dbg_value(i32 %211, !597, !DIExpression(), !644)
    #dbg_value(i32 %210, !596, !DIExpression(), !644)
  %212 = add i32 %197, 1, !dbg !813
    #dbg_value(i32 %212, !574, !DIExpression(), !644)
  %213 = getelementptr i8, ptr %196, i64 1, !dbg !814
    #dbg_value(ptr %213, !580, !DIExpression(), !644)
  %214 = load i8, ptr %213, align 1, !dbg !796, !tbaa !176
  %215 = sext i8 %214 to i32, !dbg !796
    #dbg_value(i32 %215, !566, !DIExpression(), !644)
  %216 = add i8 %214, -48, !dbg !799
  %217 = icmp ult i8 %216, 10, !dbg !799
  br i1 %217, label %192, label %218, !dbg !800, !llvm.loop !815

218:                                              ; preds = %209, %186
  %219 = phi i32 [ 0, %186 ], [ %212, %209 ], !dbg !817
  %220 = phi ptr [ %188, %186 ], [ %213, %209 ], !dbg !644
  %221 = phi i32 [ 0, %186 ], [ %210, %209 ], !dbg !644
  %222 = phi i32 [ 0, %186 ], [ %211, %209 ], !dbg !818
  %223 = phi i8 [ %187, %186 ], [ %214, %209 ], !dbg !796
  %224 = phi i32 [ %189, %186 ], [ %215, %209 ], !dbg !796
    #dbg_value(i32 %219, !575, !DIExpression(), !644)
  %225 = icmp eq i8 %223, 46, !dbg !819
  br i1 %225, label %226, label %319, !dbg !819

226:                                              ; preds = %218
  %227 = getelementptr i8, ptr %220, i64 1, !dbg !820
    #dbg_value(ptr %227, !580, !DIExpression(), !644)
  %228 = load i8, ptr %227, align 1, !dbg !821, !tbaa !176
  %229 = sext i8 %228 to i32, !dbg !821
    #dbg_value(i32 %229, !566, !DIExpression(), !644)
    #dbg_value(i32 %229, !822, !DIExpression(), !825)
  %230 = add nsw i32 %229, -58, !dbg !828
  %231 = icmp ult i32 %230, -10, !dbg !828
  br i1 %231, label %319, label %232, !dbg !829

232:                                              ; preds = %226
  %233 = icmp eq i32 %219, 0, !dbg !830
  br i1 %233, label %234, label %251, !dbg !832

234:                                              ; preds = %232
    #dbg_value(ptr %227, !580, !DIExpression(), !644)
    #dbg_value(i32 0, !577, !DIExpression(), !644)
    #dbg_value(i32 %229, !566, !DIExpression(), !644)
  %235 = icmp eq i8 %228, 48, !dbg !833
  br i1 %235, label %236, label %245, !dbg !837

236:                                              ; preds = %234, %236
  %237 = phi ptr [ %240, %236 ], [ %227, %234 ]
  %238 = phi i32 [ %239, %236 ], [ 0, %234 ]
    #dbg_value(ptr %237, !580, !DIExpression(), !644)
    #dbg_value(i32 %238, !577, !DIExpression(), !644)
  %239 = add i32 %238, 1, !dbg !838
    #dbg_value(i32 %239, !577, !DIExpression(), !644)
  %240 = getelementptr i8, ptr %237, i64 1, !dbg !839
    #dbg_value(ptr %240, !580, !DIExpression(), !644)
  %241 = load i8, ptr %240, align 1, !dbg !840, !tbaa !176
    #dbg_value(i8 %241, !566, !DIExpression(DW_OP_LLVM_convert, 8, DW_ATE_signed, DW_OP_LLVM_convert, 32, DW_ATE_signed, DW_OP_stack_value), !644)
  %242 = icmp eq i8 %241, 48, !dbg !833
  br i1 %242, label %236, label %243, !dbg !837, !llvm.loop !841

243:                                              ; preds = %236
  %244 = sext i8 %241 to i32, !dbg !840
    #dbg_value(i32 %244, !566, !DIExpression(), !644)
  br label %245, !dbg !843

245:                                              ; preds = %243, %234
  %246 = phi i32 [ %229, %234 ], [ %244, %243 ], !dbg !845
  %247 = phi i32 [ 0, %234 ], [ %239, %243 ], !dbg !644
  %248 = phi ptr [ %227, %234 ], [ %240, %243 ], !dbg !845
  %249 = add nsw i32 %246, -49, !dbg !843
  %250 = icmp ult i32 %249, 9, !dbg !843
  br i1 %250, label %262, label %319, !dbg !843

251:                                              ; preds = %232, %310
  %252 = phi i32 [ %229, %232 ], [ %318, %310 ], !dbg !845
  %253 = phi i32 [ %219, %232 ], [ %311, %310 ], !dbg !846
  %254 = phi i32 [ 0, %232 ], [ %312, %310 ], !dbg !847
  %255 = phi i32 [ 0, %232 ], [ %313, %310 ], !dbg !644
  %256 = phi ptr [ %227, %232 ], [ %316, %310 ], !dbg !845
  %257 = phi ptr [ %188, %232 ], [ %268, %310 ], !dbg !848
  %258 = phi i32 [ %221, %232 ], [ %314, %310 ], !dbg !849
  %259 = phi i32 [ %222, %232 ], [ %315, %310 ], !dbg !818
    #dbg_value(i32 %259, !597, !DIExpression(), !644)
    #dbg_value(i32 %258, !596, !DIExpression(), !644)
    #dbg_value(ptr %257, !581, !DIExpression(), !644)
    #dbg_value(ptr %256, !580, !DIExpression(), !644)
    #dbg_value(i32 %255, !577, !DIExpression(), !644)
    #dbg_value(i32 %254, !576, !DIExpression(), !644)
    #dbg_value(i32 %253, !574, !DIExpression(), !644)
    #dbg_value(i32 %252, !566, !DIExpression(), !644)
  %260 = add nsw i32 %252, -48, !dbg !850
  %261 = icmp ult i32 %260, 10, !dbg !850
  br i1 %261, label %262, label %319, !dbg !851

262:                                              ; preds = %245, %251
  %263 = phi i32 [ %252, %251 ], [ %246, %245 ], !dbg !852
  %264 = phi i32 [ %253, %251 ], [ 0, %245 ], !dbg !846
  %265 = phi i32 [ %254, %251 ], [ %247, %245 ], !dbg !644
  %266 = phi i32 [ %255, %251 ], [ 0, %245 ], !dbg !644
  %267 = phi ptr [ %256, %251 ], [ %248, %245 ], !dbg !820
  %268 = phi ptr [ %257, %251 ], [ %248, %245 ], !dbg !644
  %269 = phi i32 [ %258, %251 ], [ %221, %245 ], !dbg !849
  %270 = phi i32 [ %259, %251 ], [ %222, %245 ], !dbg !818
    #dbg_value(i32 %270, !597, !DIExpression(), !644)
    #dbg_value(i32 %269, !596, !DIExpression(), !644)
    #dbg_value(ptr %268, !581, !DIExpression(), !644)
    #dbg_value(ptr %267, !580, !DIExpression(), !644)
    #dbg_value(i32 %266, !577, !DIExpression(), !644)
    #dbg_value(i32 %265, !576, !DIExpression(), !644)
    #dbg_value(i32 %264, !574, !DIExpression(), !644)
    #dbg_value(i32 %263, !566, !DIExpression(), !644)
    #dbg_label(!605, !853)
  %271 = add i32 %266, 1, !dbg !854
    #dbg_value(i32 %271, !577, !DIExpression(), !644)
  %272 = icmp sgt i32 %264, 60, !dbg !855
  br i1 %272, label %310, label %273, !dbg !855

273:                                              ; preds = %262
  %274 = add nsw i32 %263, -48, !dbg !857
    #dbg_value(i32 %274, !566, !DIExpression(), !644)
  %275 = icmp eq i32 %274, 0, !dbg !857
  br i1 %275, label %310, label %276, !dbg !857

276:                                              ; preds = %273
  %277 = add i32 %271, %265, !dbg !859
    #dbg_value(i32 %277, !576, !DIExpression(), !644)
    #dbg_value(i32 1, !571, !DIExpression(), !644)
    #dbg_value(i32 %270, !597, !DIExpression(), !644)
    #dbg_value(i32 %269, !596, !DIExpression(), !644)
    #dbg_value(i32 %264, !574, !DIExpression(), !644)
  %278 = icmp sgt i32 %271, 1, !dbg !861
  br i1 %278, label %279, label %296, !dbg !864

279:                                              ; preds = %276, %279
  %280 = phi i32 [ %291, %279 ], [ %270, %276 ]
  %281 = phi i32 [ %290, %279 ], [ %269, %276 ]
  %282 = phi i32 [ %284, %279 ], [ %264, %276 ]
  %283 = phi i32 [ %292, %279 ], [ 1, %276 ]
    #dbg_value(i32 %280, !597, !DIExpression(), !644)
    #dbg_value(i32 %281, !596, !DIExpression(), !644)
    #dbg_value(i32 %282, !574, !DIExpression(), !644)
    #dbg_value(i32 %283, !571, !DIExpression(), !644)
  %284 = add i32 %282, 1, !dbg !865
    #dbg_value(i32 %284, !574, !DIExpression(), !644)
  %285 = icmp slt i32 %282, 9, !dbg !867
  %286 = mul i32 %281, 10, !dbg !867
  %287 = icmp slt i32 %284, 18, !dbg !867
  %288 = mul i32 %280, 10, !dbg !867
  %289 = select i1 %287, i32 %288, i32 %280, !dbg !867
  %290 = select i1 %285, i32 %286, i32 %281, !dbg !867
  %291 = select i1 %285, i32 %280, i32 %289, !dbg !867
    #dbg_value(i32 %291, !597, !DIExpression(), !644)
    #dbg_value(i32 %290, !596, !DIExpression(), !644)
  %292 = add nuw nsw i32 %283, 1, !dbg !868
    #dbg_value(i32 %292, !571, !DIExpression(), !644)
  %293 = icmp eq i32 %283, %266, !dbg !861
  br i1 %293, label %294, label %279, !dbg !864, !llvm.loop !869

294:                                              ; preds = %279
  %295 = add i32 %264, %266, !dbg !864
  br label %296, !dbg !871

296:                                              ; preds = %294, %276
  %297 = phi i32 [ %264, %276 ], [ %295, %294 ], !dbg !644
  %298 = phi i32 [ %269, %276 ], [ %290, %294 ], !dbg !644
  %299 = phi i32 [ %270, %276 ], [ %291, %294 ], !dbg !818
  %300 = add i32 %297, 1, !dbg !871
    #dbg_value(i32 %300, !574, !DIExpression(), !644)
  %301 = icmp slt i32 %297, 9, !dbg !873
  br i1 %301, label %302, label %305, !dbg !873

302:                                              ; preds = %296
  %303 = mul i32 %298, 10, !dbg !874
  %304 = add i32 %303, %274, !dbg !875
    #dbg_value(i32 %304, !596, !DIExpression(), !644)
  br label %310, !dbg !876

305:                                              ; preds = %296
  %306 = icmp slt i32 %300, 18, !dbg !877
  br i1 %306, label %307, label %310, !dbg !877

307:                                              ; preds = %305
  %308 = mul i32 %299, 10, !dbg !879
  %309 = add i32 %308, %274, !dbg !880
    #dbg_value(i32 %309, !597, !DIExpression(), !644)
  br label %310, !dbg !881

310:                                              ; preds = %302, %307, %305, %273, %262
  %311 = phi i32 [ %264, %262 ], [ %264, %273 ], [ %300, %305 ], [ %300, %307 ], [ %300, %302 ], !dbg !644
  %312 = phi i32 [ %265, %262 ], [ %265, %273 ], [ %277, %305 ], [ %277, %307 ], [ %277, %302 ], !dbg !644
  %313 = phi i32 [ %271, %262 ], [ %271, %273 ], [ 0, %305 ], [ 0, %307 ], [ 0, %302 ], !dbg !882
  %314 = phi i32 [ %269, %262 ], [ %269, %273 ], [ %298, %305 ], [ %298, %307 ], [ %304, %302 ], !dbg !644
  %315 = phi i32 [ %270, %262 ], [ %270, %273 ], [ %299, %305 ], [ %309, %307 ], [ %299, %302 ], !dbg !818
    #dbg_value(i32 %315, !597, !DIExpression(), !644)
    #dbg_value(i32 %314, !596, !DIExpression(), !644)
    #dbg_value(i32 %313, !577, !DIExpression(), !644)
    #dbg_value(i32 %312, !576, !DIExpression(), !644)
    #dbg_value(i32 %311, !574, !DIExpression(), !644)
  %316 = getelementptr i8, ptr %267, i64 1, !dbg !883
    #dbg_value(ptr %316, !580, !DIExpression(), !644)
  %317 = load i8, ptr %316, align 1, !dbg !884, !tbaa !176
  %318 = sext i8 %317 to i32, !dbg !884
    #dbg_value(i32 %318, !566, !DIExpression(), !644)
  br label %251, !dbg !885, !llvm.loop !886

319:                                              ; preds = %218, %251, %245, %226
  %320 = phi i32 [ %252, %251 ], [ %246, %245 ], [ %229, %226 ], [ %224, %218 ], !dbg !644
  %321 = phi i32 [ %253, %251 ], [ 0, %245 ], [ %219, %226 ], [ %219, %218 ], !dbg !846
  %322 = phi i32 [ %254, %251 ], [ 0, %245 ], [ 0, %226 ], [ 0, %218 ], !dbg !847
  %323 = phi i32 [ %255, %251 ], [ %247, %245 ], [ 0, %226 ], [ 0, %218 ], !dbg !888
  %324 = phi ptr [ %256, %251 ], [ %248, %245 ], [ %227, %226 ], [ %220, %218 ], !dbg !644
  %325 = phi ptr [ %257, %251 ], [ %188, %245 ], [ %188, %226 ], [ %188, %218 ], !dbg !848
  %326 = phi i32 [ %258, %251 ], [ %221, %245 ], [ %221, %226 ], [ %221, %218 ], !dbg !849
  %327 = phi i32 [ %259, %251 ], [ %222, %245 ], [ %222, %226 ], [ %222, %218 ], !dbg !818
    #dbg_value(i32 %327, !597, !DIExpression(), !644)
    #dbg_value(i32 %326, !596, !DIExpression(), !644)
    #dbg_value(ptr %325, !581, !DIExpression(), !644)
    #dbg_value(ptr %324, !580, !DIExpression(), !644)
    #dbg_value(i32 %323, !577, !DIExpression(), !644)
    #dbg_value(i32 %322, !576, !DIExpression(), !644)
    #dbg_value(i32 %321, !574, !DIExpression(), !644)
    #dbg_value(i32 %320, !566, !DIExpression(), !644)
    #dbg_label(!611, !889)
    #dbg_value(i32 0, !568, !DIExpression(), !644)
  %328 = and i32 %320, -33, !dbg !890
  %329 = icmp eq i32 %328, 69, !dbg !890
  br i1 %329, label %330, label %391, !dbg !890

330:                                              ; preds = %319
  %331 = icmp ne i32 %321, 0, !dbg !892
  %332 = icmp ne i32 %323, 0
  %333 = select i1 %331, i1 true, i1 %332, !dbg !895
  %334 = or i1 %21, %333, !dbg !895
  br i1 %334, label %335, label %1221, !dbg !895

335:                                              ; preds = %330
    #dbg_value(ptr %324, !556, !DIExpression(), !644)
    #dbg_value(i32 0, !570, !DIExpression(), !644)
  %336 = getelementptr i8, ptr %324, i64 1, !dbg !896
    #dbg_value(ptr %336, !580, !DIExpression(), !644)
  %337 = load i8, ptr %336, align 1, !dbg !897, !tbaa !176
    #dbg_value(i8 %337, !566, !DIExpression(DW_OP_LLVM_convert, 8, DW_ATE_signed, DW_OP_LLVM_convert, 32, DW_ATE_signed, DW_OP_stack_value), !644)
  switch i8 %337, label %343 [
    i8 45, label %338
    i8 43, label %339
  ], !dbg !898

338:                                              ; preds = %335
    #dbg_value(i32 1, !570, !DIExpression(), !644)
  br label %339, !dbg !899

339:                                              ; preds = %335, %338
  %340 = phi i1 [ false, %338 ], [ true, %335 ], !dbg !901
    #dbg_value(i32 poison, !570, !DIExpression(), !644)
  %341 = getelementptr i8, ptr %324, i64 2, !dbg !902
    #dbg_value(ptr %341, !580, !DIExpression(), !644)
  %342 = load i8, ptr %341, align 1, !dbg !903, !tbaa !176
    #dbg_value(i8 %342, !566, !DIExpression(DW_OP_LLVM_convert, 8, DW_ATE_signed, DW_OP_LLVM_convert, 32, DW_ATE_signed, DW_OP_stack_value), !644)
  br label %343, !dbg !904

343:                                              ; preds = %339, %335
  %344 = phi i8 [ %337, %335 ], [ %342, %339 ]
  %345 = phi i1 [ true, %335 ], [ %340, %339 ], !dbg !901
  %346 = phi ptr [ %336, %335 ], [ %341, %339 ], !dbg !901
    #dbg_value(ptr %346, !580, !DIExpression(), !644)
    #dbg_value(i1 %345, !570, !DIExpression(DW_OP_LLVM_convert, 1, DW_ATE_signed, DW_OP_LLVM_convert, 32, DW_ATE_signed, DW_OP_stack_value), !644)
    #dbg_value(i8 %344, !566, !DIExpression(DW_OP_LLVM_convert, 8, DW_ATE_signed, DW_OP_LLVM_convert, 32, DW_ATE_signed, DW_OP_stack_value), !644)
  %347 = add i8 %344, -48, !dbg !905
  %348 = icmp ult i8 %347, 10, !dbg !905
  br i1 %348, label %349, label %391, !dbg !905

349:                                              ; preds = %343
    #dbg_value(ptr %346, !580, !DIExpression(), !644)
    #dbg_value(i8 %344, !566, !DIExpression(DW_OP_LLVM_convert, 8, DW_ATE_signed, DW_OP_LLVM_convert, 32, DW_ATE_signed, DW_OP_stack_value), !644)
  %350 = icmp eq i8 %344, 48, !dbg !907
  br i1 %350, label %351, label %356, !dbg !909

351:                                              ; preds = %349, %351
  %352 = phi ptr [ %353, %351 ], [ %346, %349 ]
    #dbg_value(ptr %352, !580, !DIExpression(), !644)
  %353 = getelementptr i8, ptr %352, i64 1, !dbg !910
    #dbg_value(ptr %353, !580, !DIExpression(), !644)
  %354 = load i8, ptr %353, align 1, !dbg !911, !tbaa !176
    #dbg_value(i8 %354, !566, !DIExpression(DW_OP_LLVM_convert, 8, DW_ATE_signed, DW_OP_LLVM_convert, 32, DW_ATE_signed, DW_OP_stack_value), !644)
  %355 = icmp eq i8 %354, 48, !dbg !907
  br i1 %355, label %351, label %356, !dbg !909, !llvm.loop !912

356:                                              ; preds = %351, %349
  %357 = phi i8 [ %344, %349 ], [ %354, %351 ]
  %358 = phi ptr [ %346, %349 ], [ %353, %351 ], !dbg !901
  %359 = add i8 %357, -49, !dbg !914
  %360 = icmp ult i8 %359, 9, !dbg !914
  br i1 %360, label %361, label %391, !dbg !914

361:                                              ; preds = %356
  %362 = add nsw i8 %357, -48, !dbg !916
  %363 = zext nneg i8 %362 to i32, !dbg !916
    #dbg_value(i32 %363, !595, !DIExpression(), !644)
    #dbg_value(ptr %358, !582, !DIExpression(), !644)
    #dbg_value(ptr %358, !580, !DIExpression(), !644)
  %364 = getelementptr i8, ptr %358, i64 1, !dbg !918
  %365 = load i8, ptr %364, align 1, !dbg !919, !tbaa !176
  %366 = add i8 %365, -48, !dbg !920
  %367 = icmp ult i8 %366, 10, !dbg !920
  br i1 %367, label %368, label %380, !dbg !921

368:                                              ; preds = %361, %368
  %369 = phi i8 [ %377, %368 ], [ %365, %361 ]
  %370 = phi ptr [ %376, %368 ], [ %364, %361 ]
  %371 = phi i32 [ %375, %368 ], [ %363, %361 ]
    #dbg_value(i32 %371, !595, !DIExpression(), !644)
  %372 = zext nneg i8 %369 to i32, !dbg !919
    #dbg_value(i32 %372, !566, !DIExpression(), !644)
  %373 = mul i32 %371, 10, !dbg !922
  %374 = add i32 %373, -48, !dbg !923
  %375 = add i32 %374, %372, !dbg !924
    #dbg_value(i32 %375, !595, !DIExpression(), !644)
    #dbg_value(ptr %370, !580, !DIExpression(), !644)
  %376 = getelementptr i8, ptr %370, i64 1, !dbg !918
    #dbg_value(ptr %376, !580, !DIExpression(), !644)
  %377 = load i8, ptr %376, align 1, !dbg !919, !tbaa !176
    #dbg_value(i8 %377, !566, !DIExpression(DW_OP_LLVM_convert, 8, DW_ATE_signed, DW_OP_LLVM_convert, 32, DW_ATE_signed, DW_OP_stack_value), !644)
  %378 = add i8 %377, -48, !dbg !920
  %379 = icmp ult i8 %378, 10, !dbg !920
  br i1 %379, label %368, label %380, !dbg !921, !llvm.loop !925

380:                                              ; preds = %368, %361
  %381 = phi i32 [ %363, %361 ], [ %375, %368 ], !dbg !927
  %382 = phi ptr [ %364, %361 ], [ %376, %368 ], !dbg !918
  %383 = ptrtoint ptr %382 to i64, !dbg !928
  %384 = ptrtoint ptr %358 to i64, !dbg !928
  %385 = sub i64 %383, %384, !dbg !928
  %386 = icmp sgt i64 %385, 8, !dbg !930
  %387 = tail call i32 @llvm.smin.i32(i32 %381, i32 19999)
  %388 = select i1 %386, i32 19999, i32 %387
    #dbg_value(i32 %388, !568, !DIExpression(), !644)
  %389 = sub i32 0, %388
  %390 = select i1 %345, i32 %388, i32 %389, !dbg !931
  br label %391, !dbg !931

391:                                              ; preds = %380, %343, %356, %319
  %392 = phi i32 [ 0, %319 ], [ 0, %356 ], [ 0, %343 ], [ %390, %380 ], !dbg !644
  %393 = phi ptr [ %324, %319 ], [ %358, %356 ], [ %324, %343 ], [ %382, %380 ], !dbg !644
  %394 = phi ptr [ %0, %319 ], [ %324, %356 ], [ %324, %343 ], [ %324, %380 ]
    #dbg_value(ptr %394, !556, !DIExpression(), !644)
    #dbg_value(ptr %393, !580, !DIExpression(), !644)
    #dbg_value(i32 %392, !568, !DIExpression(), !644)
  %395 = icmp eq i32 %321, 0, !dbg !933
  br i1 %395, label %396, label %401, !dbg !934

396:                                              ; preds = %391
  %397 = icmp ne i32 %323, 0, !dbg !935
  %398 = or i1 %21, %397, !dbg !936
  %399 = select i1 %398, i32 %19, i32 0, !dbg !936
  %400 = select i1 %398, ptr %393, ptr %394, !dbg !936
  br label %1221, !dbg !936

401:                                              ; preds = %391
  %402 = sub i32 %392, %322, !dbg !937
    #dbg_value(i32 %402, !568, !DIExpression(), !644)
    #dbg_value(i32 %402, !569, !DIExpression(), !644)
  %403 = icmp eq i32 %219, 0, !dbg !938
  %404 = select i1 %403, i32 %321, i32 %219, !dbg !940
    #dbg_value(i32 %404, !575, !DIExpression(), !644)
  %405 = tail call i32 @llvm.smin.i32(i32 %321, i32 17), !dbg !941
    #dbg_value(i32 %405, !573, !DIExpression(), !644)
  %406 = uitofp i32 %326 to double, !dbg !942
    #dbg_value(double %406, !593, !DIExpression(), !644)
  %407 = icmp sgt i32 %321, 9, !dbg !943
  br i1 %407, label %408, label %416, !dbg !943

408:                                              ; preds = %401
  %409 = add nsw i32 %405, -9, !dbg !945
  %410 = zext nneg i32 %409 to i64, !dbg !947
  %411 = getelementptr [23 x double], ptr @tens, i64 0, i64 %410, !dbg !947
  %412 = load double, ptr %411, align 8, !dbg !947, !tbaa !948
  %413 = uitofp i32 %327 to double, !dbg !950
  %414 = tail call double @llvm.fmuladd.f64(double %412, double %406, double %413), !dbg !951
    #dbg_value(double %414, !593, !DIExpression(), !644)
    #dbg_value(ptr null, !603, !DIExpression(), !644)
    #dbg_value(ptr null, !602, !DIExpression(), !644)
    #dbg_value(ptr null, !600, !DIExpression(), !644)
    #dbg_value(ptr null, !598, !DIExpression(), !644)
    #dbg_value(ptr null, !601, !DIExpression(), !644)
  %415 = icmp samesign ult i32 %321, 16, !dbg !952
  br i1 %415, label %416, label %453, !dbg !954

416:                                              ; preds = %401, %408
  %417 = phi double [ %414, %408 ], [ %406, %401 ]
  %418 = tail call i32 @llvm.get.rounding(), !dbg !955
  %419 = icmp eq i32 %418, 1, !dbg !956
  br i1 %419, label %420, label %453, !dbg !954

420:                                              ; preds = %416
  %421 = icmp eq i32 %392, %322, !dbg !957
  br i1 %421, label %1221, label %422, !dbg !960

422:                                              ; preds = %420
  %423 = icmp sgt i32 %402, 0, !dbg !961
  br i1 %423, label %424, label %445, !dbg !961

424:                                              ; preds = %422
  %425 = icmp samesign ult i32 %402, 23, !dbg !963
  br i1 %425, label %426, label %431, !dbg !963

426:                                              ; preds = %424
  %427 = zext nneg i32 %402 to i64, !dbg !966
  %428 = getelementptr [23 x double], ptr @tens, i64 0, i64 %427, !dbg !966
  %429 = load double, ptr %428, align 8, !dbg !966, !tbaa !948
  %430 = fmul double %417, %429, !dbg !966
    #dbg_value(double %430, !593, !DIExpression(), !644)
  br label %1221, !dbg !968

431:                                              ; preds = %424
    #dbg_value(!DIArgList(i32 15, i32 %321), !571, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_arg, 1, DW_OP_minus, DW_OP_stack_value), !644)
  %432 = sub i32 37, %321, !dbg !969
  %433 = icmp sgt i32 %402, %432, !dbg !971
  br i1 %433, label %453, label %434, !dbg !971

434:                                              ; preds = %431
  %435 = sub i32 15, %321, !dbg !972
    #dbg_value(i32 %435, !571, !DIExpression(), !644)
  %436 = sub i32 %402, %435, !dbg !973
    #dbg_value(i32 %436, !568, !DIExpression(), !644)
  %437 = sext i32 %435 to i64, !dbg !975
  %438 = getelementptr [23 x double], ptr @tens, i64 0, i64 %437, !dbg !975
  %439 = load double, ptr %438, align 8, !dbg !975, !tbaa !948
  %440 = fmul double %417, %439, !dbg !976
    #dbg_value(double %440, !593, !DIExpression(), !644)
  %441 = sext i32 %436 to i64, !dbg !977
  %442 = getelementptr [23 x double], ptr @tens, i64 0, i64 %441, !dbg !977
  %443 = load double, ptr %442, align 8, !dbg !977, !tbaa !948
  %444 = fmul double %440, %443, !dbg !977
    #dbg_value(double %444, !593, !DIExpression(), !644)
  br label %1221, !dbg !978

445:                                              ; preds = %422
  %446 = icmp samesign ugt i32 %402, -23, !dbg !979
  br i1 %446, label %447, label %453, !dbg !979

447:                                              ; preds = %445
  %448 = sub nsw i32 0, %402, !dbg !981
  %449 = zext nneg i32 %448 to i64, !dbg !981
  %450 = getelementptr [23 x double], ptr @tens, i64 0, i64 %449, !dbg !981
  %451 = load double, ptr %450, align 8, !dbg !981, !tbaa !948
  %452 = fdiv double %417, %451, !dbg !981
    #dbg_value(double %452, !593, !DIExpression(), !644)
  br label %1221, !dbg !983

453:                                              ; preds = %431, %445, %416, %408
  %454 = phi double [ %417, %431 ], [ %417, %445 ], [ %417, %416 ], [ %414, %408 ]
  %455 = sub i32 %321, %405, !dbg !984
  %456 = add i32 %402, %455, !dbg !985
    #dbg_value(i32 %456, !569, !DIExpression(), !644)
    #dbg_value(i32 0, !558, !DIExpression(), !644)
  %457 = icmp sgt i32 %456, 0, !dbg !986
  br i1 %457, label %458, label %521, !dbg !986

458:                                              ; preds = %453
  %459 = and i32 %456, 15, !dbg !987
    #dbg_value(i32 %459, !571, !DIExpression(), !644)
  %460 = icmp eq i32 %459, 0, !dbg !989
  br i1 %460, label %466, label %461, !dbg !989

461:                                              ; preds = %458
  %462 = zext nneg i32 %459 to i64, !dbg !990
  %463 = getelementptr [23 x double], ptr @tens, i64 0, i64 %462, !dbg !990
  %464 = load double, ptr %463, align 8, !dbg !990, !tbaa !948
  %465 = fmul double %454, %464, !dbg !991
    #dbg_value(double %465, !593, !DIExpression(), !644)
  br label %466, !dbg !992

466:                                              ; preds = %461, %458
  %467 = phi double [ %465, %461 ], [ %454, %458 ], !dbg !644
    #dbg_value(double %467, !593, !DIExpression(), !644)
  %468 = and i32 %456, 2147483632, !dbg !993
    #dbg_value(i32 %456, !569, !DIExpression(DW_OP_constu, 2147483632, DW_OP_and, DW_OP_stack_value), !644)
  %469 = icmp eq i32 %468, 0, !dbg !993
  br i1 %469, label %593, label %470, !dbg !993

470:                                              ; preds = %466
  %471 = icmp samesign ugt i32 %468, 308, !dbg !994
  br i1 %471, label %472, label %474, !dbg !994

472:                                              ; preds = %470, %496
    #dbg_value(ptr poison, !603, !DIExpression(), !644)
    #dbg_value(ptr poison, !602, !DIExpression(), !644)
    #dbg_value(ptr null, !601, !DIExpression(), !644)
    #dbg_value(ptr poison, !600, !DIExpression(), !644)
    #dbg_value(ptr poison, !598, !DIExpression(), !644)
    #dbg_value(double poison, !593, !DIExpression(), !644)
    #dbg_label(!617, !995)
  %473 = tail call ptr @rb_errno_ptr() #21, !dbg !996
  store i32 34, ptr %473, align 4, !dbg !997, !tbaa !202
    #dbg_value(double poison, !593, !DIExpression(DW_OP_constu, 4294967295, DW_OP_and, DW_OP_constu, 9218868437227405312, DW_OP_or, DW_OP_stack_value, DW_OP_LLVM_fragment, 32, 32), !644)
    #dbg_value(double 0x7FF0000000000000, !593, !DIExpression(DW_OP_LLVM_fragment, 0, 32), !644)
  br label %1221, !dbg !998

474:                                              ; preds = %470
    #dbg_value(i32 %456, !569, !DIExpression(DW_OP_constu, 4, DW_OP_shr, DW_OP_stack_value), !644)
    #dbg_value(i32 0, !572, !DIExpression(), !644)
    #dbg_value(double %467, !593, !DIExpression(), !644)
  %475 = icmp samesign ugt i32 %456, 31, !dbg !1000
  br i1 %475, label %476, label %496, !dbg !1003

476:                                              ; preds = %474
  %477 = lshr i32 %456, 4, !dbg !1004
    #dbg_value(i32 %477, !569, !DIExpression(), !644)
  br label %478, !dbg !1003

478:                                              ; preds = %476, %488
  %479 = phi i64 [ 0, %476 ], [ %490, %488 ]
  %480 = phi double [ %467, %476 ], [ %489, %488 ]
  %481 = phi i32 [ %477, %476 ], [ %491, %488 ]
    #dbg_value(double %480, !593, !DIExpression(), !644)
    #dbg_value(i64 %479, !572, !DIExpression(), !644)
    #dbg_value(i32 %481, !569, !DIExpression(), !644)
  %482 = and i32 %481, 1, !dbg !1005
  %483 = icmp eq i32 %482, 0, !dbg !1005
  br i1 %483, label %488, label %484, !dbg !1005

484:                                              ; preds = %478
  %485 = getelementptr [5 x double], ptr @bigtens, i64 0, i64 %479, !dbg !1007
  %486 = load double, ptr %485, align 8, !dbg !1007, !tbaa !948
  %487 = fmul double %480, %486, !dbg !1008
    #dbg_value(double %487, !593, !DIExpression(), !644)
  br label %488, !dbg !1009

488:                                              ; preds = %478, %484
  %489 = phi double [ %487, %484 ], [ %480, %478 ], !dbg !1010
    #dbg_value(double %489, !593, !DIExpression(), !644)
  %490 = add nuw nsw i64 %479, 1, !dbg !1011
    #dbg_value(i64 %490, !572, !DIExpression(), !644)
  %491 = lshr i32 %481, 1, !dbg !1012
    #dbg_value(i32 %491, !569, !DIExpression(), !644)
  %492 = icmp samesign ugt i32 %481, 3, !dbg !1000
  br i1 %492, label %478, label %493, !dbg !1003, !llvm.loop !1013

493:                                              ; preds = %488
  %494 = shl i64 %490, 32, !dbg !1015
  %495 = ashr exact i64 %494, 32, !dbg !1015
  br label %496, !dbg !1016

496:                                              ; preds = %493, %474
  %497 = phi i64 [ 0, %474 ], [ %495, %493 ], !dbg !1017
  %498 = phi double [ %467, %474 ], [ %489, %493 ], !dbg !1010
  %499 = bitcast double %498 to i64, !dbg !1016
  %500 = and i64 %499, -4294967296, !dbg !1016
  %501 = add i64 %500, -238690780250636288, !dbg !1016
  %502 = and i64 %499, 4294967295, !dbg !1016
  %503 = or disjoint i64 %501, %502, !dbg !1016
  %504 = bitcast i64 %503 to double, !dbg !1016
    #dbg_value(double %504, !593, !DIExpression(DW_OP_LLVM_fragment, 32, 32), !644)
  %505 = getelementptr [5 x double], ptr @bigtens, i64 0, i64 %497, !dbg !1015
  %506 = load double, ptr %505, align 8, !dbg !1015, !tbaa !948
  %507 = fmul double %506, %504, !dbg !1018
    #dbg_value(double %507, !593, !DIExpression(), !644)
  %508 = bitcast double %507 to i64, !dbg !1019
  %509 = lshr i64 %508, 32, !dbg !1019
  %510 = trunc nuw i64 %509 to i32, !dbg !1019
  %511 = and i32 %510, 2146435072, !dbg !1021
    #dbg_value(i32 %511, !597, !DIExpression(), !644)
  %512 = icmp samesign ugt i32 %511, 2090860544, !dbg !1022
  br i1 %512, label %472, label %513, !dbg !1022

513:                                              ; preds = %496
  %514 = icmp samesign ugt i32 %511, 2089811968, !dbg !1023
  br i1 %514, label %593, label %515, !dbg !1023

515:                                              ; preds = %513
  %516 = and i64 %508, -4294967296, !dbg !1025
  %517 = add i64 %516, 238690780250636288, !dbg !1025
  %518 = and i64 %508, 4294967295, !dbg !1025
  %519 = or disjoint i64 %517, %518, !dbg !1025
  %520 = bitcast i64 %519 to double, !dbg !1025
    #dbg_value(double %520, !593, !DIExpression(DW_OP_LLVM_fragment, 32, 32), !644)
  br label %593

521:                                              ; preds = %453
  %522 = icmp slt i32 %456, 0, !dbg !1026
  br i1 %522, label %523, label %593, !dbg !1026

523:                                              ; preds = %521
  %524 = sub i32 0, %456, !dbg !1027
    #dbg_value(i32 %524, !569, !DIExpression(), !644)
  %525 = and i32 %524, 15, !dbg !1028
    #dbg_value(i32 %525, !571, !DIExpression(), !644)
  %526 = icmp eq i32 %525, 0, !dbg !1030
  br i1 %526, label %532, label %527, !dbg !1030

527:                                              ; preds = %523
  %528 = zext nneg i32 %525 to i64, !dbg !1031
  %529 = getelementptr [23 x double], ptr @tens, i64 0, i64 %528, !dbg !1031
  %530 = load double, ptr %529, align 8, !dbg !1031, !tbaa !948
  %531 = fdiv double %454, %530, !dbg !1032
    #dbg_value(double %531, !593, !DIExpression(), !644)
  br label %532, !dbg !1033

532:                                              ; preds = %527, %523
  %533 = phi double [ %531, %527 ], [ %454, %523 ], !dbg !644
    #dbg_value(double %533, !593, !DIExpression(), !644)
  %534 = ashr i32 %524, 4, !dbg !1034
    #dbg_value(i32 %534, !569, !DIExpression(), !644)
  %535 = icmp ult i32 %524, 16, !dbg !1034
  br i1 %535, label %593, label %536, !dbg !1034

536:                                              ; preds = %532
  %537 = icmp sgt i32 %534, 31, !dbg !1035
  br i1 %537, label %591, label %538, !dbg !1035

538:                                              ; preds = %536
  %539 = and i32 %524, 256, !dbg !1037
  %540 = icmp eq i32 %539, 0, !dbg !1037
  %541 = select i1 %540, i32 0, i32 106, !dbg !1037
    #dbg_value(i32 %541, !558, !DIExpression(), !644)
    #dbg_value(i32 0, !572, !DIExpression(), !644)
    #dbg_value(double %533, !593, !DIExpression(), !644)
    #dbg_value(i32 %534, !569, !DIExpression(), !644)
  %542 = icmp sgt i32 %534, 0, !dbg !1039
  br i1 %542, label %543, label %558, !dbg !1042

543:                                              ; preds = %538, %553
  %544 = phi i64 [ %555, %553 ], [ 0, %538 ]
  %545 = phi double [ %554, %553 ], [ %533, %538 ]
  %546 = phi i32 [ %556, %553 ], [ %534, %538 ]
    #dbg_value(double %545, !593, !DIExpression(), !644)
    #dbg_value(i64 %544, !572, !DIExpression(), !644)
    #dbg_value(i32 %546, !569, !DIExpression(), !644)
  %547 = and i32 %546, 1, !dbg !1043
  %548 = icmp eq i32 %547, 0, !dbg !1043
  br i1 %548, label %553, label %549, !dbg !1043

549:                                              ; preds = %543
  %550 = getelementptr [5 x double], ptr @tinytens, i64 0, i64 %544, !dbg !1045
  %551 = load double, ptr %550, align 8, !dbg !1045, !tbaa !948
  %552 = fmul double %545, %551, !dbg !1046
    #dbg_value(double %552, !593, !DIExpression(), !644)
  br label %553, !dbg !1047

553:                                              ; preds = %543, %549
  %554 = phi double [ %552, %549 ], [ %545, %543 ], !dbg !1048
    #dbg_value(double %554, !593, !DIExpression(), !644)
  %555 = add nuw nsw i64 %544, 1, !dbg !1049
    #dbg_value(i64 %555, !572, !DIExpression(), !644)
  %556 = lshr i32 %546, 1, !dbg !1050
    #dbg_value(i32 %556, !569, !DIExpression(), !644)
  %557 = icmp samesign ult i32 %546, 2, !dbg !1039
  br i1 %557, label %558, label %543, !dbg !1042, !llvm.loop !1051

558:                                              ; preds = %553, %538
  %559 = phi double [ %533, %538 ], [ %554, %553 ], !dbg !1048
  br i1 %540, label %588, label %560, !dbg !1053

560:                                              ; preds = %558
  %561 = bitcast double %559 to i64, !dbg !1055
  %562 = lshr i64 %561, 52, !dbg !1056
  %563 = trunc nuw nsw i64 %562 to i32, !dbg !1056
  %564 = and i32 %563, 2047, !dbg !1056
  %565 = sub nsw i32 107, %564, !dbg !1057
    #dbg_value(i32 %565, !572, !DIExpression(), !644)
  %566 = icmp samesign ult i32 %564, 107, !dbg !1058
  br i1 %566, label %567, label %588, !dbg !1053

567:                                              ; preds = %560
  %568 = icmp samesign ult i32 %564, 76, !dbg !1059
  br i1 %568, label %569, label %580, !dbg !1059

569:                                              ; preds = %567
    #dbg_value(i64 %561, !593, !DIExpression(DW_OP_constu, 18446744069414584320, DW_OP_and, DW_OP_stack_value, DW_OP_LLVM_fragment, 0, 32), !644)
  %570 = icmp samesign ult i32 %564, 55, !dbg !1062
  br i1 %570, label %593, label %571, !dbg !1062

571:                                              ; preds = %569
    #dbg_value(i64 %561, !593, !DIExpression(DW_OP_constu, 18446744069414584320, DW_OP_and, DW_OP_stack_value, DW_OP_LLVM_fragment, 0, 32), !644)
  %572 = sub nuw nsw i32 75, %564, !dbg !1065
  %573 = shl nsw i32 -1, %572, !dbg !1066
  %574 = lshr i64 %561, 32, !dbg !1067
  %575 = trunc nuw i64 %574 to i32, !dbg !1067
  %576 = and i32 %573, %575, !dbg !1067
  %577 = zext i32 %576 to i64, !dbg !1067
  %578 = shl nuw i64 %577, 32, !dbg !1067
  %579 = bitcast i64 %578 to double, !dbg !1067
    #dbg_value(double %579, !593, !DIExpression(DW_OP_LLVM_fragment, 32, 32), !644)
  br label %588

580:                                              ; preds = %567
  %581 = shl nsw i32 -1, %565, !dbg !1068
  %582 = trunc i64 %561 to i32, !dbg !1069
  %583 = and i32 %581, %582, !dbg !1069
  %584 = zext i32 %583 to i64, !dbg !1069
  %585 = and i64 %561, -4294967296, !dbg !1069
  %586 = or disjoint i64 %585, %584, !dbg !1069
  %587 = bitcast i64 %586 to double, !dbg !1069
    #dbg_value(double %587, !593, !DIExpression(DW_OP_LLVM_fragment, 0, 32), !644)
  br label %588

588:                                              ; preds = %580, %571, %560, %558
  %589 = phi double [ %579, %571 ], [ %587, %580 ], [ %559, %560 ], [ %559, %558 ], !dbg !1048
    #dbg_value(double %589, !593, !DIExpression(), !644)
  %590 = fcmp une double %589, 0.000000e+00, !dbg !1070
  br i1 %590, label %593, label %591, !dbg !1071

591:                                              ; preds = %536, %588
    #dbg_value(ptr poison, !603, !DIExpression(), !644)
    #dbg_value(ptr poison, !602, !DIExpression(), !644)
    #dbg_value(ptr null, !601, !DIExpression(), !644)
    #dbg_value(ptr poison, !600, !DIExpression(), !644)
    #dbg_value(ptr poison, !598, !DIExpression(), !644)
    #dbg_label(!624, !1072)
    #dbg_value(double 0.000000e+00, !593, !DIExpression(), !644)
  %592 = tail call ptr @rb_errno_ptr() #21, !dbg !1073
  store i32 34, ptr %592, align 4, !dbg !1074, !tbaa !202
  br label %1221, !dbg !1075

593:                                              ; preds = %569, %513, %521, %588, %532, %466, %515
  %594 = phi i32 [ 0, %515 ], [ 0, %466 ], [ %541, %588 ], [ 0, %532 ], [ 0, %521 ], [ 0, %513 ], [ 106, %569 ], !dbg !644
  %595 = phi double [ %520, %515 ], [ %467, %466 ], [ %589, %588 ], [ %533, %532 ], [ %454, %521 ], [ 0x7FEFFFFFFFFFFFFF, %513 ], [ 0x370000000000000, %569 ], !dbg !644
    #dbg_value(double %595, !593, !DIExpression(), !644)
    #dbg_value(i32 %594, !558, !DIExpression(), !644)
    #dbg_value(ptr %325, !1077, !DIExpression(), !1090)
    #dbg_value(i32 %404, !1082, !DIExpression(), !1090)
    #dbg_value(i32 %321, !1083, !DIExpression(), !1090)
    #dbg_value(i32 %326, !1084, !DIExpression(), !1090)
  %596 = add i32 %321, 8, !dbg !1092
  %597 = sdiv i32 %596, 9, !dbg !1093
    #dbg_value(i32 %597, !1088, !DIExpression(), !1090)
    #dbg_value(i32 0, !1087, !DIExpression(), !1090)
    #dbg_value(i32 1, !1089, !DIExpression(), !1090)
  %598 = icmp sgt i32 %596, 17, !dbg !1094
  br i1 %598, label %599, label %605, !dbg !1097

599:                                              ; preds = %593, %599
  %600 = phi i32 [ %602, %599 ], [ 1, %593 ]
  %601 = phi i32 [ %603, %599 ], [ 0, %593 ]
    #dbg_value(i32 %600, !1089, !DIExpression(), !1090)
    #dbg_value(i32 %601, !1087, !DIExpression(), !1090)
  %602 = shl i32 %600, 1, !dbg !1098
    #dbg_value(i32 %602, !1089, !DIExpression(), !1090)
  %603 = add i32 %601, 1, !dbg !1099
    #dbg_value(i32 %603, !1087, !DIExpression(), !1090)
  %604 = icmp sgt i32 %597, %602, !dbg !1094
  br i1 %604, label %599, label %605, !dbg !1097, !llvm.loop !1100

605:                                              ; preds = %599, %593
  %606 = phi i32 [ 0, %593 ], [ %603, %599 ], !dbg !1102
    #dbg_value(i32 %606, !1103, !DIExpression(), !1110)
  %607 = shl nuw i32 1, %606, !dbg !1112
    #dbg_value(i32 %607, !1108, !DIExpression(), !1110)
  %608 = add i32 %607, -1, !dbg !1113
  %609 = zext nneg i32 %608 to i64, !dbg !1114
  %610 = shl nuw nsw i64 %609, 2, !dbg !1115
  %611 = add nuw nsw i64 %610, 32, !dbg !1116
  %612 = tail call ptr @malloc(i64 noundef %611) #25, !dbg !1117
    #dbg_value(ptr %612, !1109, !DIExpression(), !1110)
  %613 = icmp eq ptr %612, null, !dbg !1118
  br i1 %613, label %1221, label %614, !dbg !1120

614:                                              ; preds = %605
  %615 = getelementptr i8, ptr %612, i64 8, !dbg !1121
  store i32 %606, ptr %615, align 8, !dbg !1122, !tbaa !1123
  %616 = getelementptr i8, ptr %612, i64 12, !dbg !1126
  store i32 %607, ptr %616, align 4, !dbg !1127, !tbaa !1128
  %617 = getelementptr i8, ptr %612, i64 16, !dbg !1129
    #dbg_value(ptr %612, !1085, !DIExpression(), !1090)
  %618 = getelementptr i8, ptr %612, i64 24, !dbg !1130
  store i32 %326, ptr %618, align 8, !dbg !1131, !tbaa !202
  store <2 x i32> <i32 0, i32 1>, ptr %617, align 8, !dbg !1132, !tbaa !202
    #dbg_value(i32 9, !1086, !DIExpression(), !1090)
  %619 = icmp sgt i32 %404, 9, !dbg !1133
  br i1 %619, label %620, label %637, !dbg !1133

620:                                              ; preds = %614
  %621 = getelementptr i8, ptr %325, i64 9, !dbg !1135
    #dbg_value(ptr %621, !1077, !DIExpression(), !1090)
  br label %622, !dbg !1137

622:                                              ; preds = %631, %620
  %623 = phi ptr [ %621, %620 ], [ %632, %631 ], !dbg !1138
  %624 = phi ptr [ %612, %620 ], [ %629, %631 ], !dbg !1090
  %625 = phi i32 [ 9, %620 ], [ %633, %631 ], !dbg !1090
    #dbg_value(i32 %625, !1086, !DIExpression(), !1090)
    #dbg_value(ptr %624, !1085, !DIExpression(), !1090)
    #dbg_value(ptr %623, !1077, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !1090)
  %626 = load i8, ptr %623, align 1, !dbg !1139, !tbaa !176
  %627 = sext i8 %626 to i32, !dbg !1139
  %628 = add nsw i32 %627, -48, !dbg !1141
  %629 = tail call fastcc ptr @multadd(ptr noundef nonnull %624, i32 noundef 10, i32 noundef %628), !dbg !1142
    #dbg_value(ptr %629, !1085, !DIExpression(), !1090)
  %630 = icmp eq ptr %629, null, !dbg !1143
  br i1 %630, label %1221, label %631, !dbg !1145

631:                                              ; preds = %622
  %632 = getelementptr i8, ptr %623, i64 1, !dbg !1146
    #dbg_value(ptr %632, !1077, !DIExpression(), !1090)
  %633 = add nuw nsw i32 %625, 1, !dbg !1147
    #dbg_value(i32 %633, !1086, !DIExpression(), !1090)
  %634 = icmp eq i32 %633, %404, !dbg !1148
  br i1 %634, label %635, label %622, !dbg !1149, !llvm.loop !1150

635:                                              ; preds = %631
  %636 = getelementptr i8, ptr %623, i64 2, !dbg !1152
    #dbg_value(ptr %636, !1077, !DIExpression(), !1090)
  br label %639, !dbg !1153

637:                                              ; preds = %614
  %638 = getelementptr i8, ptr %325, i64 10, !dbg !1154
    #dbg_value(ptr %638, !1077, !DIExpression(), !1090)
  br label %639

639:                                              ; preds = %637, %635
  %640 = phi ptr [ %636, %635 ], [ %638, %637 ], !dbg !1155
  %641 = phi ptr [ %629, %635 ], [ %612, %637 ], !dbg !1090
  %642 = phi i32 [ %404, %635 ], [ 9, %637 ], !dbg !1090
    #dbg_value(i32 %642, !1086, !DIExpression(), !1090)
    #dbg_value(ptr %641, !1085, !DIExpression(), !1090)
    #dbg_value(ptr %640, !1077, !DIExpression(), !1090)
  %643 = icmp slt i32 %642, %321, !dbg !1156
  br i1 %643, label %644, label %657, !dbg !1159

644:                                              ; preds = %639, %653
  %645 = phi i32 [ %655, %653 ], [ %642, %639 ]
  %646 = phi ptr [ %651, %653 ], [ %641, %639 ]
  %647 = phi ptr [ %654, %653 ], [ %640, %639 ]
    #dbg_value(i32 %645, !1086, !DIExpression(), !1090)
    #dbg_value(ptr %646, !1085, !DIExpression(), !1090)
    #dbg_value(ptr %647, !1077, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !1090)
  %648 = load i8, ptr %647, align 1, !dbg !1160, !tbaa !176
  %649 = sext i8 %648 to i32, !dbg !1160
  %650 = add nsw i32 %649, -48, !dbg !1162
  %651 = tail call fastcc ptr @multadd(ptr noundef nonnull %646, i32 noundef 10, i32 noundef %650), !dbg !1163
    #dbg_value(ptr %651, !1085, !DIExpression(), !1090)
  %652 = icmp eq ptr %651, null, !dbg !1164
  br i1 %652, label %1221, label %653, !dbg !1166

653:                                              ; preds = %644
  %654 = getelementptr i8, ptr %647, i64 1, !dbg !1167
    #dbg_value(ptr %654, !1077, !DIExpression(), !1090)
  %655 = add nuw nsw i32 %645, 1, !dbg !1168
    #dbg_value(i32 %655, !1086, !DIExpression(), !1090)
    #dbg_value(ptr %651, !1085, !DIExpression(), !1090)
  %656 = icmp eq i32 %655, %321, !dbg !1156
  br i1 %656, label %657, label %644, !dbg !1159, !llvm.loop !1169

657:                                              ; preds = %653, %639
  %658 = phi ptr [ %641, %639 ], [ %651, %653 ], !dbg !1090
    #dbg_value(ptr %658, !601, !DIExpression(), !644)
  %659 = getelementptr i8, ptr %658, i64 8
    #dbg_value(ptr null, !603, !DIExpression(), !644)
    #dbg_value(ptr null, !602, !DIExpression(), !644)
    #dbg_value(ptr null, !598, !DIExpression(), !644)
    #dbg_value(double poison, !594, !DIExpression(), !644)
    #dbg_value(double %595, !593, !DIExpression(), !644)
  %660 = load i32, ptr %659, align 8, !dbg !1171, !tbaa !1123
  %661 = shl nuw i32 1, %660, !dbg !1172
  %662 = add i32 %661, -1, !dbg !1174
  %663 = zext nneg i32 %662 to i64, !dbg !1175
  %664 = shl nuw nsw i64 %663, 2, !dbg !1176
  %665 = add nuw nsw i64 %664, 32, !dbg !1177
  %666 = tail call ptr @malloc(i64 noundef %665) #25, !dbg !1178
  %667 = icmp eq ptr %666, null, !dbg !1179
  br i1 %667, label %1214, label %668, !dbg !1180

668:                                              ; preds = %657
  %669 = getelementptr i8, ptr %658, i64 20
  %670 = getelementptr i8, ptr %658, i64 16
  %671 = icmp sgt i32 %402, -1
  %672 = sub i32 0, %402
  %673 = select i1 %671, i32 0, i32 %672
  %674 = select i1 %671, i32 %402, i32 0
  %675 = add i32 %594, %674
  %676 = icmp sgt i32 %673, 0
  %677 = icmp sgt i32 %674, 0
  %678 = icmp ne i32 %594, 0
  %679 = icmp eq i32 %594, 0
  br label %680, !dbg !1180

680:                                              ; preds = %668, %1175
  %681 = phi ptr [ %666, %668 ], [ %1183, %1175 ]
  %682 = phi i32 [ %661, %668 ], [ %1178, %1175 ]
  %683 = phi i32 [ %660, %668 ], [ %1177, %1175 ]
  %684 = phi double [ %595, %668 ], [ %1176, %1175 ]
    #dbg_value(double %684, !593, !DIExpression(), !644)
  %685 = getelementptr i8, ptr %681, i64 8, !dbg !1181
  store i32 %683, ptr %685, align 8, !dbg !1182, !tbaa !1123
  %686 = getelementptr i8, ptr %681, i64 12, !dbg !1183
  store i32 %682, ptr %686, align 4, !dbg !1184, !tbaa !1128
  %687 = getelementptr i8, ptr %681, i64 16, !dbg !1185
  store <2 x i32> zeroinitializer, ptr %687, align 8, !dbg !1186, !tbaa !202
    #dbg_value(ptr %681, !600, !DIExpression(), !644)
  %688 = load i32, ptr %669, align 4, !dbg !1187, !tbaa !1188
  %689 = sext i32 %688 to i64, !dbg !1187
  %690 = shl nsw i64 %689, 2, !dbg !1187
  %691 = add nsw i64 %690, 8, !dbg !1187
    #dbg_value(ptr %681, !437, !DIExpression(DW_OP_plus_uconst, 16, DW_OP_stack_value), !1189)
    #dbg_value(ptr %658, !443, !DIExpression(DW_OP_plus_uconst, 16, DW_OP_stack_value), !1189)
    #dbg_value(i64 %691, !444, !DIExpression(), !1189)
  %692 = icmp eq i64 %691, 0, !dbg !1191
  br i1 %692, label %694, label %693, !dbg !1191

693:                                              ; preds = %680
    #dbg_value(ptr %670, !443, !DIExpression(), !1189)
    #dbg_value(ptr %687, !437, !DIExpression(), !1189)
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %687, ptr noundef readonly align 1 %670, i64 noundef %691, i1 noundef false) #21, !dbg !1192
  br label %694, !dbg !1193

694:                                              ; preds = %680, %693
  %695 = call fastcc ptr @d2b(double noundef %684, ptr noundef %3, ptr noundef %4), !dbg !1194
    #dbg_value(ptr %695, !598, !DIExpression(), !644)
  %696 = icmp eq ptr %695, null, !dbg !1195
  br i1 %696, label %1204, label %697, !dbg !1197

697:                                              ; preds = %694
    #dbg_value(i32 1, !1198, !DIExpression(), !1202)
    #dbg_value(i32 1, !1103, !DIExpression(), !1204)
    #dbg_value(i32 2, !1108, !DIExpression(), !1204)
  %698 = tail call dereferenceable_or_null(36) ptr @malloc(i64 noundef 36) #25, !dbg !1206
    #dbg_value(ptr %698, !1109, !DIExpression(), !1204)
  %699 = icmp eq ptr %698, null, !dbg !1207
  br i1 %699, label %1198, label %700, !dbg !1208

700:                                              ; preds = %697
  %701 = getelementptr i8, ptr %698, i64 8, !dbg !1209
    #dbg_value(ptr %698, !1201, !DIExpression(), !1202)
  %702 = getelementptr i8, ptr %698, i64 24, !dbg !1210
  store i32 1, ptr %702, align 8, !dbg !1211, !tbaa !202
  store <4 x i32> <i32 1, i32 2, i32 0, i32 1>, ptr %701, align 8, !dbg !1212, !tbaa !202
    #dbg_value(ptr %698, !602, !DIExpression(), !644)
    #dbg_value(i32 %674, !563, !DIExpression(), !644)
    #dbg_value(i32 %674, !562, !DIExpression(), !644)
    #dbg_value(i32 %673, !560, !DIExpression(), !644)
    #dbg_value(i32 %673, !559, !DIExpression(), !644)
  %703 = load i32, ptr %3, align 4, !dbg !1213, !tbaa !202
  %704 = icmp sgt i32 %703, -1, !dbg !1215
  %705 = select i1 %704, i32 %703, i32 0, !dbg !1215
  %706 = add nuw i32 %705, %673, !dbg !1215
  %707 = select i1 %704, i32 0, i32 %703, !dbg !1215
    #dbg_value(i32 poison, !562, !DIExpression(), !644)
    #dbg_value(i32 %706, !559, !DIExpression(), !644)
    #dbg_value(i32 %706, !565, !DIExpression(), !644)
  %708 = sub i32 %703, %594, !dbg !1216
    #dbg_value(i32 %708, !572, !DIExpression(), !644)
  %709 = load i32, ptr %4, align 4, !dbg !1217, !tbaa !202
  %710 = add i32 %709, -1, !dbg !1218
  %711 = add i32 %710, %708, !dbg !1219
    #dbg_value(i32 %711, !571, !DIExpression(), !644)
  %712 = icmp slt i32 %711, -1022, !dbg !1220
  %713 = add i32 %708, 1075, !dbg !1220
  %714 = sub i32 54, %709, !dbg !1220
  %715 = select i1 %712, i32 %713, i32 %714, !dbg !1220
    #dbg_value(i32 %715, !572, !DIExpression(), !644)
  %716 = add i32 %715, %706, !dbg !1222
    #dbg_value(i32 %716, !559, !DIExpression(), !644)
  %717 = sub i32 %675, %707, !dbg !1223
  %718 = add i32 %717, %715, !dbg !1224
    #dbg_value(i32 %718, !562, !DIExpression(), !644)
  %719 = tail call i32 @llvm.smin.i32(i32 %716, i32 %718), !dbg !1225
    #dbg_value(i32 %719, !571, !DIExpression(), !644)
  %720 = tail call i32 @llvm.smin.i32(i32 %719, i32 %706), !dbg !1226
    #dbg_value(i32 %720, !571, !DIExpression(), !644)
  %721 = tail call i32 @llvm.smax.i32(i32 %720, i32 0), !dbg !1228
  %722 = sub i32 %716, %721, !dbg !1228
  %723 = sub i32 %718, %721, !dbg !1228
  %724 = sub i32 %706, %721, !dbg !1228
    #dbg_value(i32 %724, !565, !DIExpression(), !644)
    #dbg_value(i32 %723, !562, !DIExpression(), !644)
    #dbg_value(i32 %722, !559, !DIExpression(), !644)
  br i1 %676, label %725, label %731, !dbg !1230

725:                                              ; preds = %700
  %726 = tail call fastcc ptr @pow5mult(ptr noundef nonnull %698, i32 noundef %673), !dbg !1232
    #dbg_value(ptr %726, !602, !DIExpression(), !644)
  %727 = icmp eq ptr %726, null, !dbg !1234
  br i1 %727, label %1198, label %728, !dbg !1236

728:                                              ; preds = %725
  %729 = tail call fastcc ptr @mult(ptr noundef nonnull %726, ptr noundef nonnull %695), !dbg !1237
    #dbg_value(ptr %729, !599, !DIExpression(), !644)
    #dbg_value(ptr poison, !1238, !DIExpression(), !1245)
    #dbg_value(ptr %695, !1244, !DIExpression(), !1245)
    #dbg_value(ptr null, !598, !DIExpression(), !644)
  tail call void @free(ptr noundef nonnull %695), !dbg !1247
    #dbg_value(ptr %729, !598, !DIExpression(), !644)
  %730 = icmp eq ptr %729, null, !dbg !1249
  br i1 %730, label %1204, label %731, !dbg !1251

731:                                              ; preds = %728, %700
  %732 = phi ptr [ %729, %728 ], [ %695, %700 ], !dbg !1252
  %733 = phi ptr [ %726, %728 ], [ %698, %700 ], !dbg !1252
    #dbg_value(ptr %733, !602, !DIExpression(), !644)
    #dbg_value(ptr %732, !598, !DIExpression(), !644)
  %734 = icmp sgt i32 %722, 0, !dbg !1253
  br i1 %734, label %735, label %738, !dbg !1253

735:                                              ; preds = %731
  %736 = tail call fastcc ptr @lshift(ptr noundef nonnull %732, i32 noundef %722), !dbg !1255
    #dbg_value(ptr %736, !598, !DIExpression(), !644)
  %737 = icmp eq ptr %736, null, !dbg !1257
  br i1 %737, label %1204, label %738, !dbg !1259

738:                                              ; preds = %735, %731
  %739 = phi ptr [ %736, %735 ], [ %732, %731 ], !dbg !1252
    #dbg_value(ptr %739, !598, !DIExpression(), !644)
  br i1 %677, label %740, label %743, !dbg !1260

740:                                              ; preds = %738
  %741 = tail call fastcc ptr @pow5mult(ptr noundef nonnull %681, i32 noundef %674), !dbg !1262
    #dbg_value(ptr %741, !600, !DIExpression(), !644)
  %742 = icmp eq ptr %741, null, !dbg !1264
  br i1 %742, label %1193, label %743, !dbg !1266

743:                                              ; preds = %740, %738
  %744 = phi ptr [ %741, %740 ], [ %681, %738 ], !dbg !1252
    #dbg_value(ptr %744, !600, !DIExpression(), !644)
  %745 = icmp sgt i32 %723, 0, !dbg !1267
  br i1 %745, label %746, label %749, !dbg !1267

746:                                              ; preds = %743
  %747 = tail call fastcc ptr @lshift(ptr noundef nonnull %744, i32 noundef %723), !dbg !1269
    #dbg_value(ptr %747, !600, !DIExpression(), !644)
  %748 = icmp eq ptr %747, null, !dbg !1271
  br i1 %748, label %1193, label %749, !dbg !1273

749:                                              ; preds = %746, %743
  %750 = phi ptr [ %747, %746 ], [ %744, %743 ], !dbg !1252
    #dbg_value(ptr %750, !600, !DIExpression(), !644)
  %751 = icmp sgt i32 %724, 0, !dbg !1274
  br i1 %751, label %752, label %755, !dbg !1274

752:                                              ; preds = %749
  %753 = tail call fastcc ptr @lshift(ptr noundef nonnull %733, i32 noundef %724), !dbg !1276
    #dbg_value(ptr %753, !602, !DIExpression(), !644)
  %754 = icmp eq ptr %753, null, !dbg !1278
  br i1 %754, label %1198, label %755, !dbg !1280

755:                                              ; preds = %752, %749
  %756 = phi ptr [ %753, %752 ], [ %733, %749 ], !dbg !1252
    #dbg_value(ptr %756, !602, !DIExpression(), !644)
  %757 = tail call fastcc ptr @diff(ptr noundef nonnull %739, ptr noundef nonnull %750), !dbg !1281
    #dbg_value(ptr %757, !603, !DIExpression(), !644)
  %758 = icmp eq ptr %757, null, !dbg !1282
  br i1 %758, label %1198, label %759, !dbg !1284

759:                                              ; preds = %755
  %760 = getelementptr i8, ptr %757, i64 16, !dbg !1285
  %761 = load i32, ptr %760, align 8, !dbg !1285, !tbaa !1286
    #dbg_value(i32 %761, !567, !DIExpression(), !644)
  store i32 0, ptr %760, align 8, !dbg !1287, !tbaa !1286
    #dbg_value(ptr %757, !1288, !DIExpression(), !1301)
    #dbg_value(ptr %756, !1293, !DIExpression(), !1301)
  %762 = getelementptr i8, ptr %757, i64 20, !dbg !1303
  %763 = load i32, ptr %762, align 4, !dbg !1303, !tbaa !1188
    #dbg_value(i32 %763, !1299, !DIExpression(), !1301)
  %764 = getelementptr i8, ptr %756, i64 20, !dbg !1304
  %765 = load i32, ptr %764, align 4, !dbg !1304, !tbaa !1188
    #dbg_value(i32 %765, !1300, !DIExpression(), !1301)
  %766 = sub i32 %763, %765, !dbg !1305
    #dbg_value(i32 %766, !1299, !DIExpression(), !1301)
  %767 = icmp eq i32 %763, %765, !dbg !1305
  br i1 %767, label %768, label %786, !dbg !1305

768:                                              ; preds = %759
  %769 = getelementptr i8, ptr %757, i64 24, !dbg !1307
    #dbg_value(ptr %769, !1296, !DIExpression(), !1301)
  %770 = sext i32 %763 to i64, !dbg !1308
  %771 = getelementptr i32, ptr %769, i64 %770, !dbg !1308
    #dbg_value(ptr %771, !1294, !DIExpression(), !1301)
  %772 = getelementptr i8, ptr %756, i64 24, !dbg !1309
    #dbg_value(ptr %772, !1298, !DIExpression(), !1301)
  %773 = getelementptr i32, ptr %772, i64 %770, !dbg !1310
    #dbg_value(ptr %773, !1297, !DIExpression(), !1301)
  br label %774, !dbg !1311

774:                                              ; preds = %784, %768
  %775 = phi ptr [ %773, %768 ], [ %779, %784 ], !dbg !1301
  %776 = phi ptr [ %771, %768 ], [ %777, %784 ], !dbg !1301
    #dbg_value(ptr %776, !1294, !DIExpression(), !1301)
    #dbg_value(ptr %775, !1297, !DIExpression(), !1301)
  %777 = getelementptr i8, ptr %776, i64 -4, !dbg !1312
    #dbg_value(ptr %777, !1294, !DIExpression(), !1301)
  %778 = load i32, ptr %777, align 4, !dbg !1317, !tbaa !202
  %779 = getelementptr i8, ptr %775, i64 -4, !dbg !1318
    #dbg_value(ptr %779, !1297, !DIExpression(), !1301)
  %780 = load i32, ptr %779, align 4, !dbg !1319, !tbaa !202
  %781 = icmp eq i32 %778, %780, !dbg !1320
  br i1 %781, label %784, label %782, !dbg !1320

782:                                              ; preds = %774
  %783 = icmp ult i32 %778, %780, !dbg !1321
  br i1 %783, label %790, label %898, !dbg !1322

784:                                              ; preds = %774
  %785 = icmp ugt ptr %777, %769, !dbg !1323
  br i1 %785, label %774, label %840, !dbg !1323

786:                                              ; preds = %759
    #dbg_value(i32 %766, !571, !DIExpression(), !644)
  %787 = icmp slt i32 %766, 0, !dbg !1325
  br i1 %787, label %790, label %788, !dbg !1325

788:                                              ; preds = %786
  %789 = sext i32 %763 to i64, !dbg !1327
  br label %898, !dbg !1325

790:                                              ; preds = %782, %786
  %791 = getelementptr i8, ptr %756, i64 20
  %792 = icmp ne i32 %761, 0, !dbg !1356
  %793 = bitcast double %684 to i64
  %794 = and i64 %793, 4294967295
  %795 = icmp ne i64 %794, 0
  %796 = select i1 %792, i1 true, i1 %795, !dbg !1359
  br i1 %796, label %1185, label %797, !dbg !1359

797:                                              ; preds = %790
  %798 = lshr exact i64 %793, 32, !dbg !1360
  %799 = trunc nuw i64 %798 to i32, !dbg !1360
  %800 = and i32 %799, 1048575, !dbg !1361
  %801 = icmp ne i32 %800, 0, !dbg !1361
  %802 = and i32 %799, 2146435072
  %803 = icmp samesign ult i32 %802, 112197633
  %804 = select i1 %801, i1 true, i1 %803, !dbg !1362
  br i1 %804, label %1185, label %805, !dbg !1362

805:                                              ; preds = %797
  %806 = getelementptr i8, ptr %757, i64 24, !dbg !1363
  %807 = load i32, ptr %806, align 8, !dbg !1365, !tbaa !202
  %808 = icmp eq i32 %807, 0, !dbg !1365
  %809 = icmp slt i32 %763, 2
  %810 = and i1 %809, %808, !dbg !1366
  br i1 %810, label %1185, label %811, !dbg !1366

811:                                              ; preds = %805
  %812 = tail call fastcc ptr @lshift(ptr noundef nonnull %757, i32 noundef 1), !dbg !1367
    #dbg_value(ptr %812, !603, !DIExpression(), !644)
  %813 = icmp eq ptr %812, null, !dbg !1368
  br i1 %813, label %1198, label %814, !dbg !1370

814:                                              ; preds = %811
    #dbg_value(ptr %812, !1288, !DIExpression(), !1371)
    #dbg_value(ptr %756, !1293, !DIExpression(), !1371)
  %815 = getelementptr i8, ptr %812, i64 20, !dbg !1374
  %816 = load i32, ptr %815, align 4, !dbg !1374, !tbaa !1188
    #dbg_value(i32 %816, !1299, !DIExpression(), !1371)
  %817 = load i32, ptr %791, align 4, !dbg !1375, !tbaa !1188
    #dbg_value(i32 %817, !1300, !DIExpression(), !1371)
    #dbg_value(!DIArgList(i32 %816, i32 %817), !1299, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_arg, 1, DW_OP_minus, DW_OP_stack_value), !1371)
  %818 = icmp eq i32 %816, %817, !dbg !1376
  br i1 %818, label %819, label %837, !dbg !1376

819:                                              ; preds = %814
  %820 = getelementptr i8, ptr %812, i64 24, !dbg !1377
    #dbg_value(ptr %820, !1296, !DIExpression(), !1371)
  %821 = sext i32 %816 to i64, !dbg !1378
  %822 = getelementptr i32, ptr %820, i64 %821, !dbg !1378
    #dbg_value(ptr %822, !1294, !DIExpression(), !1371)
  %823 = getelementptr i8, ptr %756, i64 24, !dbg !1379
    #dbg_value(ptr %823, !1298, !DIExpression(), !1371)
  %824 = getelementptr i32, ptr %823, i64 %821, !dbg !1380
    #dbg_value(ptr %824, !1297, !DIExpression(), !1371)
  br label %825, !dbg !1381

825:                                              ; preds = %835, %819
  %826 = phi ptr [ %824, %819 ], [ %830, %835 ], !dbg !1371
  %827 = phi ptr [ %822, %819 ], [ %828, %835 ], !dbg !1371
    #dbg_value(ptr %827, !1294, !DIExpression(), !1371)
    #dbg_value(ptr %826, !1297, !DIExpression(), !1371)
  %828 = getelementptr i8, ptr %827, i64 -4, !dbg !1382
    #dbg_value(ptr %828, !1294, !DIExpression(), !1371)
  %829 = load i32, ptr %828, align 4, !dbg !1383, !tbaa !202
  %830 = getelementptr i8, ptr %826, i64 -4, !dbg !1384
    #dbg_value(ptr %830, !1297, !DIExpression(), !1371)
  %831 = load i32, ptr %830, align 4, !dbg !1385, !tbaa !202
  %832 = icmp eq i32 %829, %831, !dbg !1386
  br i1 %832, label %835, label %833, !dbg !1386

833:                                              ; preds = %825
  %834 = icmp ult i32 %829, %831, !dbg !1387
  br i1 %834, label %1185, label %867, !dbg !1388

835:                                              ; preds = %825
  %836 = icmp ugt ptr %828, %820, !dbg !1389
  br i1 %836, label %825, label %1185, !dbg !1389

837:                                              ; preds = %814
  %838 = sub i32 %816, %817, !dbg !1376
    #dbg_value(i32 %838, !1299, !DIExpression(), !1371)
  %839 = icmp sgt i32 %838, 0, !dbg !1390
  br i1 %839, label %867, label %1185, !dbg !1390

840:                                              ; preds = %784
    #dbg_value(i32 0, !571, !DIExpression(), !644)
  %841 = icmp eq i32 %761, 0, !dbg !1391
  %842 = bitcast double %684 to i64, !dbg !1392
  br i1 %841, label %864, label %843, !dbg !1391

843:                                              ; preds = %840
  %844 = lshr i64 %842, 32, !dbg !1393
  %845 = trunc nuw i64 %844 to i32, !dbg !1393
  %846 = and i32 %845, 1048575, !dbg !1396
  %847 = icmp eq i32 %846, 1048575, !dbg !1397
  br i1 %847, label %848, label %881, !dbg !1398

848:                                              ; preds = %843
  %849 = trunc i64 %842 to i32, !dbg !1399
  br i1 %679, label %857, label %850, !dbg !1400

850:                                              ; preds = %848
  %851 = and i32 %845, 2146435072, !dbg !1401
    #dbg_value(i32 %851, !596, !DIExpression(), !644)
  %852 = icmp samesign ult i32 %851, 111149057, !dbg !1402
  br i1 %852, label %853, label %857, !dbg !1403

853:                                              ; preds = %850
  %854 = lshr exact i32 %851, 20, !dbg !1404
  %855 = sub nuw nsw i32 107, %854, !dbg !1405
  %856 = shl nsw i32 -1, %855, !dbg !1406
  br label %857, !dbg !1403

857:                                              ; preds = %848, %850, %853
  %858 = phi i32 [ %856, %853 ], [ -1, %850 ], [ -1, %848 ], !dbg !1403
  %859 = icmp eq i32 %858, %849, !dbg !1407
  br i1 %859, label %860, label %881, !dbg !1398

860:                                              ; preds = %857
  %861 = and i64 %842, 9218868437227405312, !dbg !1408
  %862 = add nuw i64 %861, 4503599627370496, !dbg !1408
    #dbg_value(!DIArgList(i64 %842, i64 %862), !593, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_constu, 4294967295, DW_OP_and, DW_OP_LLVM_arg, 1, DW_OP_or, DW_OP_stack_value, DW_OP_LLVM_fragment, 32, 32), !644)
  %863 = bitcast i64 %862 to double, !dbg !1410
    #dbg_value(double %863, !593, !DIExpression(DW_OP_LLVM_fragment, 0, 32), !644)
    #dbg_value(i32 0, !567, !DIExpression(), !644)
  br label %1185, !dbg !1411

864:                                              ; preds = %840
  %865 = and i64 %842, 4503599627370495, !dbg !1412
  %866 = icmp eq i64 %865, 0, !dbg !1412
  br i1 %866, label %867, label %884, !dbg !1412

867:                                              ; preds = %833, %864, %837
  %868 = phi ptr [ %812, %837 ], [ %757, %864 ], [ %812, %833 ], !dbg !1252
    #dbg_value(ptr %868, !603, !DIExpression(), !644)
    #dbg_label(!631, !1413)
  %869 = bitcast double %684 to i64, !dbg !1414
  br i1 %679, label %877, label %870, !dbg !1415

870:                                              ; preds = %867
  %871 = lshr i64 %869, 32, !dbg !1417
  %872 = trunc nuw i64 %871 to i32, !dbg !1417
  %873 = and i32 %872, 2146435072, !dbg !1419
    #dbg_value(i32 %873, !595, !DIExpression(), !644)
  %874 = icmp samesign ult i32 %873, 112197633, !dbg !1420
  br i1 %874, label %875, label %877, !dbg !1420

875:                                              ; preds = %870
  %876 = icmp samesign ugt i32 %873, 57671680, !dbg !1422
  br i1 %876, label %1188, label %1194, !dbg !1422

877:                                              ; preds = %867, %870
  %878 = and i64 %869, 9218868437227405312, !dbg !1425
    #dbg_value(i64 %869, !595, !DIExpression(DW_OP_constu, 32, DW_OP_shr, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_constu, 2146435072, DW_OP_and, DW_OP_constu, 1048576, DW_OP_minus, DW_OP_stack_value), !644)
    #dbg_value(!DIArgList(i64 %869, i64 %878), !593, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_constu, 4294967295, DW_OP_and, DW_OP_LLVM_arg, 1, DW_OP_constu, 4294967296, DW_OP_minus, DW_OP_or, DW_OP_stack_value, DW_OP_LLVM_fragment, 32, 32), !644)
  %879 = add nsw i64 %878, -1, !dbg !1426
  %880 = bitcast i64 %879 to double, !dbg !1426
    #dbg_value(double %880, !593, !DIExpression(DW_OP_LLVM_fragment, 0, 32), !644)
  br label %1185, !dbg !1427

881:                                              ; preds = %843, %857
  %882 = and i64 %842, 1, !dbg !1428
  %883 = icmp eq i64 %882, 0, !dbg !1428
  br i1 %883, label %1185, label %887, !dbg !1430

884:                                              ; preds = %864
  %885 = and i64 %842, 1, !dbg !1428
  %886 = icmp eq i64 %885, 0, !dbg !1428
  br i1 %886, label %1185, label %892, !dbg !1430

887:                                              ; preds = %881
    #dbg_value(double %684, !1431, !DIExpression(), !1439)
    #dbg_value(double %684, !1437, !DIExpression(), !1439)
  %888 = and i64 %842, 9218868437227405312, !dbg !1442
    #dbg_value(i64 %888, !1436, !DIExpression(DW_OP_plus_uconst, 4240441344, DW_OP_stack_value), !1439)
  %889 = add nsw i64 %888, -234187180623265792, !dbg !1443
  %890 = bitcast i64 %889 to double, !dbg !1443
    #dbg_value(double %890, !1438, !DIExpression(DW_OP_LLVM_fragment, 32, 32), !1439)
    #dbg_value(double %890, !1438, !DIExpression(DW_OP_LLVM_fragment, 0, 32), !1439)
  %891 = fadd double %684, %890, !dbg !1444
    #dbg_value(double %891, !593, !DIExpression(), !644)
  br label %1185, !dbg !1445

892:                                              ; preds = %884
    #dbg_value(double %684, !1431, !DIExpression(), !1446)
    #dbg_value(double %684, !1437, !DIExpression(), !1446)
  %893 = and i64 %842, 9218868437227405312, !dbg !1449
    #dbg_value(i64 %893, !1436, !DIExpression(DW_OP_plus_uconst, 4240441344, DW_OP_stack_value), !1446)
  %894 = add nsw i64 %893, -234187180623265792, !dbg !1450
  %895 = bitcast i64 %894 to double, !dbg !1450
    #dbg_value(double %895, !1438, !DIExpression(DW_OP_LLVM_fragment, 32, 32), !1446)
    #dbg_value(double %895, !1438, !DIExpression(DW_OP_LLVM_fragment, 0, 32), !1446)
  %896 = fsub double %684, %895, !dbg !1451
    #dbg_value(double %896, !593, !DIExpression(), !644)
  %897 = fcmp une double %896, 0.000000e+00, !dbg !1452
  br i1 %897, label %1185, label %1194, !dbg !1454

898:                                              ; preds = %788, %782
  %899 = phi i64 [ %789, %788 ], [ %770, %782 ], !dbg !1327
    #dbg_value(ptr %757, !1347, !DIExpression(), !1455)
    #dbg_value(ptr %756, !1348, !DIExpression(), !1455)
    #dbg_value(ptr %757, !1332, !DIExpression(), !1456)
    #dbg_value(ptr poison, !1333, !DIExpression(), !1456)
  %900 = getelementptr i8, ptr %757, i64 24, !dbg !1457
    #dbg_value(ptr %900, !1335, !DIExpression(), !1456)
  %901 = getelementptr i32, ptr %900, i64 %899, !dbg !1327
    #dbg_value(ptr %901, !1334, !DIExpression(), !1456)
  %902 = getelementptr i8, ptr %901, i64 -4, !dbg !1458
    #dbg_value(ptr %902, !1334, !DIExpression(), !1456)
  %903 = load i32, ptr %902, align 4, !dbg !1459, !tbaa !202
    #dbg_value(i32 %903, !1337, !DIExpression(), !1456)
    #dbg_value(i32 %903, !1460, !DIExpression(), !1466)
    #dbg_value(i32 0, !1465, !DIExpression(), !1466)
  %904 = icmp ult i32 %903, 65536, !dbg !1468
  %905 = shl nuw i32 %903, 16
  %906 = select i1 %904, i32 %905, i32 %903, !dbg !1470
  %907 = select i1 %904, i32 16, i32 0, !dbg !1470
    #dbg_value(i32 %907, !1465, !DIExpression(), !1466)
    #dbg_value(i32 %906, !1460, !DIExpression(), !1466)
  %908 = icmp ult i32 %906, 16777216, !dbg !1471
  %909 = or disjoint i32 %907, 8, !dbg !1473
  %910 = shl nuw i32 %906, 8, !dbg !1473
  %911 = select i1 %908, i32 %910, i32 %906, !dbg !1473
  %912 = select i1 %908, i32 %909, i32 %907, !dbg !1473
    #dbg_value(i32 %912, !1465, !DIExpression(), !1466)
    #dbg_value(i32 %911, !1460, !DIExpression(), !1466)
  %913 = icmp ult i32 %911, 268435456, !dbg !1474
  %914 = or disjoint i32 %912, 4, !dbg !1476
  %915 = shl nuw i32 %911, 4, !dbg !1476
  %916 = select i1 %913, i32 %915, i32 %911, !dbg !1476
  %917 = select i1 %913, i32 %914, i32 %912, !dbg !1476
    #dbg_value(i32 %917, !1465, !DIExpression(), !1466)
    #dbg_value(i32 %916, !1460, !DIExpression(), !1466)
  %918 = icmp ult i32 %916, 1073741824, !dbg !1477
  %919 = or disjoint i32 %917, 2, !dbg !1479
  %920 = shl nuw i32 %916, 2, !dbg !1479
  %921 = select i1 %918, i32 %920, i32 %916, !dbg !1479
  %922 = select i1 %918, i32 %919, i32 %917, !dbg !1479
    #dbg_value(i32 %922, !1465, !DIExpression(), !1466)
    #dbg_value(i32 %921, !1460, !DIExpression(), !1466)
  %923 = add nuw nsw i32 %922, 1, !dbg !1480
  %924 = icmp ult i32 %921, 1073741824, !dbg !1480
  %925 = select i1 %924, i32 32, i32 %923, !dbg !1480
  %926 = icmp slt i32 %921, 0, !dbg !1480
  %927 = select i1 %926, i32 %922, i32 %925, !dbg !1480
    #dbg_value(i32 %927, !1339, !DIExpression(), !1456)
    #dbg_value(!DIArgList(i32 32, i32 %927), !1352, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_arg, 1, DW_OP_minus, DW_OP_stack_value), !1455)
  %928 = icmp samesign ult i32 %927, 11, !dbg !1482
  br i1 %928, label %929, label %942, !dbg !1482

929:                                              ; preds = %898
  %930 = sub nuw nsw i32 11, %927, !dbg !1484
  %931 = lshr i32 %903, %930, !dbg !1486
    #dbg_value(i32 %931, !1340, !DIExpression(DW_OP_constu, 1072693248, DW_OP_or, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_constu, 32, DW_OP_shl, DW_OP_stack_value, DW_OP_LLVM_fragment, 32, 32), !1456)
  %932 = icmp ugt ptr %902, %900, !dbg !1487
  br i1 %932, label %933, label %936, !dbg !1488

933:                                              ; preds = %929
  %934 = getelementptr i8, ptr %901, i64 -8, !dbg !1489
    #dbg_value(ptr %934, !1334, !DIExpression(), !1456)
  %935 = load i32, ptr %934, align 4, !dbg !1490, !tbaa !202
  br label %936, !dbg !1488

936:                                              ; preds = %933, %929
  %937 = phi i32 [ %935, %933 ], [ 0, %929 ], !dbg !1488
    #dbg_value(i32 %937, !1336, !DIExpression(), !1456)
  %938 = add nuw nsw i32 %927, 21, !dbg !1491
  %939 = shl i32 %903, %938, !dbg !1492
  %940 = lshr i32 %937, %930, !dbg !1493
  %941 = or i32 %940, %939, !dbg !1494
    #dbg_value(!DIArgList(i32 %968, i32 %967), !1340, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_constu, 1072693248, DW_OP_or, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_constu, 32, DW_OP_shl, DW_OP_LLVM_arg, 1, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_or, DW_OP_stack_value, DW_OP_LLVM_fragment, 0, 32), !1456)
  br label %966, !dbg !1495

942:                                              ; preds = %898
  %943 = icmp ugt ptr %902, %900, !dbg !1496
  br i1 %943, label %944, label %947, !dbg !1497

944:                                              ; preds = %942
  %945 = getelementptr i8, ptr %901, i64 -8, !dbg !1498
    #dbg_value(ptr %945, !1334, !DIExpression(), !1456)
  %946 = load i32, ptr %945, align 4, !dbg !1499, !tbaa !202
  br label %947, !dbg !1497

947:                                              ; preds = %944, %942
  %948 = phi ptr [ %945, %944 ], [ %902, %942 ], !dbg !1456
  %949 = phi i32 [ %946, %944 ], [ 0, %942 ], !dbg !1497
    #dbg_value(ptr %948, !1334, !DIExpression(), !1456)
    #dbg_value(i32 %949, !1338, !DIExpression(), !1456)
  %950 = add nsw i32 %927, -11, !dbg !1500
    #dbg_value(i32 %950, !1339, !DIExpression(), !1456)
  %951 = icmp eq i32 %950, 0, !dbg !1500
  br i1 %951, label %966, label %952, !dbg !1500

952:                                              ; preds = %947
  %953 = shl i32 %903, %950, !dbg !1502
  %954 = sub nuw nsw i32 43, %927, !dbg !1504
  %955 = lshr i32 %949, %954, !dbg !1505
  %956 = or i32 %955, %953, !dbg !1506
    #dbg_value(i32 %956, !1340, !DIExpression(DW_OP_constu, 1072693248, DW_OP_or, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_constu, 32, DW_OP_shl, DW_OP_stack_value, DW_OP_LLVM_fragment, 32, 32), !1456)
  %957 = icmp ugt ptr %948, %900, !dbg !1507
  br i1 %957, label %958, label %961, !dbg !1508

958:                                              ; preds = %952
  %959 = getelementptr i8, ptr %948, i64 -4, !dbg !1509
    #dbg_value(ptr %959, !1334, !DIExpression(), !1456)
  %960 = load i32, ptr %959, align 4, !dbg !1510, !tbaa !202
  br label %961, !dbg !1508

961:                                              ; preds = %958, %952
  %962 = phi i32 [ %960, %958 ], [ 0, %952 ], !dbg !1508
    #dbg_value(i32 %962, !1337, !DIExpression(), !1456)
  %963 = shl i32 %949, %950, !dbg !1511
  %964 = lshr i32 %962, %954, !dbg !1512
  %965 = or i32 %964, %963, !dbg !1513
    #dbg_value(!DIArgList(i32 %968, i32 %967), !1340, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_constu, 1072693248, DW_OP_or, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_constu, 32, DW_OP_shl, DW_OP_LLVM_arg, 1, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_or, DW_OP_stack_value, DW_OP_LLVM_fragment, 0, 32), !1456)
  br label %966, !dbg !1514

966:                                              ; preds = %961, %947, %936
  %967 = phi i32 [ %965, %961 ], [ %941, %936 ], [ %949, %947 ]
  %968 = phi i32 [ %956, %961 ], [ %931, %936 ], [ %903, %947 ]
    #dbg_value(!DIArgList(i32 %968, i32 %967), !1340, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_constu, 1072693248, DW_OP_or, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_constu, 32, DW_OP_shl, DW_OP_LLVM_arg, 1, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_or, DW_OP_stack_value), !1456)
    #dbg_label(!1341, !1515)
    #dbg_value(!DIArgList(i32 %968, i32 %967), !1349, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_constu, 1072693248, DW_OP_or, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_constu, 32, DW_OP_shl, DW_OP_LLVM_arg, 1, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_or, DW_OP_stack_value), !1455)
    #dbg_value(ptr %756, !1332, !DIExpression(), !1516)
    #dbg_value(ptr poison, !1333, !DIExpression(), !1516)
  %969 = getelementptr i8, ptr %756, i64 24, !dbg !1518
    #dbg_value(ptr %969, !1335, !DIExpression(), !1516)
  %970 = sext i32 %765 to i64, !dbg !1519
  %971 = getelementptr i32, ptr %969, i64 %970, !dbg !1519
    #dbg_value(ptr %971, !1334, !DIExpression(), !1516)
  %972 = getelementptr i8, ptr %971, i64 -4, !dbg !1520
    #dbg_value(ptr %972, !1334, !DIExpression(), !1516)
  %973 = load i32, ptr %972, align 4, !dbg !1521, !tbaa !202
    #dbg_value(i32 %973, !1337, !DIExpression(), !1516)
    #dbg_value(i32 %973, !1460, !DIExpression(), !1522)
    #dbg_value(i32 0, !1465, !DIExpression(), !1522)
  %974 = icmp ult i32 %973, 65536, !dbg !1524
  %975 = shl nuw i32 %973, 16
  %976 = select i1 %974, i32 %975, i32 %973, !dbg !1525
  %977 = select i1 %974, i32 16, i32 0, !dbg !1525
    #dbg_value(i32 %977, !1465, !DIExpression(), !1522)
    #dbg_value(i32 %976, !1460, !DIExpression(), !1522)
  %978 = icmp ult i32 %976, 16777216, !dbg !1526
  %979 = or disjoint i32 %977, 8, !dbg !1527
  %980 = shl nuw i32 %976, 8, !dbg !1527
  %981 = select i1 %978, i32 %980, i32 %976, !dbg !1527
  %982 = select i1 %978, i32 %979, i32 %977, !dbg !1527
    #dbg_value(i32 %982, !1465, !DIExpression(), !1522)
    #dbg_value(i32 %981, !1460, !DIExpression(), !1522)
  %983 = icmp ult i32 %981, 268435456, !dbg !1528
  %984 = or disjoint i32 %982, 4, !dbg !1529
  %985 = shl nuw i32 %981, 4, !dbg !1529
  %986 = select i1 %983, i32 %985, i32 %981, !dbg !1529
  %987 = select i1 %983, i32 %984, i32 %982, !dbg !1529
    #dbg_value(i32 %987, !1465, !DIExpression(), !1522)
    #dbg_value(i32 %986, !1460, !DIExpression(), !1522)
  %988 = icmp ult i32 %986, 1073741824, !dbg !1530
  %989 = or disjoint i32 %987, 2, !dbg !1531
  %990 = shl nuw i32 %986, 2, !dbg !1531
  %991 = select i1 %988, i32 %990, i32 %986, !dbg !1531
  %992 = select i1 %988, i32 %989, i32 %987, !dbg !1531
    #dbg_value(i32 %992, !1465, !DIExpression(), !1522)
    #dbg_value(i32 %991, !1460, !DIExpression(), !1522)
  %993 = add nuw nsw i32 %992, 1, !dbg !1532
  %994 = icmp ult i32 %991, 1073741824, !dbg !1532
  %995 = select i1 %994, i32 32, i32 %993, !dbg !1532
  %996 = icmp slt i32 %991, 0, !dbg !1532
  %997 = select i1 %996, i32 %992, i32 %995, !dbg !1532
    #dbg_value(i32 %997, !1339, !DIExpression(), !1516)
    #dbg_value(!DIArgList(i32 32, i32 %997), !1353, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_arg, 1, DW_OP_minus, DW_OP_stack_value), !1455)
  %998 = icmp samesign ult i32 %997, 11, !dbg !1533
  br i1 %998, label %999, label %1012, !dbg !1533

999:                                              ; preds = %966
  %1000 = sub nuw nsw i32 11, %997, !dbg !1534
  %1001 = lshr i32 %973, %1000, !dbg !1535
    #dbg_value(i32 %1001, !1340, !DIExpression(DW_OP_constu, 1072693248, DW_OP_or, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_constu, 32, DW_OP_shl, DW_OP_stack_value, DW_OP_LLVM_fragment, 32, 32), !1516)
  %1002 = icmp ugt ptr %972, %969, !dbg !1536
  br i1 %1002, label %1003, label %1006, !dbg !1537

1003:                                             ; preds = %999
  %1004 = getelementptr i8, ptr %971, i64 -8, !dbg !1538
    #dbg_value(ptr %1004, !1334, !DIExpression(), !1516)
  %1005 = load i32, ptr %1004, align 4, !dbg !1539, !tbaa !202
  br label %1006, !dbg !1537

1006:                                             ; preds = %1003, %999
  %1007 = phi i32 [ %1005, %1003 ], [ 0, %999 ], !dbg !1537
    #dbg_value(i32 %1007, !1336, !DIExpression(), !1516)
  %1008 = add nuw nsw i32 %997, 21, !dbg !1540
  %1009 = shl i32 %973, %1008, !dbg !1541
  %1010 = lshr i32 %1007, %1000, !dbg !1542
  %1011 = or i32 %1010, %1009, !dbg !1543
    #dbg_value(!DIArgList(i32 %1040, i32 %1037), !1340, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_constu, 32, DW_OP_shl, DW_OP_LLVM_arg, 1, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_or, DW_OP_stack_value, DW_OP_LLVM_fragment, 0, 32), !1516)
  br label %1036, !dbg !1544

1012:                                             ; preds = %966
  %1013 = icmp ugt ptr %972, %969, !dbg !1545
  br i1 %1013, label %1014, label %1017, !dbg !1546

1014:                                             ; preds = %1012
  %1015 = getelementptr i8, ptr %971, i64 -8, !dbg !1547
    #dbg_value(ptr %1015, !1334, !DIExpression(), !1516)
  %1016 = load i32, ptr %1015, align 4, !dbg !1548, !tbaa !202
  br label %1017, !dbg !1546

1017:                                             ; preds = %1014, %1012
  %1018 = phi ptr [ %1015, %1014 ], [ %972, %1012 ], !dbg !1516
  %1019 = phi i32 [ %1016, %1014 ], [ 0, %1012 ], !dbg !1546
    #dbg_value(ptr %1018, !1334, !DIExpression(), !1516)
    #dbg_value(i32 %1019, !1338, !DIExpression(), !1516)
  %1020 = add nsw i32 %997, -11, !dbg !1549
    #dbg_value(i32 %1020, !1339, !DIExpression(), !1516)
  %1021 = icmp eq i32 %1020, 0, !dbg !1549
  br i1 %1021, label %1036, label %1022, !dbg !1549

1022:                                             ; preds = %1017
  %1023 = shl i32 %973, %1020, !dbg !1550
  %1024 = sub nuw nsw i32 43, %997, !dbg !1551
  %1025 = lshr i32 %1019, %1024, !dbg !1552
  %1026 = or i32 %1025, %1023, !dbg !1553
    #dbg_value(i32 %1026, !1340, !DIExpression(DW_OP_constu, 1072693248, DW_OP_or, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_constu, 32, DW_OP_shl, DW_OP_stack_value, DW_OP_LLVM_fragment, 32, 32), !1516)
  %1027 = icmp ugt ptr %1018, %969, !dbg !1554
  br i1 %1027, label %1028, label %1031, !dbg !1555

1028:                                             ; preds = %1022
  %1029 = getelementptr i8, ptr %1018, i64 -4, !dbg !1556
    #dbg_value(ptr %1029, !1334, !DIExpression(), !1516)
  %1030 = load i32, ptr %1029, align 4, !dbg !1557, !tbaa !202
  br label %1031, !dbg !1555

1031:                                             ; preds = %1028, %1022
  %1032 = phi i32 [ %1030, %1028 ], [ 0, %1022 ], !dbg !1555
    #dbg_value(i32 %1032, !1337, !DIExpression(), !1516)
  %1033 = shl i32 %1019, %1020, !dbg !1558
  %1034 = lshr i32 %1032, %1024, !dbg !1559
  %1035 = or i32 %1034, %1033, !dbg !1560
    #dbg_value(!DIArgList(i32 %1040, i32 %1037), !1340, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_constu, 32, DW_OP_shl, DW_OP_LLVM_arg, 1, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_or, DW_OP_stack_value, DW_OP_LLVM_fragment, 0, 32), !1516)
  br label %1036, !dbg !1561

1036:                                             ; preds = %1006, %1017, %1031
  %1037 = phi i32 [ %1035, %1031 ], [ %1011, %1006 ], [ %1019, %1017 ]
  %1038 = phi i32 [ %1026, %1031 ], [ %1001, %1006 ], [ %973, %1017 ]
  %1039 = or i32 %968, 1072693248, !dbg !1456
    #dbg_value(!DIArgList(i32 %1039, i32 %967), !1349, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_constu, 32, DW_OP_shl, DW_OP_LLVM_arg, 1, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_or, DW_OP_stack_value), !1455)
    #dbg_value(!DIArgList(i32 %1039, i32 %967), !1340, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_constu, 32, DW_OP_shl, DW_OP_LLVM_arg, 1, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_or, DW_OP_stack_value), !1456)
  %1040 = or i32 %1038, 1072693248, !dbg !1516
    #dbg_value(!DIArgList(i32 %1040, i32 %1037), !1340, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_constu, 32, DW_OP_shl, DW_OP_LLVM_arg, 1, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_or, DW_OP_stack_value), !1516)
    #dbg_label(!1341, !1562)
    #dbg_value(!DIArgList(i32 %1040, i32 %1037), !1350, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_constu, 32, DW_OP_shl, DW_OP_LLVM_arg, 1, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_or, DW_OP_stack_value), !1455)
  %1041 = sub nsw i32 %997, %927, !dbg !1563
  %1042 = shl i32 %766, 5, !dbg !1564
  %1043 = add i32 %1041, %1042, !dbg !1565
    #dbg_value(i32 %1043, !1351, !DIExpression(), !1455)
  %1044 = tail call i32 @llvm.smax.i32(i32 %1043, i32 0), !dbg !1566
  %1045 = shl i32 %1044, 20, !dbg !1566
  %1046 = add i32 %1045, %1039, !dbg !1566
  %1047 = tail call i32 @llvm.smin.i32(i32 %1043, i32 0), !dbg !1566
  %1048 = shl i32 %1047, 20, !dbg !1566
  %1049 = sub i32 %1040, %1048, !dbg !1566
  %1050 = zext i32 %1037 to i64, !dbg !1516
    #dbg_value(!DIArgList(i32 %1040, i64 %1050), !1340, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_constu, 32, DW_OP_shl, DW_OP_LLVM_arg, 1, DW_OP_or, DW_OP_stack_value), !1516)
    #dbg_value(!DIArgList(i32 %1040, i64 %1050), !1350, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_constu, 32, DW_OP_shl, DW_OP_LLVM_arg, 1, DW_OP_or, DW_OP_stack_value), !1455)
  %1051 = zext i32 %1049 to i64, !dbg !1455
  %1052 = shl nuw i64 %1051, 32, !dbg !1455
  %1053 = or disjoint i64 %1052, %1050, !dbg !1455
  %1054 = bitcast i64 %1053 to double, !dbg !1455
  %1055 = zext i32 %967 to i64, !dbg !1456
    #dbg_value(!DIArgList(i32 %1039, i64 %1055), !1340, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_constu, 32, DW_OP_shl, DW_OP_LLVM_arg, 1, DW_OP_or, DW_OP_stack_value), !1456)
    #dbg_value(!DIArgList(i32 %1039, i64 %1055), !1349, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_constu, 32, DW_OP_shl, DW_OP_LLVM_arg, 1, DW_OP_or, DW_OP_stack_value), !1455)
  %1056 = zext i32 %1046 to i64, !dbg !1455
  %1057 = shl nuw i64 %1056, 32, !dbg !1455
  %1058 = or disjoint i64 %1057, %1055, !dbg !1455
  %1059 = bitcast i64 %1058 to double, !dbg !1455
    #dbg_value(double %1054, !1350, !DIExpression(), !1455)
    #dbg_value(double %1059, !1349, !DIExpression(), !1455)
  %1060 = fdiv double %1059, %1054, !dbg !1568
    #dbg_value(double %1060, !583, !DIExpression(), !644)
  %1061 = fcmp ugt double %1060, 2.000000e+00, !dbg !1569
  br i1 %1061, label %1075, label %1062, !dbg !1569

1062:                                             ; preds = %1036
  %1063 = icmp eq i32 %761, 0, !dbg !1570
  br i1 %1063, label %1064, label %1084, !dbg !1570

1064:                                             ; preds = %1062
  %1065 = bitcast double %684 to i64, !dbg !1573
  %1066 = and i64 %1065, 4503599627370495, !dbg !1575
  %1067 = icmp eq i64 %1066, 0, !dbg !1575
  br i1 %1067, label %1070, label %1068, !dbg !1575

1068:                                             ; preds = %1064
  %1069 = icmp eq i64 %1065, 1, !dbg !1576
  br i1 %1069, label %1194, label %1084, !dbg !1576

1070:                                             ; preds = %1064
  %1071 = fcmp olt double %1060, 1.000000e+00, !dbg !1579
  %1072 = fmul double %1060, 5.000000e-01, !dbg !1579
  %1073 = select i1 %1071, double 5.000000e-01, double %1072, !dbg !1579
    #dbg_value(double %1073, !583, !DIExpression(), !644)
  %1074 = fneg double %1073, !dbg !1582
    #dbg_value(double %1074, !585, !DIExpression(), !644)
  br label %1084

1075:                                             ; preds = %1036
  %1076 = fmul double %1060, 5.000000e-01, !dbg !1583
    #dbg_value(double %1076, !583, !DIExpression(), !644)
  %1077 = icmp eq i32 %761, 0, !dbg !1585
  %1078 = fneg double %1076, !dbg !1585
  %1079 = select i1 %1077, double %1078, double %1076, !dbg !1585
    #dbg_value(double %1079, !585, !DIExpression(), !644)
  %1080 = tail call i32 @llvm.get.rounding(), !dbg !1586
  %1081 = icmp eq i32 %1080, 0, !dbg !1588
  %1082 = fadd double %1079, 5.000000e-01
  %1083 = select i1 %1081, double %1082, double %1079, !dbg !1588
  br label %1084, !dbg !1588

1084:                                             ; preds = %1075, %1068, %1062, %1070
  %1085 = phi double [ %1073, %1070 ], [ 1.000000e+00, %1062 ], [ 1.000000e+00, %1068 ], [ %1076, %1075 ], !dbg !1589
  %1086 = phi double [ %1074, %1070 ], [ 1.000000e+00, %1062 ], [ -1.000000e+00, %1068 ], [ %1083, %1075 ], !dbg !1589
    #dbg_value(double %1086, !585, !DIExpression(), !644)
    #dbg_value(double %1085, !583, !DIExpression(), !644)
  %1087 = bitcast double %684 to i64, !dbg !1590
  %1088 = lshr i64 %1087, 32, !dbg !1590
  %1089 = trunc nuw i64 %1088 to i32, !dbg !1590
  %1090 = and i32 %1089, 2146435072, !dbg !1591
    #dbg_value(i32 %1090, !596, !DIExpression(), !644)
  %1091 = icmp eq i32 %1090, 2145386496, !dbg !1592
  br i1 %1091, label %1092, label %1116, !dbg !1592

1092:                                             ; preds = %1084
    #dbg_value(double poison, !594, !DIExpression(), !644)
  %1093 = and i64 %1087, -4294967296, !dbg !1594
  %1094 = add i64 %1093, -238690780250636288, !dbg !1594
  %1095 = and i64 %1087, 4294967295, !dbg !1594
  %1096 = or disjoint i64 %1094, %1095, !dbg !1594
  %1097 = bitcast i64 %1096 to double, !dbg !1594
    #dbg_value(double %1097, !593, !DIExpression(DW_OP_LLVM_fragment, 32, 32), !644)
    #dbg_value(double %1097, !1431, !DIExpression(), !1596)
    #dbg_value(double %1097, !1437, !DIExpression(), !1596)
  %1098 = and i64 %1094, 9218868437227405312, !dbg !1598
    #dbg_value(i64 %1098, !1436, !DIExpression(DW_OP_plus_uconst, 4240441344, DW_OP_stack_value), !1596)
  %1099 = add nsw i64 %1098, -234187180623265792, !dbg !1599
  %1100 = bitcast i64 %1099 to double, !dbg !1599
    #dbg_value(double %1100, !1438, !DIExpression(DW_OP_LLVM_fragment, 32, 32), !1596)
    #dbg_value(double %1100, !1438, !DIExpression(DW_OP_LLVM_fragment, 0, 32), !1596)
  %1101 = fmul double %1086, %1100, !dbg !1600
    #dbg_value(double %1101, !584, !DIExpression(), !644)
  %1102 = fadd double %1101, %1097, !dbg !1601
    #dbg_value(double %1102, !593, !DIExpression(), !644)
  %1103 = bitcast double %1102 to i64, !dbg !1602
  %1104 = and i64 %1103, 9214364837600034816, !dbg !1604
  %1105 = icmp samesign ugt i64 %1104, 8980177652681801728, !dbg !1604
  br i1 %1105, label %1106, label %1110, !dbg !1604

1106:                                             ; preds = %1092
  %1107 = icmp eq i64 %1088, 2146435071, !dbg !1605
  %1108 = icmp eq i64 %1095, 4294967295
  %1109 = and i1 %1107, %1108, !dbg !1608
  br i1 %1109, label %1194, label %1175, !dbg !1608

1110:                                             ; preds = %1092
  %1111 = and i64 %1103, -4294967296, !dbg !1609
  %1112 = add i64 %1111, 238690780250636288, !dbg !1609
  %1113 = and i64 %1103, 4294967295, !dbg !1609
  %1114 = or disjoint i64 %1112, %1113, !dbg !1609
  %1115 = bitcast i64 %1114 to double, !dbg !1609
    #dbg_value(double %1115, !593, !DIExpression(DW_OP_LLVM_fragment, 32, 32), !644)
  br label %1149, !dbg !1610

1116:                                             ; preds = %1084
  %1117 = icmp samesign ult i32 %1090, 111149057
  %1118 = select i1 %678, i1 %1117, i1 false, !dbg !1611
  br i1 %1118, label %1119, label %1141, !dbg !1611

1119:                                             ; preds = %1116
  %1120 = fcmp ugt double %1085, 0x41DFFFFFFFC00000, !dbg !1614
  br i1 %1120, label %1128, label %1121, !dbg !1614

1121:                                             ; preds = %1119
  %1122 = fptosi double %1085 to i32, !dbg !1617
    #dbg_value(i32 %1122, !597, !DIExpression(), !644)
  %1123 = tail call i32 @llvm.umax.i32(i32 %1122, i32 1), !dbg !1620
    #dbg_value(i32 %1123, !597, !DIExpression(), !644)
  %1124 = uitofp i32 %1123 to double, !dbg !1621
    #dbg_value(double %1124, !583, !DIExpression(), !644)
  %1125 = icmp eq i32 %761, 0, !dbg !1622
  %1126 = fneg double %1124, !dbg !1622
  %1127 = select i1 %1125, double %1126, double %1124, !dbg !1622
    #dbg_value(double %1127, !585, !DIExpression(), !644)
  br label %1128, !dbg !1623

1128:                                             ; preds = %1121, %1119
  %1129 = phi double [ %1124, %1121 ], [ %1085, %1119 ], !dbg !1252
  %1130 = phi double [ %1127, %1121 ], [ %1086, %1119 ], !dbg !1252
    #dbg_value(double %1130, !585, !DIExpression(), !644)
    #dbg_value(double %1129, !583, !DIExpression(), !644)
  %1131 = bitcast double %1130 to i64, !dbg !1624
  %1132 = lshr i64 %1131, 32, !dbg !1624
  %1133 = trunc nuw i64 %1132 to i32, !dbg !1624
  %1134 = sub i32 %1133, %1090, !dbg !1624
  %1135 = add i32 %1134, 112197632, !dbg !1624
  %1136 = zext i32 %1135 to i64, !dbg !1624
  %1137 = shl nuw i64 %1136, 32, !dbg !1624
  %1138 = and i64 %1131, 4294967295, !dbg !1624
  %1139 = or disjoint i64 %1137, %1138, !dbg !1624
  %1140 = bitcast i64 %1139 to double, !dbg !1624
    #dbg_value(double %1140, !585, !DIExpression(DW_OP_LLVM_fragment, 32, 32), !644)
  br label %1141, !dbg !1625

1141:                                             ; preds = %1128, %1116
  %1142 = phi double [ %1129, %1128 ], [ %1085, %1116 ], !dbg !1252
  %1143 = phi double [ %1140, %1128 ], [ %1086, %1116 ], !dbg !1252
    #dbg_value(double %1143, !585, !DIExpression(), !644)
    #dbg_value(double %1142, !583, !DIExpression(), !644)
    #dbg_value(double %684, !1431, !DIExpression(), !1626)
    #dbg_value(double %684, !1437, !DIExpression(), !1626)
  %1144 = and i64 %1087, 9218868437227405312, !dbg !1628
    #dbg_value(i64 %1144, !1436, !DIExpression(DW_OP_plus_uconst, 4240441344, DW_OP_stack_value), !1626)
  %1145 = add nsw i64 %1144, -234187180623265792, !dbg !1629
  %1146 = bitcast i64 %1145 to double, !dbg !1629
    #dbg_value(double %1146, !1438, !DIExpression(DW_OP_LLVM_fragment, 32, 32), !1626)
    #dbg_value(double %1146, !1438, !DIExpression(DW_OP_LLVM_fragment, 0, 32), !1626)
  %1147 = fmul double %1143, %1146, !dbg !1630
    #dbg_value(double %1147, !584, !DIExpression(), !644)
  %1148 = fadd double %684, %1147, !dbg !1631
    #dbg_value(double %1148, !593, !DIExpression(), !644)
  br label %1149

1149:                                             ; preds = %1141, %1110
  %1150 = phi double [ %1085, %1110 ], [ %1142, %1141 ], !dbg !1252
  %1151 = phi double [ %1115, %1110 ], [ %1148, %1141 ], !dbg !1632
    #dbg_value(double poison, !594, !DIExpression(), !644)
    #dbg_value(double %1151, !593, !DIExpression(), !644)
    #dbg_value(double %1150, !583, !DIExpression(), !644)
  %1152 = bitcast double %1151 to i64, !dbg !1633
  %1153 = lshr i64 %1152, 32, !dbg !1633
  %1154 = trunc nuw i64 %1153 to i32, !dbg !1633
    #dbg_value(i32 %1154, !597, !DIExpression(DW_OP_constu, 2146435072, DW_OP_and, DW_OP_stack_value), !644)
  %1155 = and i32 %1154, 2146435072
    #dbg_value(i32 %1155, !597, !DIExpression(), !644)
  %1156 = icmp eq i32 %1090, %1155
  %1157 = select i1 %679, i1 %1156, i1 false, !dbg !1634
  br i1 %1157, label %1158, label %1175, !dbg !1634

1158:                                             ; preds = %1149
  %1159 = fptosi double %1150 to i32, !dbg !1636
    #dbg_value(i32 %1159, !595, !DIExpression(), !644)
  %1160 = sitofp i32 %1159 to double, !dbg !1639
  %1161 = fsub double %1150, %1160, !dbg !1640
    #dbg_value(double %1161, !583, !DIExpression(), !644)
  %1162 = icmp eq i32 %761, 0, !dbg !1641
  %1163 = and i64 %1152, 4294967295
  %1164 = icmp eq i64 %1163, 0
  %1165 = select i1 %1162, i1 %1164, i1 false, !dbg !1643
  %1166 = and i32 %1154, 1048575
  %1167 = icmp eq i32 %1166, 0
  %1168 = select i1 %1165, i1 %1167, i1 false, !dbg !1643
  br i1 %1168, label %1173, label %1169, !dbg !1643

1169:                                             ; preds = %1158
  %1170 = fcmp olt double %1161, 0x3FDFFFFF94A03595, !dbg !1644
  %1171 = fcmp ogt double %1161, 0x3FE0000035AFE535
  %1172 = or i1 %1170, %1171, !dbg !1647
  br i1 %1172, label %1198, label %1175, !dbg !1647

1173:                                             ; preds = %1158
  %1174 = fcmp olt double %1161, 0x3FCFFFFF94A03595, !dbg !1648
  br i1 %1174, label %1198, label %1175, !dbg !1648

1175:                                             ; preds = %1173, %1169, %1149, %1106
  %1176 = phi double [ %1151, %1149 ], [ %1151, %1169 ], [ %1151, %1173 ], [ 0x7FEFFFFFFFFFFFFF, %1106 ], !dbg !1650
    #dbg_value(double poison, !594, !DIExpression(), !644)
    #dbg_value(double %1176, !593, !DIExpression(), !644)
    #dbg_label(!640, !1651)
    #dbg_value(ptr poison, !1238, !DIExpression(), !1652)
    #dbg_value(ptr %739, !1244, !DIExpression(), !1652)
    #dbg_value(ptr null, !598, !DIExpression(), !644)
  tail call void @free(ptr noundef nonnull %739), !dbg !1654
    #dbg_value(ptr poison, !1238, !DIExpression(), !1655)
    #dbg_value(ptr %750, !1244, !DIExpression(), !1655)
    #dbg_value(ptr null, !600, !DIExpression(), !644)
  tail call void @free(ptr noundef nonnull %750), !dbg !1657
    #dbg_value(ptr poison, !1238, !DIExpression(), !1658)
    #dbg_value(ptr %756, !1244, !DIExpression(), !1658)
    #dbg_value(ptr null, !602, !DIExpression(), !644)
  tail call void @free(ptr noundef nonnull %756), !dbg !1660
    #dbg_value(ptr poison, !1238, !DIExpression(), !1661)
    #dbg_value(ptr %757, !1244, !DIExpression(), !1661)
    #dbg_value(ptr null, !603, !DIExpression(), !644)
  tail call void @free(ptr noundef nonnull %757), !dbg !1663
  %1177 = load i32, ptr %659, align 8, !dbg !1171, !tbaa !1123
    #dbg_value(i32 %1177, !1103, !DIExpression(), !1664)
  %1178 = shl nuw i32 1, %1177, !dbg !1172
    #dbg_value(i32 %1178, !1108, !DIExpression(), !1664)
  %1179 = add i32 %1178, -1, !dbg !1174
  %1180 = zext nneg i32 %1179 to i64, !dbg !1175
  %1181 = shl nuw nsw i64 %1180, 2, !dbg !1176
  %1182 = add nuw nsw i64 %1181, 32, !dbg !1177
  %1183 = tail call ptr @malloc(i64 noundef %1182) #25, !dbg !1178
    #dbg_value(ptr %1183, !1109, !DIExpression(), !1664)
  %1184 = icmp eq ptr %1183, null, !dbg !1179
  br i1 %1184, label %1214, label %680, !dbg !1180, !llvm.loop !1665

1185:                                             ; preds = %835, %805, %833, %884, %887, %892, %881, %837, %790, %797, %877, %860
  %1186 = phi ptr [ %757, %790 ], [ %757, %797 ], [ %868, %877 ], [ %812, %837 ], [ %757, %881 ], [ %757, %892 ], [ %757, %887 ], [ %757, %860 ], [ %757, %884 ], [ %812, %833 ], [ %757, %805 ], [ %812, %835 ], !dbg !1252
  %1187 = phi double [ %684, %790 ], [ %684, %797 ], [ %880, %877 ], [ %684, %837 ], [ %684, %881 ], [ %896, %892 ], [ %891, %887 ], [ %863, %860 ], [ %684, %884 ], [ %684, %833 ], [ %684, %805 ], [ %684, %835 ], !dbg !644
    #dbg_value(ptr %1186, !603, !DIExpression(), !644)
    #dbg_value(double poison, !594, !DIExpression(), !644)
    #dbg_value(double %1187, !593, !DIExpression(), !644)
  br i1 %679, label %1198, label %1188, !dbg !1668

1188:                                             ; preds = %875, %1185
  %1189 = phi double [ %1187, %1185 ], [ %684, %875 ]
  %1190 = phi ptr [ %1186, %1185 ], [ %868, %875 ]
    #dbg_value(double poison, !594, !DIExpression(DW_OP_constu, 4294967295, DW_OP_and, DW_OP_constu, 4129800858298744832, DW_OP_or, DW_OP_stack_value, DW_OP_LLVM_fragment, 32, 32), !644)
    #dbg_value(double 0x3950000000000000, !594, !DIExpression(DW_OP_LLVM_fragment, 0, 32), !644)
  %1191 = fmul double %1189, 0x3950000000000000, !dbg !1670
    #dbg_value(double %1191, !593, !DIExpression(), !644)
  %1192 = tail call i1 @llvm.is.fpclass.f64(double %1191, i32 64), !dbg !1672
  br i1 %1192, label %1194, label %1198, !dbg !1672

1193:                                             ; preds = %746, %740
  tail call void @free(ptr noundef nonnull %739), !dbg !1674
    #dbg_value(ptr poison, !1238, !DIExpression(), !1676)
    #dbg_value(ptr null, !1244, !DIExpression(), !1676)
    #dbg_value(ptr null, !600, !DIExpression(), !644)
    #dbg_value(ptr poison, !1238, !DIExpression(), !1678)
    #dbg_value(ptr %733, !1244, !DIExpression(), !1678)
    #dbg_value(ptr null, !602, !DIExpression(), !644)
  br label %1210, !dbg !1680

1194:                                             ; preds = %1068, %1106, %1188, %875, %892
  %1195 = phi double [ 0.000000e+00, %892 ], [ 0.000000e+00, %875 ], [ %1191, %1188 ], [ 0x7FF0000000000000, %1106 ], [ 0.000000e+00, %1068 ]
  %1196 = phi ptr [ %757, %892 ], [ %868, %875 ], [ %1190, %1188 ], [ %757, %1106 ], [ %757, %1068 ]
  %1197 = tail call ptr @rb_errno_ptr() #21, !dbg !644
  store i32 34, ptr %1197, align 4, !dbg !644, !tbaa !202
  br label %1198, !dbg !1674

1198:                                             ; preds = %1169, %1173, %697, %755, %752, %725, %1185, %1188, %811, %1194
  %1199 = phi ptr [ %739, %1194 ], [ %739, %811 ], [ %739, %1188 ], [ %739, %1185 ], [ %739, %1169 ], [ %739, %1173 ], [ %695, %725 ], [ %739, %752 ], [ %739, %755 ], [ %695, %697 ]
  %1200 = phi ptr [ %750, %1194 ], [ %750, %811 ], [ %750, %1188 ], [ %750, %1185 ], [ %750, %1169 ], [ %750, %1173 ], [ %681, %725 ], [ %750, %752 ], [ %750, %755 ], [ %681, %697 ]
  %1201 = phi ptr [ %756, %1194 ], [ %756, %811 ], [ %756, %1188 ], [ %756, %1185 ], [ %756, %1169 ], [ %756, %1173 ], [ null, %725 ], [ null, %752 ], [ %756, %755 ], [ null, %697 ]
  %1202 = phi ptr [ %1196, %1194 ], [ null, %811 ], [ %1190, %1188 ], [ %1186, %1185 ], [ %757, %1169 ], [ %757, %1173 ], [ null, %725 ], [ null, %752 ], [ null, %755 ], [ null, %697 ]
  %1203 = phi double [ %1195, %1194 ], [ %684, %811 ], [ %1191, %1188 ], [ %1187, %1185 ], [ %1151, %1169 ], [ %1151, %1173 ], [ %684, %725 ], [ %684, %752 ], [ %684, %755 ], [ %684, %697 ]
  tail call void @free(ptr noundef nonnull %1199), !dbg !1674
  br label %1204, !dbg !1681

1204:                                             ; preds = %735, %728, %694, %1198
  %1205 = phi ptr [ %1200, %1198 ], [ %681, %694 ], [ %681, %728 ], [ %681, %735 ]
  %1206 = phi ptr [ %1201, %1198 ], [ %733, %735 ], [ %726, %728 ], [ null, %694 ]
  %1207 = phi ptr [ %1202, %1198 ], [ null, %694 ], [ null, %728 ], [ null, %735 ]
  %1208 = phi double [ %1203, %1198 ], [ %684, %694 ], [ %684, %728 ], [ %684, %735 ]
  tail call void @free(ptr noundef nonnull %1205), !dbg !1681
    #dbg_value(ptr poison, !1238, !DIExpression(), !1678)
    #dbg_value(ptr %1206, !1244, !DIExpression(), !1678)
    #dbg_value(ptr null, !602, !DIExpression(), !644)
  %1209 = icmp eq ptr %1206, null, !dbg !1680
  br i1 %1209, label %1216, label %1210, !dbg !1680

1210:                                             ; preds = %1193, %1204
  %1211 = phi double [ %684, %1193 ], [ %1208, %1204 ]
  %1212 = phi ptr [ null, %1193 ], [ %1207, %1204 ]
  %1213 = phi ptr [ %733, %1193 ], [ %1206, %1204 ]
  tail call void @free(ptr noundef nonnull %1213), !dbg !1682
  br label %1216, !dbg !1682

1214:                                             ; preds = %1175, %657
  %1215 = phi double [ %595, %657 ], [ %1176, %1175 ]
  tail call void @free(ptr noundef nonnull %658), !dbg !1683
    #dbg_value(ptr poison, !1238, !DIExpression(), !1685)
    #dbg_value(ptr null, !1244, !DIExpression(), !1685)
    #dbg_value(ptr null, !603, !DIExpression(), !644)
  br label %1221, !dbg !1687

1216:                                             ; preds = %1210, %1204
  %1217 = phi ptr [ %1207, %1204 ], [ %1212, %1210 ]
  %1218 = phi double [ %1208, %1204 ], [ %1211, %1210 ]
  tail call void @free(ptr noundef nonnull %658), !dbg !1683
    #dbg_value(ptr poison, !1238, !DIExpression(), !1685)
    #dbg_value(ptr %1217, !1244, !DIExpression(), !1685)
    #dbg_value(ptr null, !603, !DIExpression(), !644)
  %1219 = icmp eq ptr %1217, null, !dbg !1687
  br i1 %1219, label %1221, label %1220, !dbg !1687

1220:                                             ; preds = %1216
  tail call void @free(ptr noundef nonnull %1217), !dbg !1688
  br label %1221, !dbg !1688

1221:                                             ; preds = %6, %37, %182, %622, %644, %1214, %605, %1220, %1216, %591, %472, %396, %10, %25, %132, %330, %29, %420, %447, %434, %426, %177
  %1222 = phi i32 [ %19, %177 ], [ %19, %426 ], [ %19, %434 ], [ %19, %447 ], [ %19, %420 ], [ 0, %29 ], [ 0, %330 ], [ 0, %132 ], [ 0, %25 ], [ 0, %10 ], [ %399, %396 ], [ %19, %472 ], [ %19, %591 ], [ %19, %1216 ], [ %19, %1220 ], [ %19, %605 ], [ %19, %1214 ], [ %19, %644 ], [ %19, %622 ], [ %19, %182 ], [ %19, %37 ], [ 0, %6 ], !dbg !644
  %1223 = phi ptr [ %180, %177 ], [ %393, %426 ], [ %393, %434 ], [ %393, %447 ], [ %393, %420 ], [ %0, %29 ], [ %0, %330 ], [ %0, %132 ], [ %0, %25 ], [ %0, %10 ], [ %400, %396 ], [ %393, %472 ], [ %393, %591 ], [ %393, %1216 ], [ %393, %1220 ], [ %393, %605 ], [ %393, %1214 ], [ %393, %644 ], [ %393, %622 ], [ %184, %182 ], [ %39, %37 ], [ %0, %6 ], !dbg !644
  %1224 = phi double [ %181, %177 ], [ %430, %426 ], [ %444, %434 ], [ %452, %447 ], [ %417, %420 ], [ 0.000000e+00, %29 ], [ 0.000000e+00, %330 ], [ 0.000000e+00, %132 ], [ 0.000000e+00, %25 ], [ 0.000000e+00, %10 ], [ 0.000000e+00, %396 ], [ 0x7FF0000000000000, %472 ], [ 0.000000e+00, %591 ], [ %1218, %1216 ], [ %1218, %1220 ], [ %595, %605 ], [ %1215, %1214 ], [ %595, %644 ], [ %595, %622 ], [ 0.000000e+00, %182 ], [ 0.000000e+00, %37 ], [ 0.000000e+00, %6 ], !dbg !644
    #dbg_value(double %1224, !593, !DIExpression(), !644)
    #dbg_value(ptr %1223, !580, !DIExpression(), !644)
    #dbg_value(i32 %1222, !579, !DIExpression(), !644)
    #dbg_label(!642, !1689)
  %1225 = icmp eq ptr %1, null, !dbg !1690
  br i1 %1225, label %1227, label %1226, !dbg !1690

1226:                                             ; preds = %1221
  store ptr %1223, ptr %1, align 8, !dbg !1692, !tbaa !357
  br label %1227, !dbg !1693

1227:                                             ; preds = %1226, %1221
  %1228 = icmp eq i32 %1222, 0, !dbg !1694
  %1229 = fneg double %1224, !dbg !1694
  %1230 = select i1 %1228, double %1224, double %1229, !dbg !1694
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %4) #21, !dbg !1695
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %3) #21, !dbg !1695
  ret double %1230, !dbg !1696
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #8

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.abs.i32(i32, i1 immarg) #8

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(none)
declare !dbg !1697 double @ldexp(double noundef, i32 noundef) local_unnamed_addr #9

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite)
declare i32 @llvm.get.rounding() #10

; Function Attrs: mustprogress nofree nounwind sspstrong willreturn memory(write, argmem: none, inaccessiblemem: readwrite) uwtable(sync)
define internal fastcc noalias noundef ptr @Balloc(i32 noundef %0) unnamed_addr #11 !dbg !1104 {
    #dbg_value(i32 %0, !1103, !DIExpression(), !1701)
  %2 = shl nuw i32 1, %0, !dbg !1702
    #dbg_value(i32 %2, !1108, !DIExpression(), !1701)
  %3 = add i32 %2, -1, !dbg !1703
  %4 = zext nneg i32 %3 to i64, !dbg !1704
  %5 = shl nuw nsw i64 %4, 2, !dbg !1705
  %6 = add nuw nsw i64 %5, 32, !dbg !1706
  %7 = tail call ptr @malloc(i64 noundef %6) #25, !dbg !1707
    #dbg_value(ptr %7, !1109, !DIExpression(), !1701)
  %8 = icmp eq ptr %7, null, !dbg !1708
  br i1 %8, label %13, label %9, !dbg !1709

9:                                                ; preds = %1
  %10 = getelementptr i8, ptr %7, i64 8, !dbg !1710
  store i32 %0, ptr %10, align 8, !dbg !1711, !tbaa !1123
  %11 = getelementptr i8, ptr %7, i64 12, !dbg !1712
  store i32 %2, ptr %11, align 4, !dbg !1713, !tbaa !1128
  %12 = getelementptr i8, ptr %7, i64 16, !dbg !1714
  store <2 x i32> zeroinitializer, ptr %12, align 8, !dbg !1715, !tbaa !202
  br label %13, !dbg !1716

13:                                               ; preds = %1, %9
  ret ptr %7, !dbg !1717
}

; Function Attrs: mustprogress nofree nounwind sspstrong willreturn memory(readwrite, argmem: write) uwtable(sync)
define internal fastcc noalias noundef ptr @d2b(double noundef %0, ptr noundef nonnull writeonly captures(none) %1, ptr noundef nonnull writeonly captures(none) %2) unnamed_addr #12 !dbg !1718 {
    #dbg_value(double %0, !1722, !DIExpression(), !1733)
    #dbg_value(ptr %1, !1723, !DIExpression(), !1733)
    #dbg_value(ptr %2, !1724, !DIExpression(), !1733)
    #dbg_value(double %0, !1725, !DIExpression(), !1733)
    #dbg_value(i32 1, !1103, !DIExpression(), !1734)
    #dbg_value(i32 2, !1108, !DIExpression(), !1734)
  %4 = tail call dereferenceable_or_null(36) ptr @malloc(i64 noundef 36) #25, !dbg !1736
    #dbg_value(ptr %4, !1109, !DIExpression(), !1734)
  %5 = icmp eq ptr %4, null, !dbg !1737
  br i1 %5, label %177, label %6, !dbg !1738

6:                                                ; preds = %3
  %7 = getelementptr i8, ptr %4, i64 8, !dbg !1739
  store <2 x i32> <i32 1, i32 2>, ptr %7, align 8, !dbg !1740, !tbaa !202
  %8 = getelementptr i8, ptr %4, i64 20, !dbg !1741
  %9 = getelementptr i8, ptr %4, i64 16, !dbg !1742
  store i32 0, ptr %9, align 8, !dbg !1743, !tbaa !1286
    #dbg_value(ptr %4, !1726, !DIExpression(), !1733)
  %10 = getelementptr i8, ptr %4, i64 24, !dbg !1744
    #dbg_value(ptr %10, !1729, !DIExpression(), !1733)
  %11 = bitcast double %0 to i64, !dbg !1745
  %12 = lshr i64 %11, 32, !dbg !1745
  %13 = trunc nuw i64 %12 to i32, !dbg !1745
  %14 = and i32 %13, 1048575, !dbg !1746
    #dbg_value(i32 %21, !1731, !DIExpression(), !1733)
  %15 = tail call double @llvm.fabs.f64(double %0), !dbg !1747
  %16 = bitcast double %15 to i64, !dbg !1747
    #dbg_value(i64 %16, !1725, !DIExpression(DW_OP_LLVM_fragment, 32, 32), !1733)
  %17 = lshr i64 %16, 52, !dbg !1748
  %18 = trunc nuw nsw i64 %17 to i32, !dbg !1748
    #dbg_value(i32 %18, !1727, !DIExpression(), !1733)
  %19 = icmp samesign ult i64 %16, 4503599627370496, !dbg !1750
  %20 = or disjoint i32 %14, 1048576
  %21 = select i1 %19, i32 %14, i32 %20, !dbg !1750
  %22 = trunc i64 %16 to i32, !dbg !1751
    #dbg_value(i32 %22, !1730, !DIExpression(), !1733)
  %23 = icmp eq i32 %22, 0, !dbg !1753
  br i1 %23, label %86, label %24, !dbg !1753

24:                                               ; preds = %6
    #dbg_value(ptr poison, !1754, !DIExpression(), !1761)
    #dbg_value(i32 %22, !1760, !DIExpression(), !1761)
  %25 = and i32 %22, 7, !dbg !1765
  %26 = icmp eq i32 %25, 0, !dbg !1765
  br i1 %26, label %37, label %27, !dbg !1765

27:                                               ; preds = %24
  %28 = and i32 %22, 1, !dbg !1767
  %29 = icmp eq i32 %28, 0, !dbg !1767
  br i1 %29, label %30, label %78, !dbg !1767

30:                                               ; preds = %27
  %31 = and i32 %22, 2, !dbg !1770
  %32 = icmp eq i32 %31, 0, !dbg !1770
  br i1 %32, label %35, label %33, !dbg !1770

33:                                               ; preds = %30
  %34 = lshr exact i32 %22, 1, !dbg !1772
  br label %71, !dbg !1774

35:                                               ; preds = %30
  %36 = lshr exact i32 %22, 2, !dbg !1775
  br label %71, !dbg !1776

37:                                               ; preds = %24
    #dbg_value(i32 0, !1759, !DIExpression(), !1761)
  %38 = and i32 %22, 65528, !dbg !1777
  %39 = icmp eq i32 %38, 0, !dbg !1777
  %40 = lshr exact i32 %22, 16
  %41 = select i1 %39, i32 16, i32 0, !dbg !1779
  %42 = select i1 %39, i32 %40, i32 %22, !dbg !1779
    #dbg_value(i32 %42, !1760, !DIExpression(), !1761)
    #dbg_value(i32 %41, !1759, !DIExpression(), !1761)
  %43 = and i32 %42, 255, !dbg !1780
  %44 = icmp eq i32 %43, 0, !dbg !1780
  %45 = or disjoint i32 %41, 8, !dbg !1782
  %46 = lshr exact i32 %42, 8, !dbg !1782
  %47 = select i1 %44, i32 %45, i32 %41, !dbg !1782
  %48 = select i1 %44, i32 %46, i32 %42, !dbg !1782
    #dbg_value(i32 %48, !1760, !DIExpression(), !1761)
    #dbg_value(i32 %47, !1759, !DIExpression(), !1761)
  %49 = and i32 %48, 15, !dbg !1783
  %50 = icmp eq i32 %49, 0, !dbg !1783
  %51 = or disjoint i32 %47, 4, !dbg !1785
  %52 = lshr exact i32 %48, 4, !dbg !1785
  %53 = select i1 %50, i32 %51, i32 %47, !dbg !1785
  %54 = select i1 %50, i32 %52, i32 %48, !dbg !1785
    #dbg_value(i32 %54, !1760, !DIExpression(), !1761)
    #dbg_value(i32 %53, !1759, !DIExpression(), !1761)
  %55 = and i32 %54, 3, !dbg !1786
  %56 = icmp eq i32 %55, 0, !dbg !1786
  %57 = or disjoint i32 %53, 2, !dbg !1788
  %58 = lshr exact i32 %54, 2, !dbg !1788
  %59 = select i1 %56, i32 %57, i32 %53, !dbg !1788
  %60 = select i1 %56, i32 %58, i32 %54, !dbg !1788
    #dbg_value(i32 %60, !1760, !DIExpression(), !1761)
    #dbg_value(i32 %59, !1759, !DIExpression(), !1761)
  %61 = and i32 %60, 1, !dbg !1789
  %62 = icmp eq i32 %61, 0, !dbg !1789
  br i1 %62, label %63, label %69, !dbg !1791

63:                                               ; preds = %37
  %64 = add nuw nsw i32 %59, 1, !dbg !1792
    #dbg_value(i32 %64, !1759, !DIExpression(), !1761)
  %65 = lshr exact i32 %60, 1, !dbg !1794
    #dbg_value(i32 %65, !1760, !DIExpression(), !1761)
  %66 = icmp eq i32 %60, 0, !dbg !1795
  %67 = select i1 %66, i32 32, i32 %64, !dbg !1797
  %68 = select i1 %66, i32 %22, i32 %65, !dbg !1797
  br label %71, !dbg !1797

69:                                               ; preds = %37
    #dbg_value(i32 %60, !1730, !DIExpression(), !1733)
    #dbg_value(i32 %59, !1728, !DIExpression(), !1733)
  %70 = icmp eq i32 %59, 0, !dbg !1798
  br i1 %70, label %78, label %71, !dbg !1798

71:                                               ; preds = %63, %33, %35, %69
  %72 = phi i32 [ %59, %69 ], [ 1, %33 ], [ 2, %35 ], [ %67, %63 ]
  %73 = phi i32 [ %60, %69 ], [ %34, %33 ], [ %36, %35 ], [ %68, %63 ]
  %74 = sub nuw nsw i32 32, %72, !dbg !1799
  %75 = shl i32 %21, %74, !dbg !1801
  %76 = or i32 %75, %73, !dbg !1802
  store i32 %76, ptr %10, align 4, !dbg !1803, !tbaa !202
  %77 = lshr i32 %21, %72, !dbg !1804
    #dbg_value(i32 %77, !1731, !DIExpression(), !1733)
  br label %80, !dbg !1805

78:                                               ; preds = %27, %69
  %79 = phi i32 [ %60, %69 ], [ %22, %27 ]
  store i32 %79, ptr %10, align 4, !dbg !1806, !tbaa !202
  br label %80

80:                                               ; preds = %78, %71
  %81 = phi i32 [ 0, %78 ], [ %72, %71 ]
  %82 = phi i32 [ %21, %78 ], [ %77, %71 ], !dbg !1733
    #dbg_value(i32 %82, !1731, !DIExpression(), !1733)
  %83 = getelementptr i8, ptr %4, i64 28, !dbg !1807
  store i32 %82, ptr %83, align 4, !dbg !1808, !tbaa !202
  %84 = icmp eq i32 %82, 0, !dbg !1809
  %85 = select i1 %84, i32 1, i32 2, !dbg !1809
  store i32 %85, ptr %8, align 4, !dbg !1810, !tbaa !1188
    #dbg_value(i32 %85, !1732, !DIExpression(), !1733)
  br label %135, !dbg !1811

86:                                               ; preds = %6
    #dbg_value(ptr poison, !1754, !DIExpression(), !1812)
    #dbg_value(i32 %21, !1760, !DIExpression(), !1812)
  %87 = and i32 %21, 7, !dbg !1815
  %88 = icmp eq i32 %87, 0, !dbg !1815
  br i1 %88, label %99, label %89, !dbg !1815

89:                                               ; preds = %86
  %90 = and i32 %21, 1, !dbg !1816
  %91 = icmp eq i32 %90, 0, !dbg !1816
  br i1 %91, label %92, label %131, !dbg !1816

92:                                               ; preds = %89
  %93 = and i32 %21, 2, !dbg !1817
  %94 = icmp eq i32 %93, 0, !dbg !1817
  br i1 %94, label %97, label %95, !dbg !1817

95:                                               ; preds = %92
  %96 = lshr exact i32 %21, 1, !dbg !1818
  br label %131, !dbg !1819

97:                                               ; preds = %92
  %98 = lshr exact i32 %21, 2, !dbg !1820
  br label %131, !dbg !1821

99:                                               ; preds = %86
    #dbg_value(i32 0, !1759, !DIExpression(), !1812)
  %100 = and i32 %21, 65528, !dbg !1822
  %101 = icmp eq i32 %100, 0, !dbg !1822
  %102 = lshr exact i32 %21, 16
  %103 = select i1 %101, i32 16, i32 0, !dbg !1823
  %104 = select i1 %101, i32 %102, i32 %21, !dbg !1823
    #dbg_value(i32 %104, !1760, !DIExpression(), !1812)
    #dbg_value(i32 %103, !1759, !DIExpression(), !1812)
  %105 = and i32 %104, 255, !dbg !1824
  %106 = icmp eq i32 %105, 0, !dbg !1824
  %107 = or disjoint i32 %103, 8, !dbg !1825
  %108 = lshr exact i32 %104, 8, !dbg !1825
  %109 = select i1 %106, i32 %107, i32 %103, !dbg !1825
  %110 = select i1 %106, i32 %108, i32 %104, !dbg !1825
    #dbg_value(i32 %110, !1760, !DIExpression(), !1812)
    #dbg_value(i32 %109, !1759, !DIExpression(), !1812)
  %111 = and i32 %110, 15, !dbg !1826
  %112 = icmp eq i32 %111, 0, !dbg !1826
  %113 = or disjoint i32 %109, 4, !dbg !1827
  %114 = lshr exact i32 %110, 4, !dbg !1827
  %115 = select i1 %112, i32 %113, i32 %109, !dbg !1827
  %116 = select i1 %112, i32 %114, i32 %110, !dbg !1827
    #dbg_value(i32 %116, !1760, !DIExpression(), !1812)
    #dbg_value(i32 %115, !1759, !DIExpression(), !1812)
  %117 = and i32 %116, 3, !dbg !1828
  %118 = icmp eq i32 %117, 0, !dbg !1828
  %119 = or disjoint i32 %115, 2, !dbg !1829
  %120 = lshr exact i32 %116, 2, !dbg !1829
  %121 = select i1 %118, i32 %119, i32 %115, !dbg !1829
  %122 = select i1 %118, i32 %120, i32 %116, !dbg !1829
    #dbg_value(i32 %122, !1760, !DIExpression(), !1812)
    #dbg_value(i32 %121, !1759, !DIExpression(), !1812)
  %123 = and i32 %122, 1, !dbg !1830
  %124 = icmp eq i32 %123, 0, !dbg !1830
  br i1 %124, label %125, label %131, !dbg !1831

125:                                              ; preds = %99
  %126 = add nuw nsw i32 %121, 1, !dbg !1832
    #dbg_value(i32 %126, !1759, !DIExpression(), !1812)
  %127 = lshr exact i32 %122, 1, !dbg !1833
    #dbg_value(i32 %127, !1760, !DIExpression(), !1812)
  %128 = icmp eq i32 %122, 0, !dbg !1834
  %129 = select i1 %128, i32 %21, i32 %127, !dbg !1835
  %130 = select i1 %128, i32 32, i32 %126, !dbg !1835
  br label %131, !dbg !1835

131:                                              ; preds = %125, %95, %97, %99, %89
  %132 = phi i32 [ %21, %89 ], [ %98, %97 ], [ %96, %95 ], [ %122, %99 ], [ %129, %125 ], !dbg !1733
  %133 = phi i32 [ 0, %89 ], [ 2, %97 ], [ 1, %95 ], [ %121, %99 ], [ %130, %125 ], !dbg !1812
    #dbg_value(i32 %132, !1731, !DIExpression(), !1733)
    #dbg_value(i32 %133, !1728, !DIExpression(), !1733)
  store i32 %132, ptr %10, align 4, !dbg !1836, !tbaa !202
  store i32 1, ptr %8, align 4, !dbg !1837, !tbaa !1188
    #dbg_value(i32 1, !1732, !DIExpression(), !1733)
  %134 = add nuw nsw i32 %133, 32, !dbg !1838
    #dbg_value(i32 %134, !1728, !DIExpression(), !1733)
  br label %135

135:                                              ; preds = %131, %80
  %136 = phi i32 [ %81, %80 ], [ %134, %131 ], !dbg !1839
  %137 = phi i32 [ %85, %80 ], [ 1, %131 ], !dbg !1839
    #dbg_value(i32 %137, !1732, !DIExpression(), !1733)
    #dbg_value(i32 %136, !1728, !DIExpression(), !1733)
  br i1 %19, label %142, label %138, !dbg !1840

138:                                              ; preds = %135
  %139 = add nsw i32 %18, -1075, !dbg !1842
  %140 = add nsw i32 %139, %136, !dbg !1844
  %141 = sub nsw i32 53, %136, !dbg !1845
  br label %174, !dbg !1846

142:                                              ; preds = %135
  %143 = add nuw nsw i32 %136, -1074, !dbg !1847
  %144 = shl nuw nsw i32 %137, 5, !dbg !1849
  %145 = zext nneg i32 %137 to i64, !dbg !1850
  %146 = getelementptr i32, ptr %10, i64 %145, !dbg !1850
  %147 = getelementptr i8, ptr %146, i64 -4, !dbg !1850
  %148 = load i32, ptr %147, align 4, !dbg !1850, !tbaa !202
    #dbg_value(i32 %148, !1460, !DIExpression(), !1851)
    #dbg_value(i32 0, !1465, !DIExpression(), !1851)
  %149 = icmp ult i32 %148, 65536, !dbg !1853
  %150 = shl nuw i32 %148, 16
  %151 = select i1 %149, i32 %150, i32 %148, !dbg !1854
  %152 = select i1 %149, i32 16, i32 0, !dbg !1854
    #dbg_value(i32 %152, !1465, !DIExpression(), !1851)
    #dbg_value(i32 %151, !1460, !DIExpression(), !1851)
  %153 = icmp ult i32 %151, 16777216, !dbg !1855
  %154 = or disjoint i32 %152, 8, !dbg !1856
  %155 = shl nuw i32 %151, 8, !dbg !1856
  %156 = select i1 %153, i32 %155, i32 %151, !dbg !1856
  %157 = select i1 %153, i32 %154, i32 %152, !dbg !1856
    #dbg_value(i32 %157, !1465, !DIExpression(), !1851)
    #dbg_value(i32 %156, !1460, !DIExpression(), !1851)
  %158 = icmp ult i32 %156, 268435456, !dbg !1857
  %159 = or disjoint i32 %157, 4, !dbg !1858
  %160 = shl nuw i32 %156, 4, !dbg !1858
  %161 = select i1 %158, i32 %160, i32 %156, !dbg !1858
  %162 = select i1 %158, i32 %159, i32 %157, !dbg !1858
    #dbg_value(i32 %162, !1465, !DIExpression(), !1851)
    #dbg_value(i32 %161, !1460, !DIExpression(), !1851)
  %163 = icmp ult i32 %161, 1073741824, !dbg !1859
  %164 = or disjoint i32 %162, 2, !dbg !1860
  %165 = shl nuw i32 %161, 2, !dbg !1860
  %166 = select i1 %163, i32 %165, i32 %161, !dbg !1860
  %167 = select i1 %163, i32 %164, i32 %162, !dbg !1860
    #dbg_value(i32 %167, !1465, !DIExpression(), !1851)
    #dbg_value(i32 %166, !1460, !DIExpression(), !1851)
  %168 = add nuw nsw i32 %167, 1, !dbg !1861
  %169 = icmp ult i32 %166, 1073741824, !dbg !1861
  %170 = select i1 %169, i32 32, i32 %168, !dbg !1861
  %171 = icmp slt i32 %166, 0, !dbg !1861
  %172 = select i1 %171, i32 %167, i32 %170, !dbg !1861
  %173 = sub nuw nsw i32 %144, %172, !dbg !1862
  br label %174

174:                                              ; preds = %142, %138
  %175 = phi i32 [ %143, %142 ], [ %140, %138 ], !dbg !1863
  %176 = phi i32 [ %173, %142 ], [ %141, %138 ], !dbg !1863
  store i32 %175, ptr %1, align 4, !dbg !1863, !tbaa !202
  store i32 %176, ptr %2, align 4, !dbg !1863, !tbaa !202
  br label %177, !dbg !1864

177:                                              ; preds = %3, %174
  ret ptr %4, !dbg !1865
}

; Function Attrs: nounwind sspstrong uwtable(sync)
define internal fastcc ptr @pow5mult(ptr noundef captures(address, ret: address, provenance) %0, i32 noundef range(i32 1, -2147483648) %1) unnamed_addr #2 !dbg !90 {
    #dbg_value(ptr %0, !94, !DIExpression(), !1866)
    #dbg_value(i32 %1, !95, !DIExpression(), !1866)
  %3 = and i32 %1, 3, !dbg !1867
    #dbg_value(i32 %3, !99, !DIExpression(), !1866)
  %4 = icmp eq i32 %3, 0, !dbg !1869
  br i1 %4, label %12, label %5, !dbg !1869

5:                                                ; preds = %2
  %6 = add nsw i32 %3, -1, !dbg !1870
  %7 = zext nneg i32 %6 to i64, !dbg !1872
  %8 = getelementptr [3 x i32], ptr @pow5mult.p05, i64 0, i64 %7, !dbg !1872
  %9 = load i32, ptr %8, align 4, !dbg !1872, !tbaa !202
  %10 = tail call fastcc ptr @multadd(ptr noundef %0, i32 noundef %9, i32 noundef 0), !dbg !1873
    #dbg_value(ptr %10, !94, !DIExpression(), !1866)
  %11 = icmp eq ptr %10, null, !dbg !1874
  br i1 %11, label %83, label %12, !dbg !1876

12:                                               ; preds = %5, %2
  %13 = phi ptr [ %0, %2 ], [ %10, %5 ]
    #dbg_value(ptr %13, !94, !DIExpression(), !1866)
  %14 = lshr i32 %1, 2, !dbg !1877
    #dbg_value(i32 %14, !95, !DIExpression(), !1866)
  %15 = icmp samesign ult i32 %1, 4, !dbg !1877
  br i1 %15, label %83, label %16, !dbg !1879

16:                                               ; preds = %12
    #dbg_value(ptr @p5s, !1880, !DIExpression(), !1887)
    #dbg_value(i32 5, !1886, !DIExpression(), !1887)
  %17 = load atomic i64, ptr @p5s seq_cst, align 8, !dbg !1889
  %18 = inttoptr i64 %17 to ptr, !dbg !1889
    #dbg_value(ptr %18, !97, !DIExpression(), !1866)
  %19 = icmp eq i64 %17, 0, !dbg !1890
  br i1 %19, label %20, label %42, !dbg !1890

20:                                               ; preds = %16
    #dbg_value(ptr null, !100, !DIExpression(), !1891)
    #dbg_value(ptr @p5s, !1880, !DIExpression(), !1892)
    #dbg_value(i32 5, !1886, !DIExpression(), !1892)
  %21 = load atomic i64, ptr @p5s seq_cst, align 8, !dbg !1895
  %22 = inttoptr i64 %21 to ptr, !dbg !1895
    #dbg_value(ptr %22, !97, !DIExpression(), !1866)
  %23 = icmp eq i64 %21, 0, !dbg !1896
  br i1 %23, label %24, label %42, !dbg !1896

24:                                               ; preds = %20
    #dbg_value(i32 625, !1198, !DIExpression(), !1897)
    #dbg_value(i32 1, !1103, !DIExpression(), !1899)
    #dbg_value(i32 2, !1108, !DIExpression(), !1899)
  %25 = tail call dereferenceable_or_null(36) ptr @malloc(i64 noundef 36) #25, !dbg !1901
    #dbg_value(ptr %25, !1109, !DIExpression(), !1899)
  %26 = icmp eq ptr %25, null, !dbg !1902
  br i1 %26, label %33, label %27, !dbg !1903

27:                                               ; preds = %24
  %28 = getelementptr i8, ptr %25, i64 8, !dbg !1904
    #dbg_value(ptr %25, !1201, !DIExpression(), !1897)
  %29 = getelementptr i8, ptr %25, i64 24, !dbg !1905
  store i32 625, ptr %29, align 8, !dbg !1906, !tbaa !202
  store <4 x i32> <i32 1, i32 2, i32 0, i32 1>, ptr %28, align 8, !dbg !1907, !tbaa !202
    #dbg_value(ptr %25, !97, !DIExpression(), !1866)
  store ptr null, ptr %25, align 8, !dbg !1908, !tbaa !1910
    #dbg_value(ptr @p5s, !1911, !DIExpression(), !1925)
    #dbg_value(ptr null, !1916, !DIExpression(), !1925)
    #dbg_value(ptr %25, !1917, !DIExpression(), !1925)
    #dbg_value(i32 5, !1918, !DIExpression(), !1925)
    #dbg_value(i32 5, !1919, !DIExpression(), !1925)
  %30 = ptrtoint ptr %25 to i64, !dbg !1927
    #dbg_value(i64 %30, !1920, !DIExpression(), !1925)
    #dbg_value(i64 0, !1921, !DIExpression(), !1925)
    #dbg_value(ptr @p5s, !1922, !DIExpression(), !1925)
    #dbg_value(ptr @p5s, !1928, !DIExpression(), !1937)
    #dbg_value(i64 0, !1933, !DIExpression(), !1937)
    #dbg_value(i64 %30, !1934, !DIExpression(), !1937)
    #dbg_value(i32 5, !1935, !DIExpression(), !1937)
    #dbg_value(i32 5, !1936, !DIExpression(), !1937)
  %31 = cmpxchg volatile ptr @p5s, i64 0, i64 %30 seq_cst seq_cst, align 8, !dbg !1939
    #dbg_value(i64 poison, !1933, !DIExpression(), !1937)
    #dbg_value(i64 poison, !1924, !DIExpression(), !1925)
    #dbg_value(i64 poison, !100, !DIExpression(), !1891)
  %32 = extractvalue { i64, i1 } %31, 1, !dbg !1940
  br i1 %32, label %42, label %35, !dbg !1940, !prof !1942

33:                                               ; preds = %24
    #dbg_value(ptr %25, !97, !DIExpression(), !1866)
    #dbg_value(ptr null, !100, !DIExpression(), !1891)
    #dbg_value(ptr poison, !1238, !DIExpression(), !1943)
    #dbg_value(ptr %13, !1244, !DIExpression(), !1943)
    #dbg_value(ptr null, !94, !DIExpression(), !1866)
  %34 = icmp eq ptr %13, null, !dbg !1947
  br i1 %34, label %83, label %81, !dbg !1947

35:                                               ; preds = %73, %27
  %36 = phi { i64, i1 } [ %31, %27 ], [ %75, %73 ]
  %37 = phi ptr [ %25, %27 ], [ %71, %73 ]
  %38 = phi ptr [ %13, %27 ], [ %59, %73 ]
  %39 = phi i32 [ %14, %27 ], [ %60, %73 ]
  %40 = extractvalue { i64, i1 } %36, 0, !dbg !1948
  %41 = inttoptr i64 %40 to ptr, !dbg !1950
  tail call void @free(ptr noundef nonnull %37), !dbg !1951
  br label %42, !dbg !1952

42:                                               ; preds = %27, %20, %16, %35
  %43 = phi ptr [ %38, %35 ], [ %13, %16 ], [ %13, %20 ], [ %13, %27 ]
  %44 = phi ptr [ %41, %35 ], [ %18, %16 ], [ %22, %20 ], [ %25, %27 ]
  %45 = phi i32 [ %39, %35 ], [ %14, %16 ], [ %14, %20 ], [ %14, %27 ]
  br label %46, !dbg !1952

46:                                               ; preds = %77, %42
  %47 = phi ptr [ %43, %42 ], [ %59, %77 ]
  %48 = phi ptr [ %44, %42 ], [ %78, %77 ], !dbg !1866
  %49 = phi i32 [ %45, %42 ], [ %60, %77 ], !dbg !1866
    #dbg_value(ptr %48, !97, !DIExpression(), !1866)
    #dbg_value(ptr %47, !94, !DIExpression(), !1866)
    #dbg_value(i32 %49, !95, !DIExpression(), !1866)
  %50 = and i32 %49, 1, !dbg !1952
  %51 = icmp eq i32 %50, 0, !dbg !1952
  br i1 %51, label %58, label %52, !dbg !1952

52:                                               ; preds = %46
  %53 = tail call fastcc ptr @mult(ptr noundef %47, ptr noundef nonnull %48), !dbg !1954
    #dbg_value(ptr %53, !96, !DIExpression(), !1866)
    #dbg_value(ptr poison, !1238, !DIExpression(), !1956)
    #dbg_value(ptr %47, !1244, !DIExpression(), !1956)
    #dbg_value(ptr null, !94, !DIExpression(), !1866)
  %54 = icmp eq ptr %47, null, !dbg !1958
  br i1 %54, label %56, label %55, !dbg !1958

55:                                               ; preds = %52
  tail call void @free(ptr noundef nonnull %47), !dbg !1959
  br label %56, !dbg !1959

56:                                               ; preds = %52, %55
    #dbg_value(ptr %53, !94, !DIExpression(), !1866)
  %57 = icmp eq ptr %53, null, !dbg !1960
  br i1 %57, label %83, label %58, !dbg !1962

58:                                               ; preds = %56, %46
  %59 = phi ptr [ %47, %46 ], [ %53, %56 ]
    #dbg_value(ptr %59, !94, !DIExpression(), !1866)
  %60 = lshr i32 %49, 1, !dbg !1963
    #dbg_value(i32 %60, !95, !DIExpression(), !1866)
  %61 = icmp samesign ult i32 %49, 2, !dbg !1963
  br i1 %61, label %83, label %62, !dbg !1965

62:                                               ; preds = %58
    #dbg_value(ptr %48, !1880, !DIExpression(), !1966)
    #dbg_value(i32 5, !1886, !DIExpression(), !1966)
  %63 = load atomic i64, ptr %48 seq_cst, align 8, !dbg !1968
  %64 = inttoptr i64 %63 to ptr, !dbg !1968
    #dbg_value(ptr %64, !98, !DIExpression(), !1866)
  %65 = icmp eq i64 %63, 0, !dbg !1969
  br i1 %65, label %66, label %77, !dbg !1969

66:                                               ; preds = %62
    #dbg_value(ptr null, !103, !DIExpression(), !1970)
    #dbg_value(ptr %48, !1880, !DIExpression(), !1971)
    #dbg_value(i32 5, !1886, !DIExpression(), !1971)
  %67 = load atomic i64, ptr %48 seq_cst, align 8, !dbg !1974
  %68 = inttoptr i64 %67 to ptr, !dbg !1974
    #dbg_value(ptr %68, !98, !DIExpression(), !1866)
  %69 = icmp eq i64 %67, 0, !dbg !1975
  br i1 %69, label %70, label %77, !dbg !1975

70:                                               ; preds = %66
  %71 = tail call fastcc ptr @mult(ptr noundef nonnull %48, ptr noundef nonnull %48), !dbg !1975
    #dbg_value(ptr %71, !98, !DIExpression(), !1866)
  %72 = icmp eq ptr %71, null, !dbg !1975
  br i1 %72, label %79, label %73, !dbg !1975

73:                                               ; preds = %70
  store ptr null, ptr %71, align 8, !dbg !1976, !tbaa !1910
    #dbg_value(ptr %48, !1911, !DIExpression(), !1978)
    #dbg_value(ptr null, !1916, !DIExpression(), !1978)
    #dbg_value(ptr %71, !1917, !DIExpression(), !1978)
    #dbg_value(i32 5, !1918, !DIExpression(), !1978)
    #dbg_value(i32 5, !1919, !DIExpression(), !1978)
  %74 = ptrtoint ptr %71 to i64, !dbg !1980
    #dbg_value(i64 %74, !1920, !DIExpression(), !1978)
    #dbg_value(i64 0, !1921, !DIExpression(), !1978)
    #dbg_value(ptr %48, !1922, !DIExpression(), !1978)
    #dbg_value(ptr %48, !1928, !DIExpression(), !1981)
    #dbg_value(i64 0, !1933, !DIExpression(), !1981)
    #dbg_value(i64 %74, !1934, !DIExpression(), !1981)
    #dbg_value(i32 5, !1935, !DIExpression(), !1981)
    #dbg_value(i32 5, !1936, !DIExpression(), !1981)
  %75 = cmpxchg volatile ptr %48, i64 0, i64 %74 seq_cst seq_cst, align 8, !dbg !1983
    #dbg_value(i64 poison, !1933, !DIExpression(), !1981)
    #dbg_value(i64 poison, !1924, !DIExpression(), !1978)
    #dbg_value(ptr %71, !98, !DIExpression(), !1866)
    #dbg_value(i64 poison, !103, !DIExpression(), !1970)
  %76 = extractvalue { i64, i1 } %75, 1, !dbg !1984
  br i1 %76, label %77, label %35, !dbg !1984, !prof !1942

77:                                               ; preds = %73, %66, %62
  %78 = phi ptr [ %71, %73 ], [ %68, %66 ], [ %64, %62 ]
  br label %46, !dbg !1952

79:                                               ; preds = %70
    #dbg_value(ptr poison, !98, !DIExpression(), !1866)
    #dbg_value(ptr null, !103, !DIExpression(), !1970)
    #dbg_value(ptr poison, !1238, !DIExpression(), !1986)
    #dbg_value(ptr %59, !1244, !DIExpression(), !1986)
    #dbg_value(ptr null, !94, !DIExpression(), !1866)
  %80 = icmp eq ptr %59, null, !dbg !1990
  br i1 %80, label %83, label %81, !dbg !1990

81:                                               ; preds = %79, %33
  %82 = phi ptr [ %13, %33 ], [ %59, %79 ]
  tail call void @free(ptr noundef nonnull %82), !dbg !1951
  br label %83, !dbg !1991

83:                                               ; preds = %58, %56, %81, %79, %33, %12, %5
  %84 = phi ptr [ null, %5 ], [ %13, %12 ], [ null, %33 ], [ null, %79 ], [ null, %81 ], [ %59, %58 ], [ null, %56 ]
  ret ptr %84, !dbg !1991
}

; Function Attrs: nofree nounwind sspstrong memory(readwrite, argmem: read) uwtable(sync)
define internal fastcc noundef ptr @mult(ptr noundef readonly captures(address) %0, ptr noundef readonly captures(address) %1) unnamed_addr #13 !dbg !1992 {
    #dbg_value(ptr %0, !1996, !DIExpression(), !2013)
    #dbg_value(ptr %1, !1997, !DIExpression(), !2013)
  %3 = getelementptr i8, ptr %0, i64 24, !dbg !2014
  %4 = load i32, ptr %3, align 8, !dbg !2014, !tbaa !202
  %5 = icmp eq i32 %4, 0, !dbg !2014
  br i1 %5, label %6, label %10, !dbg !2014

6:                                                ; preds = %2
  %7 = getelementptr i8, ptr %0, i64 20, !dbg !2014
  %8 = load i32, ptr %7, align 4, !dbg !2014, !tbaa !1188
  %9 = icmp slt i32 %8, 2, !dbg !2014
  br i1 %9, label %18, label %10, !dbg !2016

10:                                               ; preds = %6, %2
  %11 = getelementptr i8, ptr %1, i64 24, !dbg !2017
  %12 = load i32, ptr %11, align 8, !dbg !2017, !tbaa !202
  %13 = icmp eq i32 %12, 0, !dbg !2017
  %14 = getelementptr i8, ptr %1, i64 20
  %15 = load i32, ptr %14, align 4, !dbg !2013, !tbaa !1188
  %16 = icmp slt i32 %15, 2, !dbg !2017
  %17 = select i1 %13, i1 %16, i1 false, !dbg !2017
  br i1 %17, label %18, label %24, !dbg !2017

18:                                               ; preds = %10, %6
    #dbg_value(i32 0, !1103, !DIExpression(), !2018)
    #dbg_value(i32 1, !1108, !DIExpression(), !2018)
  %19 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #25, !dbg !2021
    #dbg_value(ptr %19, !1109, !DIExpression(), !2018)
  %20 = icmp eq ptr %19, null, !dbg !2022
  br i1 %20, label %119, label %21, !dbg !2023

21:                                               ; preds = %18
  %22 = getelementptr i8, ptr %19, i64 8, !dbg !2024
    #dbg_value(ptr %19, !1998, !DIExpression(), !2013)
  store <4 x i32> <i32 0, i32 1, i32 0, i32 1>, ptr %22, align 8, !dbg !2025, !tbaa !202
  %23 = getelementptr i8, ptr %19, i64 24, !dbg !2026
  store i32 0, ptr %23, align 8, !dbg !2027, !tbaa !202
  br label %119, !dbg !2028

24:                                               ; preds = %10
  %25 = getelementptr i8, ptr %0, i64 20, !dbg !2029
  %26 = load i32, ptr %25, align 4, !dbg !2029, !tbaa !1188
  %27 = icmp slt i32 %26, %15, !dbg !2031
  %28 = select i1 %27, ptr %0, ptr %1, !dbg !2031
  %29 = select i1 %27, ptr %1, ptr %0, !dbg !2031
    #dbg_value(ptr %29, !1996, !DIExpression(), !2013)
    #dbg_value(ptr %28, !1997, !DIExpression(), !2013)
  %30 = getelementptr i8, ptr %29, i64 8, !dbg !2032
  %31 = load i32, ptr %30, align 8, !dbg !2032, !tbaa !1123
    #dbg_value(i32 %31, !1999, !DIExpression(), !2013)
  %32 = getelementptr i8, ptr %29, i64 20, !dbg !2033
  %33 = load i32, ptr %32, align 4, !dbg !2033, !tbaa !1188
    #dbg_value(i32 %33, !2000, !DIExpression(), !2013)
  %34 = getelementptr i8, ptr %28, i64 20, !dbg !2034
  %35 = load i32, ptr %34, align 4, !dbg !2034, !tbaa !1188
    #dbg_value(i32 %35, !2001, !DIExpression(), !2013)
  %36 = add i32 %35, %33, !dbg !2035
    #dbg_value(i32 %36, !2002, !DIExpression(), !2013)
  %37 = getelementptr i8, ptr %29, i64 12, !dbg !2036
  %38 = load i32, ptr %37, align 4, !dbg !2036, !tbaa !1128
  %39 = icmp sgt i32 %36, %38, !dbg !2038
  %40 = zext i1 %39 to i32, !dbg !2038
  %41 = add i32 %31, %40, !dbg !2038
    #dbg_value(i32 %41, !1999, !DIExpression(), !2013)
    #dbg_value(i32 %41, !1103, !DIExpression(), !2039)
  %42 = shl nuw i32 1, %41, !dbg !2041
    #dbg_value(i32 %42, !1108, !DIExpression(), !2039)
  %43 = add i32 %42, -1, !dbg !2042
  %44 = zext nneg i32 %43 to i64, !dbg !2043
  %45 = shl nuw nsw i64 %44, 2, !dbg !2044
  %46 = add nuw nsw i64 %45, 32, !dbg !2045
  %47 = tail call ptr @malloc(i64 noundef %46) #25, !dbg !2046
    #dbg_value(ptr %47, !1109, !DIExpression(), !2039)
  %48 = ptrtoint ptr %47 to i64, !dbg !2047
  %49 = icmp eq ptr %47, null, !dbg !2047
  br i1 %49, label %119, label %50, !dbg !2048

50:                                               ; preds = %24
  %51 = getelementptr i8, ptr %47, i64 8, !dbg !2049
  store i32 %41, ptr %51, align 8, !dbg !2050, !tbaa !1123
  %52 = getelementptr i8, ptr %47, i64 12, !dbg !2051
  store i32 %42, ptr %52, align 4, !dbg !2052, !tbaa !1128
  %53 = getelementptr i8, ptr %47, i64 20, !dbg !2053
  %54 = getelementptr i8, ptr %47, i64 16, !dbg !2054
  store <2 x i32> zeroinitializer, ptr %54, align 8, !dbg !2055, !tbaa !202
    #dbg_value(ptr %47, !1998, !DIExpression(), !2013)
  %55 = getelementptr i8, ptr %47, i64 24, !dbg !2056
    #dbg_value(ptr %55, !2003, !DIExpression(), !2013)
  %56 = sext i32 %36 to i64, !dbg !2058
  %57 = getelementptr i32, ptr %55, i64 %56, !dbg !2058
    #dbg_value(ptr %57, !2004, !DIExpression(), !2013)
  %58 = icmp ult ptr %55, %57, !dbg !2059
  br i1 %58, label %59, label %69, !dbg !2061

59:                                               ; preds = %50
  %60 = shl nsw i64 %56, 2, !dbg !2061
  %61 = add i64 %60, %48, !dbg !2061
  %62 = add i64 %61, 24, !dbg !2061
  %63 = add i64 %48, 28, !dbg !2061
  %64 = tail call i64 @llvm.umax.i64(i64 %62, i64 %63), !dbg !2061
  %65 = add i64 %64, -25, !dbg !2061
  %66 = sub i64 %65, %48, !dbg !2061
  %67 = and i64 %66, -4, !dbg !2061
  %68 = add i64 %67, 4, !dbg !2061
  tail call void @llvm.memset.p0.i64(ptr align 4 %55, i8 0, i64 %68, i1 false), !dbg !2062, !tbaa !202
    #dbg_value(ptr poison, !2003, !DIExpression(), !2013)
  br label %69, !dbg !2063

69:                                               ; preds = %59, %50
  %70 = getelementptr i8, ptr %29, i64 24, !dbg !2063
    #dbg_value(ptr %70, !2004, !DIExpression(), !2013)
  %71 = sext i32 %33 to i64, !dbg !2064
  %72 = getelementptr i32, ptr %70, i64 %71, !dbg !2064
    #dbg_value(ptr %72, !2005, !DIExpression(), !2013)
  %73 = getelementptr i8, ptr %28, i64 24, !dbg !2065
    #dbg_value(ptr %73, !2006, !DIExpression(), !2013)
  %74 = sext i32 %35 to i64, !dbg !2066
  %75 = getelementptr i32, ptr %73, i64 %74, !dbg !2066
    #dbg_value(ptr %75, !2007, !DIExpression(), !2013)
    #dbg_value(ptr %55, !2009, !DIExpression(), !2013)
  %76 = icmp ult ptr %73, %75, !dbg !2067
  br i1 %76, label %79, label %77, !dbg !2070

77:                                               ; preds = %105, %69
    #dbg_value(ptr %57, !2008, !DIExpression(), !2013)
    #dbg_value(i32 %36, !2002, !DIExpression(), !2013)
  %78 = icmp sgt i32 %36, 0, !dbg !2071
  br i1 %78, label %108, label %117, !dbg !2074

79:                                               ; preds = %69, %105
  %80 = phi ptr [ %106, %105 ], [ %55, %69 ]
  %81 = phi ptr [ %82, %105 ], [ %73, %69 ]
    #dbg_value(ptr %80, !2009, !DIExpression(), !2013)
    #dbg_value(ptr %81, !2006, !DIExpression(), !2013)
  %82 = getelementptr i8, ptr %81, i64 4, !dbg !2075
    #dbg_value(ptr %82, !2006, !DIExpression(), !2013)
  %83 = load i32, ptr %81, align 4, !dbg !2078, !tbaa !202
    #dbg_value(i32 %83, !2010, !DIExpression(), !2013)
  %84 = icmp eq i32 %83, 0, !dbg !2079
  br i1 %84, label %105, label %85, !dbg !2079

85:                                               ; preds = %79
  %86 = zext i32 %83 to i64
  br label %87, !dbg !2080

87:                                               ; preds = %85, %87
  %88 = phi ptr [ %91, %87 ], [ %70, %85 ], !dbg !2082
  %89 = phi ptr [ %101, %87 ], [ %80, %85 ], !dbg !2082
  %90 = phi i64 [ %99, %87 ], [ 0, %85 ], !dbg !2082
    #dbg_value(i64 %90, !2011, !DIExpression(), !2013)
    #dbg_value(ptr %89, !2008, !DIExpression(), !2013)
    #dbg_value(ptr %88, !2003, !DIExpression(), !2013)
  %91 = getelementptr i8, ptr %88, i64 4, !dbg !2083
    #dbg_value(ptr %91, !2003, !DIExpression(), !2013)
  %92 = load i32, ptr %88, align 4, !dbg !2085, !tbaa !202
  %93 = zext i32 %92 to i64, !dbg !2085
  %94 = mul nuw i64 %93, %86, !dbg !2086
  %95 = load i32, ptr %89, align 4, !dbg !2087, !tbaa !202
  %96 = zext i32 %95 to i64, !dbg !2087
  %97 = add nuw nsw i64 %90, %96, !dbg !2088
  %98 = add nuw i64 %97, %94, !dbg !2089
    #dbg_value(i64 %98, !2012, !DIExpression(), !2013)
  %99 = lshr i64 %98, 32, !dbg !2090
    #dbg_value(i64 %99, !2011, !DIExpression(), !2013)
  %100 = trunc i64 %98 to i32, !dbg !2091
  %101 = getelementptr i8, ptr %89, i64 4, !dbg !2092
    #dbg_value(ptr %101, !2008, !DIExpression(), !2013)
  store i32 %100, ptr %89, align 4, !dbg !2093, !tbaa !202
  %102 = icmp ult ptr %91, %72, !dbg !2094
  br i1 %102, label %87, label %103, !dbg !2095, !llvm.loop !2096

103:                                              ; preds = %87
  %104 = trunc nuw i64 %99 to i32, !dbg !2098
  store i32 %104, ptr %101, align 4, !dbg !2099, !tbaa !202
  br label %105, !dbg !2100

105:                                              ; preds = %79, %103
  %106 = getelementptr i8, ptr %80, i64 4, !dbg !2101
    #dbg_value(ptr %106, !2009, !DIExpression(), !2013)
    #dbg_value(ptr %82, !2006, !DIExpression(), !2013)
  %107 = icmp ult ptr %82, %75, !dbg !2067
  br i1 %107, label %79, label %77, !dbg !2070, !llvm.loop !2102

108:                                              ; preds = %77, %114
  %109 = phi ptr [ %111, %114 ], [ %57, %77 ]
  %110 = phi i32 [ %115, %114 ], [ %36, %77 ]
    #dbg_value(ptr %109, !2008, !DIExpression(), !2013)
    #dbg_value(i32 %110, !2002, !DIExpression(), !2013)
  %111 = getelementptr i8, ptr %109, i64 -4, !dbg !2104
    #dbg_value(ptr %111, !2008, !DIExpression(), !2013)
  %112 = load i32, ptr %111, align 4, !dbg !2105, !tbaa !202
  %113 = icmp eq i32 %112, 0, !dbg !2106
  br i1 %113, label %114, label %117, !dbg !2107

114:                                              ; preds = %108
  %115 = add nsw i32 %110, -1, !dbg !2108
    #dbg_value(ptr %111, !2008, !DIExpression(), !2013)
    #dbg_value(i32 %115, !2002, !DIExpression(), !2013)
  %116 = icmp sgt i32 %110, 1, !dbg !2071
  br i1 %116, label %108, label %117, !dbg !2074, !llvm.loop !2109

117:                                              ; preds = %108, %114, %77
  %118 = phi i32 [ %36, %77 ], [ 0, %114 ], [ %110, %108 ], !dbg !2013
  store i32 %118, ptr %53, align 4, !dbg !2111, !tbaa !1188
  br label %119, !dbg !2112

119:                                              ; preds = %24, %18, %117, %21
  %120 = phi ptr [ %47, %117 ], [ %19, %21 ], [ null, %18 ], [ null, %24 ], !dbg !2013
  ret ptr %120, !dbg !2113
}

; Function Attrs: nounwind sspstrong uwtable(sync)
define internal fastcc noundef ptr @lshift(ptr noundef %0, i32 noundef range(i32 1, -2147483648) %1) unnamed_addr #2 !dbg !2114 {
    #dbg_value(ptr %0, !2116, !DIExpression(), !2127)
    #dbg_value(i32 %1, !2117, !DIExpression(), !2127)
  %3 = ptrtoint ptr %0 to i64, !dbg !2128
  %4 = getelementptr i8, ptr %0, i64 24, !dbg !2128
  %5 = load i32, ptr %4, align 8, !dbg !2128, !tbaa !202
  %6 = icmp eq i32 %5, 0, !dbg !2128
  %7 = getelementptr i8, ptr %0, i64 20
  %8 = load i32, ptr %7, align 4, !dbg !2127, !tbaa !1188
  %9 = icmp slt i32 %8, 2, !dbg !2128
  %10 = select i1 %6, i1 %9, i1 false, !dbg !2128
  br i1 %10, label %85, label %11, !dbg !2128

11:                                               ; preds = %2
  %12 = lshr i32 %1, 5, !dbg !2130
    #dbg_value(i32 %12, !2120, !DIExpression(), !2127)
  %13 = getelementptr i8, ptr %0, i64 8, !dbg !2131
  %14 = load i32, ptr %13, align 8, !dbg !2131, !tbaa !1123
    #dbg_value(i32 %14, !2119, !DIExpression(), !2127)
  %15 = add i32 %8, %12, !dbg !2132
  %16 = add i32 %15, 1, !dbg !2133
    #dbg_value(i32 %16, !2121, !DIExpression(), !2127)
  %17 = getelementptr i8, ptr %0, i64 12, !dbg !2134
  %18 = load i32, ptr %17, align 4, !dbg !2134, !tbaa !1128
    #dbg_value(i32 %18, !2118, !DIExpression(), !2127)
  %19 = icmp sgt i32 %16, %18, !dbg !2136
  br i1 %19, label %20, label %26, !dbg !2138

20:                                               ; preds = %11, %20
  %21 = phi i32 [ %24, %20 ], [ %18, %11 ]
  %22 = phi i32 [ %23, %20 ], [ %14, %11 ]
    #dbg_value(i32 %21, !2118, !DIExpression(), !2127)
    #dbg_value(i32 %22, !2119, !DIExpression(), !2127)
  %23 = add i32 %22, 1, !dbg !2139
    #dbg_value(i32 %23, !2119, !DIExpression(), !2127)
  %24 = shl i32 %21, 1, !dbg !2140
    #dbg_value(i32 %24, !2118, !DIExpression(), !2127)
  %25 = icmp sgt i32 %16, %24, !dbg !2136
  br i1 %25, label %20, label %26, !dbg !2138, !llvm.loop !2141

26:                                               ; preds = %20, %11
  %27 = phi i32 [ %14, %11 ], [ %23, %20 ], !dbg !2127
    #dbg_value(i32 %27, !1103, !DIExpression(), !2143)
  %28 = shl nuw i32 1, %27, !dbg !2145
    #dbg_value(i32 %28, !1108, !DIExpression(), !2143)
  %29 = add i32 %28, -1, !dbg !2146
  %30 = zext nneg i32 %29 to i64, !dbg !2147
  %31 = shl nuw nsw i64 %30, 2, !dbg !2148
  %32 = add nuw nsw i64 %31, 32, !dbg !2149
  %33 = tail call ptr @malloc(i64 noundef %32) #25, !dbg !2150
    #dbg_value(ptr %33, !1109, !DIExpression(), !2143)
  %34 = icmp eq ptr %33, null, !dbg !2151
  br i1 %34, label %83, label %35, !dbg !2152

35:                                               ; preds = %26
  %36 = getelementptr i8, ptr %33, i64 8, !dbg !2153
  store i32 %27, ptr %36, align 8, !dbg !2154, !tbaa !1123
  %37 = getelementptr i8, ptr %33, i64 12, !dbg !2155
  store i32 %28, ptr %37, align 4, !dbg !2156, !tbaa !1128
  %38 = getelementptr i8, ptr %33, i64 20, !dbg !2157
  %39 = getelementptr i8, ptr %33, i64 16, !dbg !2158
  store i32 0, ptr %39, align 8, !dbg !2159, !tbaa !1286
    #dbg_value(ptr %33, !2122, !DIExpression(), !2127)
  %40 = getelementptr i8, ptr %33, i64 24, !dbg !2160
    #dbg_value(ptr %40, !2124, !DIExpression(), !2127)
    #dbg_value(i32 0, !2118, !DIExpression(), !2127)
  %41 = icmp samesign ult i32 %1, 32, !dbg !2161
  br i1 %41, label %49, label %42, !dbg !2164

42:                                               ; preds = %35
  %43 = add nsw i32 %12, -1, !dbg !2164
  %44 = zext i32 %43 to i64, !dbg !2164
  %45 = shl nuw nsw i64 %44, 2, !dbg !2164
  %46 = add nuw nsw i64 %45, 4, !dbg !2164
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(1) %40, i8 0, i64 %46, i1 false), !dbg !2165, !tbaa !202
    #dbg_value(ptr poison, !2124, !DIExpression(), !2127)
    #dbg_value(i32 poison, !2118, !DIExpression(), !2127)
  %47 = getelementptr i8, ptr %33, i64 %45, !dbg !2164
  %48 = getelementptr i8, ptr %47, i64 28, !dbg !2164
  br label %49, !dbg !2166

49:                                               ; preds = %42, %35
  %50 = phi ptr [ %40, %35 ], [ %48, %42 ], !dbg !2127
    #dbg_value(ptr %4, !2123, !DIExpression(), !2127)
  %51 = sext i32 %8 to i64, !dbg !2166
  %52 = getelementptr i32, ptr %4, i64 %51, !dbg !2166
    #dbg_value(ptr %52, !2125, !DIExpression(), !2127)
  %53 = and i32 %1, 31, !dbg !2167
    #dbg_value(i32 %53, !2117, !DIExpression(), !2127)
  %54 = icmp eq i32 %53, 0, !dbg !2167
  br i1 %54, label %55, label %65, !dbg !2167

55:                                               ; preds = %49
  %56 = shl nsw i64 %51, 2, !dbg !2169
  %57 = add i64 %56, %3, !dbg !2169
  %58 = add i64 %57, 24, !dbg !2169
  %59 = add i64 %3, 28, !dbg !2169
  %60 = tail call i64 @llvm.umax.i64(i64 %58, i64 %59), !dbg !2169
  %61 = add i64 %60, -25, !dbg !2169
  %62 = sub i64 %61, %3, !dbg !2169
  %63 = and i64 %62, -4, !dbg !2169
  %64 = add i64 %63, 4, !dbg !2169
  tail call void @llvm.memcpy.p0.p0.i64(ptr align 4 %50, ptr nonnull align 4 %4, i64 %64, i1 false), !dbg !2170, !tbaa !202
    #dbg_value(ptr poison, !2124, !DIExpression(), !2127)
    #dbg_value(ptr poison, !2123, !DIExpression(), !2127)
  br label %81, !dbg !2172

65:                                               ; preds = %49
  %66 = sub nuw nsw i32 32, %53, !dbg !2173
    #dbg_value(i32 %66, !2119, !DIExpression(), !2127)
    #dbg_value(i32 0, !2126, !DIExpression(), !2127)
  br label %67, !dbg !2175

67:                                               ; preds = %67, %65
  %68 = phi ptr [ %4, %65 ], [ %75, %67 ], !dbg !2127
  %69 = phi ptr [ %50, %65 ], [ %74, %67 ], !dbg !2127
  %70 = phi i32 [ 0, %65 ], [ %76, %67 ], !dbg !2176
    #dbg_value(i32 %70, !2126, !DIExpression(), !2127)
    #dbg_value(ptr %69, !2124, !DIExpression(), !2127)
    #dbg_value(ptr %68, !2123, !DIExpression(), !2127)
  %71 = load i32, ptr %68, align 4, !dbg !2177, !tbaa !202
  %72 = shl i32 %71, %53, !dbg !2179
  %73 = or i32 %72, %70, !dbg !2180
  %74 = getelementptr i8, ptr %69, i64 4, !dbg !2181
    #dbg_value(ptr %74, !2124, !DIExpression(), !2127)
  store i32 %73, ptr %69, align 4, !dbg !2182, !tbaa !202
  %75 = getelementptr i8, ptr %68, i64 4, !dbg !2183
    #dbg_value(ptr %75, !2123, !DIExpression(), !2127)
  %76 = lshr i32 %71, %66, !dbg !2184
    #dbg_value(i32 %76, !2126, !DIExpression(), !2127)
  %77 = icmp ult ptr %75, %52, !dbg !2185
  br i1 %77, label %67, label %78, !dbg !2186, !llvm.loop !2187

78:                                               ; preds = %67
  store i32 %76, ptr %74, align 4, !dbg !2189, !tbaa !202
  %79 = icmp eq i32 %76, 0, !dbg !2191
  %80 = select i1 %79, i32 %15, i32 %16, !dbg !2191
  br label %81, !dbg !2191

81:                                               ; preds = %78, %55
  %82 = phi i32 [ %80, %78 ], [ %15, %55 ], !dbg !2127
    #dbg_value(i32 %82, !2121, !DIExpression(), !2127)
  store i32 %82, ptr %38, align 4, !dbg !2192, !tbaa !1188
    #dbg_value(ptr poison, !1238, !DIExpression(), !2193)
    #dbg_value(ptr %0, !1244, !DIExpression(), !2193)
    #dbg_value(ptr null, !2116, !DIExpression(), !2127)
  br label %83, !dbg !2195

83:                                               ; preds = %26, %81
  %84 = phi ptr [ %33, %81 ], [ null, %26 ]
  tail call void @free(ptr noundef nonnull %0), !dbg !2196
  br label %85, !dbg !2197

85:                                               ; preds = %83, %2
  %86 = phi ptr [ %0, %2 ], [ %84, %83 ], !dbg !2127
  ret ptr %86, !dbg !2197
}

; Function Attrs: nofree nounwind sspstrong memory(readwrite, argmem: read) uwtable(sync)
define internal fastcc noalias noundef ptr @diff(ptr noundef readonly captures(address) %0, ptr noundef readonly captures(address) %1) unnamed_addr #13 !dbg !2198 {
    #dbg_value(ptr %0, !2200, !DIExpression(), !2213)
    #dbg_value(ptr %1, !2201, !DIExpression(), !2213)
    #dbg_value(ptr %0, !1288, !DIExpression(), !2214)
    #dbg_value(ptr %1, !1293, !DIExpression(), !2214)
  %3 = getelementptr i8, ptr %0, i64 20, !dbg !2216
  %4 = load i32, ptr %3, align 4, !dbg !2216, !tbaa !1188
    #dbg_value(i32 %4, !1299, !DIExpression(), !2214)
  %5 = getelementptr i8, ptr %1, i64 20, !dbg !2217
  %6 = load i32, ptr %5, align 4, !dbg !2217, !tbaa !1188
    #dbg_value(i32 %6, !1300, !DIExpression(), !2214)
  %7 = sub i32 %4, %6, !dbg !2218
    #dbg_value(i32 %7, !1299, !DIExpression(), !2214)
  %8 = icmp eq i32 %7, 0, !dbg !2218
  br i1 %8, label %9, label %34, !dbg !2218

9:                                                ; preds = %2
  %10 = getelementptr i8, ptr %0, i64 24, !dbg !2219
    #dbg_value(ptr %10, !1296, !DIExpression(), !2214)
  %11 = sext i32 %6 to i64, !dbg !2220
  %12 = getelementptr i32, ptr %10, i64 %11, !dbg !2220
    #dbg_value(ptr %12, !1294, !DIExpression(), !2214)
  %13 = getelementptr i8, ptr %1, i64 24, !dbg !2221
    #dbg_value(ptr %13, !1298, !DIExpression(), !2214)
  %14 = getelementptr i32, ptr %13, i64 %11, !dbg !2222
    #dbg_value(ptr %14, !1297, !DIExpression(), !2214)
  br label %15, !dbg !2223

15:                                               ; preds = %26, %9
  %16 = phi ptr [ %14, %9 ], [ %20, %26 ], !dbg !2214
  %17 = phi ptr [ %12, %9 ], [ %18, %26 ], !dbg !2214
    #dbg_value(ptr %17, !1294, !DIExpression(), !2214)
    #dbg_value(ptr %16, !1297, !DIExpression(), !2214)
  %18 = getelementptr i8, ptr %17, i64 -4, !dbg !2224
    #dbg_value(ptr %18, !1294, !DIExpression(), !2214)
  %19 = load i32, ptr %18, align 4, !dbg !2225, !tbaa !202
  %20 = getelementptr i8, ptr %16, i64 -4, !dbg !2226
    #dbg_value(ptr %20, !1297, !DIExpression(), !2214)
  %21 = load i32, ptr %20, align 4, !dbg !2227, !tbaa !202
  %22 = icmp eq i32 %19, %21, !dbg !2228
  br i1 %22, label %26, label %23, !dbg !2228

23:                                               ; preds = %15
  %24 = icmp ult i32 %19, %21, !dbg !2229
  %25 = select i1 %24, i32 -1, i32 1, !dbg !2230
  br label %34, !dbg !2231

26:                                               ; preds = %15
  %27 = icmp ugt ptr %18, %10, !dbg !2232
  br i1 %27, label %15, label %28, !dbg !2232

28:                                               ; preds = %26
    #dbg_value(i32 0, !2203, !DIExpression(), !2213)
    #dbg_value(i32 0, !1103, !DIExpression(), !2233)
    #dbg_value(i32 1, !1108, !DIExpression(), !2233)
  %29 = tail call dereferenceable_or_null(32) ptr @malloc(i64 noundef 32) #25, !dbg !2237
    #dbg_value(ptr %29, !1109, !DIExpression(), !2233)
  %30 = icmp eq ptr %29, null, !dbg !2238
  br i1 %30, label %108, label %31, !dbg !2239

31:                                               ; preds = %28
  %32 = getelementptr i8, ptr %29, i64 8, !dbg !2240
    #dbg_value(ptr %29, !2202, !DIExpression(), !2213)
  store <4 x i32> <i32 0, i32 1, i32 0, i32 1>, ptr %32, align 8, !dbg !2241, !tbaa !202
  %33 = getelementptr i8, ptr %29, i64 24, !dbg !2242
  store i32 0, ptr %33, align 8, !dbg !2243, !tbaa !202
  br label %108, !dbg !2244

34:                                               ; preds = %23, %2
  %35 = phi i32 [ %7, %2 ], [ %25, %23 ]
    #dbg_value(i32 %35, !2203, !DIExpression(), !2213)
  %36 = icmp slt i32 %35, 0, !dbg !2245
  %37 = select i1 %36, ptr %1, ptr %0
    #dbg_value(ptr %37, !2200, !DIExpression(), !2213)
    #dbg_value(ptr poison, !2201, !DIExpression(), !2213)
    #dbg_value(i32 poison, !2203, !DIExpression(), !2213)
  %38 = getelementptr i8, ptr %37, i64 8, !dbg !2247
  %39 = load i32, ptr %38, align 8, !dbg !2247, !tbaa !1123
    #dbg_value(i32 %39, !1103, !DIExpression(), !2248)
  %40 = shl nuw i32 1, %39, !dbg !2250
    #dbg_value(i32 %40, !1108, !DIExpression(), !2248)
  %41 = add i32 %40, -1, !dbg !2251
  %42 = zext nneg i32 %41 to i64, !dbg !2252
  %43 = shl nuw nsw i64 %42, 2, !dbg !2253
  %44 = add nuw nsw i64 %43, 32, !dbg !2254
  %45 = tail call ptr @malloc(i64 noundef %44) #25, !dbg !2255
    #dbg_value(ptr %45, !1109, !DIExpression(), !2248)
  %46 = icmp eq ptr %45, null, !dbg !2256
  br i1 %46, label %108, label %47, !dbg !2257

47:                                               ; preds = %34
  %48 = select i1 %36, ptr %0, ptr %1
    #dbg_value(ptr %48, !2201, !DIExpression(), !2213)
  %49 = lshr i32 %35, 31
    #dbg_value(i32 %49, !2203, !DIExpression(), !2213)
  %50 = getelementptr i8, ptr %45, i64 8, !dbg !2258
  store i32 %39, ptr %50, align 8, !dbg !2259, !tbaa !1123
  %51 = getelementptr i8, ptr %45, i64 12, !dbg !2260
  store i32 %40, ptr %51, align 4, !dbg !2261, !tbaa !1128
  %52 = getelementptr i8, ptr %45, i64 20, !dbg !2262
  store i32 0, ptr %52, align 4, !dbg !2263, !tbaa !1188
    #dbg_value(ptr %45, !2202, !DIExpression(), !2213)
  %53 = getelementptr i8, ptr %45, i64 16, !dbg !2264
  store i32 %49, ptr %53, align 8, !dbg !2265, !tbaa !1286
  %54 = getelementptr i8, ptr %37, i64 20, !dbg !2266
  %55 = load i32, ptr %54, align 4, !dbg !2266, !tbaa !1188
    #dbg_value(i32 %55, !2204, !DIExpression(), !2213)
  %56 = getelementptr i8, ptr %37, i64 24, !dbg !2267
    #dbg_value(ptr %56, !2206, !DIExpression(), !2213)
    #dbg_value(ptr %83, !2207, !DIExpression(), !2213)
  %57 = getelementptr i8, ptr %48, i64 20, !dbg !2268
  %58 = load i32, ptr %57, align 4, !dbg !2268, !tbaa !1188
    #dbg_value(i32 %58, !2205, !DIExpression(), !2213)
  %59 = getelementptr i8, ptr %48, i64 24, !dbg !2269
    #dbg_value(ptr %59, !2208, !DIExpression(), !2213)
  %60 = sext i32 %58 to i64, !dbg !2270
  %61 = getelementptr i32, ptr %59, i64 %60, !dbg !2270
    #dbg_value(ptr %61, !2209, !DIExpression(), !2213)
  %62 = getelementptr i8, ptr %45, i64 24, !dbg !2271
    #dbg_value(ptr %62, !2210, !DIExpression(), !2213)
    #dbg_value(i64 0, !2211, !DIExpression(), !2213)
  br label %63, !dbg !2272

63:                                               ; preds = %63, %47
  %64 = phi ptr [ %56, %47 ], [ %68, %63 ], !dbg !2213
  %65 = phi ptr [ %59, %47 ], [ %71, %63 ], !dbg !2213
  %66 = phi ptr [ %62, %47 ], [ %79, %63 ], !dbg !2213
  %67 = phi i64 [ 0, %47 ], [ %77, %63 ], !dbg !2213
    #dbg_value(i64 %67, !2211, !DIExpression(), !2213)
    #dbg_value(ptr %66, !2210, !DIExpression(), !2213)
    #dbg_value(ptr %65, !2208, !DIExpression(), !2213)
    #dbg_value(ptr %64, !2206, !DIExpression(), !2213)
  %68 = getelementptr i8, ptr %64, i64 4, !dbg !2273
    #dbg_value(ptr %68, !2206, !DIExpression(), !2213)
  %69 = load i32, ptr %64, align 4, !dbg !2275, !tbaa !202
  %70 = zext i32 %69 to i64, !dbg !2276
  %71 = getelementptr i8, ptr %65, i64 4, !dbg !2277
    #dbg_value(ptr %71, !2208, !DIExpression(), !2213)
  %72 = load i32, ptr %65, align 4, !dbg !2278, !tbaa !202
  %73 = zext i32 %72 to i64, !dbg !2278
  %74 = add nuw nsw i64 %67, %73, !dbg !2279
  %75 = sub nsw i64 %70, %74, !dbg !2279
    #dbg_value(i64 %75, !2212, !DIExpression(), !2213)
  %76 = lshr i64 %75, 32, !dbg !2280
  %77 = and i64 %76, 1, !dbg !2281
    #dbg_value(i64 %77, !2211, !DIExpression(), !2213)
  %78 = trunc i64 %75 to i32, !dbg !2282
  %79 = getelementptr i8, ptr %66, i64 4, !dbg !2283
    #dbg_value(ptr %79, !2210, !DIExpression(), !2213)
  store i32 %78, ptr %66, align 4, !dbg !2284, !tbaa !202
  %80 = icmp ult ptr %71, %61, !dbg !2285
  br i1 %80, label %63, label %81, !dbg !2286, !llvm.loop !2287

81:                                               ; preds = %63
  %82 = sext i32 %55 to i64, !dbg !2289
  %83 = getelementptr i32, ptr %56, i64 %82, !dbg !2289
    #dbg_value(i64 %77, !2211, !DIExpression(), !2213)
    #dbg_value(ptr %79, !2210, !DIExpression(), !2213)
    #dbg_value(ptr %68, !2206, !DIExpression(), !2213)
  %84 = icmp ult ptr %68, %83, !dbg !2290
  br i1 %84, label %85, label %98, !dbg !2291

85:                                               ; preds = %81, %85
  %86 = phi i64 [ %94, %85 ], [ %77, %81 ]
  %87 = phi ptr [ %96, %85 ], [ %79, %81 ]
  %88 = phi ptr [ %89, %85 ], [ %68, %81 ]
    #dbg_value(i64 %86, !2211, !DIExpression(), !2213)
    #dbg_value(ptr %87, !2210, !DIExpression(), !2213)
    #dbg_value(ptr %88, !2206, !DIExpression(), !2213)
  %89 = getelementptr i8, ptr %88, i64 4, !dbg !2292
    #dbg_value(ptr %89, !2206, !DIExpression(), !2213)
  %90 = load i32, ptr %88, align 4, !dbg !2294, !tbaa !202
  %91 = zext i32 %90 to i64, !dbg !2294
  %92 = sub nsw i64 %91, %86, !dbg !2295
    #dbg_value(i64 %92, !2212, !DIExpression(), !2213)
  %93 = lshr i64 %92, 32, !dbg !2296
  %94 = and i64 %93, 1, !dbg !2297
    #dbg_value(i64 %94, !2211, !DIExpression(), !2213)
  %95 = trunc i64 %92 to i32, !dbg !2298
  %96 = getelementptr i8, ptr %87, i64 4, !dbg !2299
    #dbg_value(ptr %96, !2210, !DIExpression(), !2213)
  store i32 %95, ptr %87, align 4, !dbg !2300, !tbaa !202
  %97 = icmp ult ptr %89, %83, !dbg !2290
  br i1 %97, label %85, label %98, !dbg !2291, !llvm.loop !2301

98:                                               ; preds = %85, %81
  %99 = phi ptr [ %79, %81 ], [ %96, %85 ]
  br label %100, !dbg !2303

100:                                              ; preds = %98, %100
  %101 = phi i32 [ %106, %100 ], [ %55, %98 ], !dbg !2213
  %102 = phi ptr [ %103, %100 ], [ %99, %98 ], !dbg !2213
    #dbg_value(ptr %102, !2210, !DIExpression(), !2213)
    #dbg_value(i32 %101, !2204, !DIExpression(), !2213)
  %103 = getelementptr i8, ptr %102, i64 -4, !dbg !2304
    #dbg_value(ptr %103, !2210, !DIExpression(), !2213)
  %104 = load i32, ptr %103, align 4, !dbg !2305, !tbaa !202
  %105 = icmp eq i32 %104, 0, !dbg !2306
  %106 = add i32 %101, -1, !dbg !2307
    #dbg_value(i32 %106, !2204, !DIExpression(), !2213)
  br i1 %105, label %100, label %107, !dbg !2303, !llvm.loop !2308

107:                                              ; preds = %100
  store i32 %101, ptr %52, align 4, !dbg !2309, !tbaa !1188
  br label %108, !dbg !2310

108:                                              ; preds = %34, %28, %107, %31
  %109 = phi ptr [ %45, %107 ], [ %29, %31 ], [ null, %28 ], [ null, %34 ], !dbg !2213
  ret ptr %109, !dbg !2311
}

; Function Attrs: nounwind sspstrong uwtable(sync)
define hidden noundef ptr @ruby_dtoa(double noundef %0, i32 noundef %1, i32 noundef %2, ptr noundef writeonly captures(none) %3, ptr noundef writeonly captures(none) initializes((0, 4)) %4, ptr noundef writeonly captures(address_is_null) %5) local_unnamed_addr #2 !dbg !2312 {
  %7 = alloca i32, align 4, !DIAssignID !2398
    #dbg_assign(i1 poison, !2322, !DIExpression(), !2398, ptr %7, !DIExpression(), !2399)
  %8 = alloca i32, align 4, !DIAssignID !2400
    #dbg_assign(i1 poison, !2325, !DIExpression(), !2400, ptr %8, !DIExpression(), !2399)
    #dbg_value(double %0, !2316, !DIExpression(), !2399)
    #dbg_value(i32 %1, !2317, !DIExpression(), !2399)
    #dbg_value(i32 %2, !2318, !DIExpression(), !2399)
    #dbg_value(ptr %3, !2319, !DIExpression(), !2399)
    #dbg_value(ptr %4, !2320, !DIExpression(), !2399)
    #dbg_value(ptr %5, !2321, !DIExpression(), !2399)
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %7) #21, !dbg !2401
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %8) #21, !dbg !2401
    #dbg_value(i32 0, !2344, !DIExpression(), !2399)
    #dbg_value(ptr null, !2351, !DIExpression(), !2399)
    #dbg_value(ptr null, !2352, !DIExpression(), !2399)
    #dbg_value(double %0, !2355, !DIExpression(), !2399)
  %9 = bitcast double %0 to i64, !dbg !2402
  %10 = icmp slt i64 %9, 0, !dbg !2404
  %11 = tail call double @llvm.fabs.f64(double %0), !dbg !2404
  %12 = bitcast double %11 to i64, !dbg !2404
  %13 = select i1 %10, i64 %12, i64 %9, !dbg !2404
  %14 = lshr i64 %9, 63, !dbg !2404
  %15 = trunc nuw nsw i64 %14 to i32, !dbg !2404
  %16 = select i1 %10, double %11, double %0, !dbg !2404
  store i32 %15, ptr %4, align 4, !dbg !2405, !tbaa !202
    #dbg_value(double %16, !2355, !DIExpression(), !2399)
  %17 = lshr i64 %13, 32, !dbg !2406
  %18 = trunc nuw nsw i64 %17 to i32, !dbg !2406
  %19 = and i32 %18, 2146435072, !dbg !2408
  %20 = icmp eq i32 %19, 2146435072, !dbg !2409
  br i1 %20, label %21, label %43, !dbg !2409

21:                                               ; preds = %6
  store i32 9999, ptr %3, align 4, !dbg !2410, !tbaa !202
  %22 = and i64 %13, 4294967295, !dbg !2412
  %23 = icmp eq i64 %22, 0, !dbg !2412
  %24 = and i32 %18, 1048575
  %25 = icmp eq i32 %24, 0
  %26 = and i1 %23, %25, !dbg !2414
  br i1 %26, label %27, label %35, !dbg !2414

27:                                               ; preds = %21
    #dbg_value(ptr poison, !2415, !DIExpression(), !2424)
    #dbg_value(ptr %5, !2420, !DIExpression(), !2424)
    #dbg_value(i64 9, !2421, !DIExpression(), !2424)
  %28 = tail call dereferenceable_or_null(9) ptr @malloc(i64 noundef 9) #25, !dbg !2426
    #dbg_value(ptr %28, !2422, !DIExpression(), !2424)
    #dbg_value(ptr %28, !2423, !DIExpression(), !2424)
  %29 = icmp eq ptr %28, null, !dbg !2427
  br i1 %29, label %1074, label %30, !dbg !2429

30:                                               ; preds = %27
    #dbg_value(ptr %28, !2423, !DIExpression(), !2424)
    #dbg_value(ptr poison, !2415, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !2424)
  store i8 73, ptr %28, align 1, !dbg !2430, !tbaa !176
  %31 = getelementptr nuw i8, ptr %28, i64 1, !dbg !2431
  store i64 34186468354778734, ptr %31, align 1, !dbg !2430, !tbaa !176
    #dbg_value(ptr poison, !2423, !DIExpression(), !2424)
    #dbg_value(ptr poison, !2415, !DIExpression(), !2424)
  %32 = icmp eq ptr %5, null, !dbg !2432
  br i1 %32, label %1074, label %33, !dbg !2432

33:                                               ; preds = %30
  %34 = getelementptr nuw i8, ptr %28, i64 8, !dbg !2431
  store ptr %34, ptr %5, align 8, !dbg !2434, !tbaa !357
  br label %1074, !dbg !2435

35:                                               ; preds = %21
    #dbg_value(ptr @NANSTR, !2415, !DIExpression(), !2436)
    #dbg_value(ptr %5, !2420, !DIExpression(), !2436)
    #dbg_value(i64 4, !2421, !DIExpression(), !2436)
  %36 = tail call dereferenceable_or_null(4) ptr @malloc(i64 noundef 4) #25, !dbg !2438
    #dbg_value(ptr %36, !2422, !DIExpression(), !2436)
    #dbg_value(ptr %36, !2423, !DIExpression(), !2436)
  %37 = icmp eq ptr %36, null, !dbg !2439
  br i1 %37, label %1074, label %38, !dbg !2440

38:                                               ; preds = %35
    #dbg_value(ptr %36, !2423, !DIExpression(), !2436)
    #dbg_value(ptr @NANSTR, !2415, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !2436)
  store i8 78, ptr %36, align 1, !dbg !2441, !tbaa !176
  %39 = getelementptr nuw i8, ptr %36, i64 1, !dbg !2442
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(3) %39, ptr noundef nonnull align 1 dereferenceable(3) getelementptr inbounds nuw (i8, ptr @NANSTR, i64 1), i64 3, i1 false), !dbg !2441, !tbaa !176
    #dbg_value(ptr poison, !2423, !DIExpression(), !2436)
    #dbg_value(ptr poison, !2415, !DIExpression(), !2436)
  %40 = icmp eq ptr %5, null, !dbg !2443
  br i1 %40, label %1074, label %41, !dbg !2443

41:                                               ; preds = %38
  %42 = getelementptr nuw i8, ptr %36, i64 3, !dbg !2442
  store ptr %42, ptr %5, align 8, !dbg !2444, !tbaa !357
  br label %1074, !dbg !2445

43:                                               ; preds = %6
  %44 = fcmp une double %16, 0.000000e+00, !dbg !2446
  br i1 %44, label %52, label %45, !dbg !2448

45:                                               ; preds = %43
  store i32 1, ptr %3, align 4, !dbg !2449, !tbaa !202
    #dbg_value(ptr poison, !2415, !DIExpression(), !2451)
    #dbg_value(ptr %5, !2420, !DIExpression(), !2451)
    #dbg_value(i64 2, !2421, !DIExpression(), !2451)
  %46 = tail call dereferenceable_or_null(2) ptr @malloc(i64 noundef 2) #25, !dbg !2453
    #dbg_value(ptr %46, !2422, !DIExpression(), !2451)
    #dbg_value(ptr %46, !2423, !DIExpression(), !2451)
  %47 = icmp eq ptr %46, null, !dbg !2454
  br i1 %47, label %1074, label %48, !dbg !2455

48:                                               ; preds = %45
    #dbg_value(ptr %46, !2423, !DIExpression(), !2451)
    #dbg_value(ptr poison, !2415, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !2451)
  store i8 48, ptr %46, align 1, !dbg !2456, !tbaa !176
  %49 = getelementptr i8, ptr %46, i64 1, !dbg !2457
    #dbg_value(ptr %49, !2423, !DIExpression(), !2451)
    #dbg_value(ptr poison, !2415, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !2451)
  store i8 0, ptr %49, align 1, !dbg !2456, !tbaa !176
  %50 = icmp eq ptr %5, null, !dbg !2458
  br i1 %50, label %1074, label %51, !dbg !2458

51:                                               ; preds = %48
  store ptr %49, ptr %5, align 8, !dbg !2459, !tbaa !357
  br label %1074, !dbg !2460

52:                                               ; preds = %43
  %53 = call fastcc ptr @d2b(double noundef %16, ptr noundef %8, ptr noundef %7), !dbg !2461
    #dbg_value(ptr %53, !2348, !DIExpression(), !2399)
  %54 = icmp eq ptr %53, null, !dbg !2462
  br i1 %54, label %1074, label %55, !dbg !2464

55:                                               ; preds = %52
  %56 = lshr i32 %18, 20, !dbg !2465
  %57 = and i32 %56, 2047, !dbg !2467
    #dbg_value(i32 %57, !2327, !DIExpression(), !2399)
  %58 = icmp eq i32 %57, 0, !dbg !2468
  br i1 %58, label %63, label %59, !dbg !2468

59:                                               ; preds = %55
    #dbg_value(double %16, !2356, !DIExpression(), !2399)
    #dbg_value(i64 %13, !2356, !DIExpression(DW_OP_constu, 4503599627370495, DW_OP_and, DW_OP_stack_value, DW_OP_LLVM_fragment, 32, 32), !2399)
  %60 = and i64 %13, 4503599627370495, !dbg !2469
  %61 = or disjoint i64 %60, 4607182418800017408, !dbg !2469
    #dbg_value(i64 %61, !2356, !DIExpression(DW_OP_LLVM_fragment, 32, 32), !2399)
  %62 = add nsw i32 %57, -1023, !dbg !2471
    #dbg_value(i32 %62, !2327, !DIExpression(), !2399)
    #dbg_value(i32 0, !2346, !DIExpression(), !2399)
  br label %89, !dbg !2472

63:                                               ; preds = %55
  %64 = load i32, ptr %7, align 4, !dbg !2473, !tbaa !202
  %65 = load i32, ptr %8, align 4, !dbg !2475, !tbaa !202
  %66 = add i32 %65, %64, !dbg !2476
  %67 = add i32 %66, 1074, !dbg !2477
    #dbg_value(i32 %67, !2327, !DIExpression(), !2399)
  %68 = icmp sgt i32 %67, 32, !dbg !2478
  br i1 %68, label %69, label %76, !dbg !2479

69:                                               ; preds = %63
  %70 = sub nsw i32 -1010, %66, !dbg !2480
  %71 = shl i32 %18, %70, !dbg !2481
  %72 = trunc i64 %13 to i32, !dbg !2482
  %73 = add nsw i32 %66, 1042, !dbg !2483
  %74 = lshr i32 %72, %73, !dbg !2484
  %75 = or i32 %71, %74, !dbg !2485
  br label %80, !dbg !2479

76:                                               ; preds = %63
  %77 = trunc i64 %13 to i32, !dbg !2486
  %78 = sub nuw i32 -1042, %66, !dbg !2487
  %79 = shl i32 %77, %78, !dbg !2488
  br label %80, !dbg !2479

80:                                               ; preds = %76, %69
  %81 = phi i32 [ %75, %69 ], [ %79, %76 ], !dbg !2479
    #dbg_value(i32 %81, !2347, !DIExpression(), !2399)
  %82 = uitofp i32 %81 to double, !dbg !2489
    #dbg_value(double %82, !2356, !DIExpression(), !2399)
  %83 = bitcast double %82 to i64, !dbg !2490
  %84 = and i64 %83, 9223372032559808512, !dbg !2490
  %85 = add nsw i64 %84, -139611588448485376, !dbg !2490
  %86 = and i64 %83, 4294967295, !dbg !2490
  %87 = or disjoint i64 %85, %86, !dbg !2490
    #dbg_value(i64 %87, !2356, !DIExpression(DW_OP_LLVM_fragment, 32, 32), !2399)
  %88 = add i32 %66, -1, !dbg !2491
    #dbg_value(i32 %88, !2327, !DIExpression(), !2399)
    #dbg_value(i32 1, !2346, !DIExpression(), !2399)
  br label %89

89:                                               ; preds = %80, %59
  %90 = phi i32 [ %62, %59 ], [ %88, %80 ], !dbg !2492
  %91 = phi i64 [ %61, %59 ], [ %87, %80 ]
  %92 = bitcast i64 %91 to double, !dbg !2492
    #dbg_value(double %92, !2356, !DIExpression(), !2399)
    #dbg_value(i32 poison, !2346, !DIExpression(), !2399)
    #dbg_value(i32 %90, !2327, !DIExpression(), !2399)
  %93 = fadd double %92, -1.500000e+00, !dbg !2493
  %94 = tail call double @llvm.fmuladd.f64(double %93, double 0x3FD287A7636F4361, double 0x3FC68A288B60C8B3), !dbg !2494
  %95 = sitofp i32 %90 to double, !dbg !2495
  %96 = tail call double @llvm.fmuladd.f64(double %95, double 0x3FD34413509F79FB, double %94), !dbg !2496
    #dbg_value(double %96, !2354, !DIExpression(), !2399)
  %97 = fptosi double %96 to i32, !dbg !2497
    #dbg_value(i32 %97, !2334, !DIExpression(), !2399)
  %98 = fcmp olt double %96, 0.000000e+00, !dbg !2498
  %99 = sitofp i32 %97 to double
  %100 = fcmp une double %96, %99
  %101 = and i1 %98, %100, !dbg !2500
  %102 = sext i1 %101 to i32, !dbg !2500
  %103 = add i32 %102, %97, !dbg !2500
    #dbg_value(i32 %103, !2334, !DIExpression(), !2399)
    #dbg_value(i32 1, !2336, !DIExpression(), !2399)
  %104 = icmp ugt i32 %103, 22, !dbg !2501
  br i1 %104, label %112, label %105, !dbg !2501

105:                                              ; preds = %89
  %106 = zext nneg i32 %103 to i64, !dbg !2503
  %107 = getelementptr [23 x double], ptr @tens, i64 0, i64 %106, !dbg !2503
  %108 = load double, ptr %107, align 8, !dbg !2503, !tbaa !948
  %109 = fcmp olt double %16, %108, !dbg !2506
    #dbg_value(i32 poison, !2334, !DIExpression(), !2399)
    #dbg_value(i32 0, !2336, !DIExpression(), !2399)
  br i1 %109, label %110, label %112, !dbg !2507

110:                                              ; preds = %105
  %111 = add nsw i32 %103, -1, !dbg !2506
  br label %112, !dbg !2508

112:                                              ; preds = %105, %110, %89
  %113 = phi i32 [ %103, %105 ], [ %103, %89 ], [ %111, %110 ], !dbg !2399
    #dbg_value(i32 poison, !2336, !DIExpression(), !2399)
    #dbg_value(i32 %113, !2334, !DIExpression(), !2399)
  %114 = load i32, ptr %7, align 4, !dbg !2509, !tbaa !202
  %115 = xor i32 %90, -1, !dbg !2510
  %116 = add i32 %114, %115, !dbg !2510
    #dbg_value(i32 %116, !2332, !DIExpression(), !2399)
  %117 = icmp sgt i32 %116, -1, !dbg !2511
  %118 = sub i32 0, %116, !dbg !2511
  %119 = select i1 %117, i32 0, i32 %118, !dbg !2511
  %120 = select i1 %117, i32 %116, i32 0, !dbg !2511
    #dbg_value(i32 %120, !2340, !DIExpression(), !2399)
    #dbg_value(i32 %119, !2323, !DIExpression(), !2399)
  %121 = icmp sgt i32 %113, -1, !dbg !2513
  br i1 %121, label %122, label %124, !dbg !2513

122:                                              ; preds = %112
    #dbg_value(i32 0, !2324, !DIExpression(), !2399)
    #dbg_value(i32 %113, !2341, !DIExpression(), !2399)
  %123 = add nuw i32 %120, %113, !dbg !2515
    #dbg_value(i32 %123, !2340, !DIExpression(), !2399)
  br label %127, !dbg !2517

124:                                              ; preds = %112
  %125 = sub i32 %119, %113, !dbg !2518
    #dbg_value(i32 %125, !2323, !DIExpression(), !2399)
  %126 = sub i32 0, %113, !dbg !2520
    #dbg_value(i32 %126, !2324, !DIExpression(), !2399)
    #dbg_value(i32 0, !2341, !DIExpression(), !2399)
  br label %127

127:                                              ; preds = %124, %122
  %128 = phi i32 [ 0, %122 ], [ %126, %124 ], !dbg !2521
  %129 = phi i32 [ %119, %122 ], [ %125, %124 ], !dbg !2399
  %130 = phi i32 [ %123, %122 ], [ %120, %124 ], !dbg !2399
  %131 = phi i32 [ %113, %122 ], [ 0, %124 ], !dbg !2521
    #dbg_value(i32 %131, !2341, !DIExpression(), !2399)
    #dbg_value(i32 %130, !2340, !DIExpression(), !2399)
    #dbg_value(i32 %129, !2323, !DIExpression(), !2399)
    #dbg_value(i32 %128, !2324, !DIExpression(), !2399)
  %132 = icmp ugt i32 %1, 9, !dbg !2522
  %133 = select i1 %132, i32 0, i32 %1, !dbg !2522
    #dbg_value(i32 %133, !2317, !DIExpression(), !2399)
    #dbg_value(i32 1, !2343, !DIExpression(), !2399)
  %134 = icmp samesign ult i32 %133, 6, !dbg !2524
  %135 = add nsw i32 %133, -4
  %136 = select i1 %134, i32 %133, i32 %135, !dbg !2524
    #dbg_value(i32 %136, !2317, !DIExpression(), !2399)
    #dbg_value(i32 poison, !2343, !DIExpression(), !2399)
    #dbg_value(i32 1, !2337, !DIExpression(), !2399)
    #dbg_value(i32 -1, !2331, !DIExpression(), !2399)
    #dbg_value(i32 -1, !2329, !DIExpression(), !2399)
  switch i32 %136, label %152 [
    i32 0, label %153
    i32 1, label %153
    i32 2, label %137
    i32 4, label %138
    i32 3, label %141
    i32 5, label %142
  ], !dbg !2526

137:                                              ; preds = %127
    #dbg_value(i32 0, !2337, !DIExpression(), !2399)
  br label %138, !dbg !2527

138:                                              ; preds = %127, %137
  %139 = phi i32 [ 0, %137 ], [ 1, %127 ], !dbg !2399
    #dbg_value(i32 %139, !2337, !DIExpression(), !2399)
  %140 = tail call i32 @llvm.smax.i32(i32 %2, i32 1), !dbg !2529
    #dbg_value(i32 %140, !2318, !DIExpression(), !2399)
    #dbg_value(i32 %140, !2327, !DIExpression(), !2399)
    #dbg_value(i32 %140, !2331, !DIExpression(), !2399)
    #dbg_value(i32 %140, !2329, !DIExpression(), !2399)
  br label %153, !dbg !2531

141:                                              ; preds = %127
    #dbg_value(i32 0, !2337, !DIExpression(), !2399)
  br label %142, !dbg !2532

142:                                              ; preds = %127, %141
  %143 = phi i32 [ 0, %141 ], [ 1, %127 ], !dbg !2399
    #dbg_value(i32 %143, !2337, !DIExpression(), !2399)
  %144 = add i32 %113, 1, !dbg !2533
  %145 = tail call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %2, i32 %144), !dbg !2533
  %146 = extractvalue { i32, i1 } %145, 1, !dbg !2533
    #dbg_value(i32 poison, !2327, !DIExpression(), !2399)
  br i1 %146, label %147, label %148, !dbg !2533

147:                                              ; preds = %142
    #dbg_value(ptr poison, !1238, !DIExpression(), !2535)
    #dbg_value(ptr %53, !1244, !DIExpression(), !2535)
    #dbg_value(ptr null, !2348, !DIExpression(), !2399)
  tail call void @free(ptr noundef nonnull %53), !dbg !2538
  br label %1074, !dbg !2539

148:                                              ; preds = %142
  %149 = extractvalue { i32, i1 } %145, 0, !dbg !2533
    #dbg_value(i32 %149, !2327, !DIExpression(), !2399)
    #dbg_value(i32 %149, !2329, !DIExpression(), !2399)
  %150 = add i32 %149, -1, !dbg !2540
    #dbg_value(i32 %150, !2331, !DIExpression(), !2399)
  %151 = tail call i32 @llvm.smax.i32(i32 %149, i32 1), !dbg !2541
    #dbg_value(i32 %151, !2327, !DIExpression(), !2399)
  br label %153, !dbg !2543

152:                                              ; preds = %127
  unreachable

153:                                              ; preds = %127, %127, %148, %138
  %154 = phi i32 [ %140, %138 ], [ %151, %148 ], [ 18, %127 ], [ 18, %127 ], !dbg !2399
  %155 = phi i32 [ %140, %138 ], [ %149, %148 ], [ -1, %127 ], [ -1, %127 ], !dbg !2399
  %156 = phi i32 [ %140, %138 ], [ %150, %148 ], [ -1, %127 ], [ -1, %127 ], !dbg !2399
  %157 = phi i32 [ %139, %138 ], [ %143, %148 ], [ 1, %127 ], [ 1, %127 ], !dbg !2399
  %158 = phi i32 [ %140, %138 ], [ %2, %148 ], [ 0, %127 ], [ 0, %127 ]
    #dbg_value(i32 %158, !2318, !DIExpression(), !2399)
    #dbg_value(i32 %157, !2337, !DIExpression(), !2399)
    #dbg_value(i32 %156, !2331, !DIExpression(), !2399)
    #dbg_value(i32 %155, !2329, !DIExpression(), !2399)
    #dbg_value(i32 %154, !2327, !DIExpression(), !2399)
  %159 = add nuw i32 %154, 1, !dbg !2544
  %160 = sext i32 %159 to i64, !dbg !2544
  %161 = tail call ptr @malloc(i64 noundef %160) #25, !dbg !2544
    #dbg_value(ptr %161, !2359, !DIExpression(), !2399)
    #dbg_value(ptr %161, !2358, !DIExpression(), !2399)
  %162 = ptrtoint ptr %161 to i64, !dbg !2545
  %163 = icmp eq ptr %161, null, !dbg !2545
  br i1 %163, label %164, label %165, !dbg !2547

164:                                              ; preds = %153
    #dbg_value(ptr poison, !1238, !DIExpression(), !2548)
    #dbg_value(ptr %53, !1244, !DIExpression(), !2548)
    #dbg_value(ptr null, !2348, !DIExpression(), !2399)
  tail call void @free(ptr noundef nonnull %53), !dbg !2551
  br label %1074, !dbg !2552

165:                                              ; preds = %153
  %166 = icmp ult i32 %155, 15, !dbg !2553
  %167 = and i1 %134, %166, !dbg !2553
  br i1 %167, label %168, label %354, !dbg !2553

168:                                              ; preds = %165
    #dbg_value(i32 0, !2327, !DIExpression(), !2399)
    #dbg_value(double %16, !2356, !DIExpression(), !2399)
    #dbg_value(i32 %113, !2335, !DIExpression(), !2399)
    #dbg_value(i32 %155, !2330, !DIExpression(), !2399)
    #dbg_value(i32 2, !2328, !DIExpression(), !2399)
  %169 = icmp sgt i32 %113, 0, !dbg !2554
  br i1 %169, label %170, label %208, !dbg !2554

170:                                              ; preds = %168
  %171 = and i32 %113, 15, !dbg !2556
  %172 = zext nneg i32 %171 to i64, !dbg !2558
  %173 = getelementptr [23 x double], ptr @tens, i64 0, i64 %172, !dbg !2558
  %174 = load double, ptr %173, align 8, !dbg !2558, !tbaa !948
    #dbg_value(double %174, !2354, !DIExpression(), !2399)
  %175 = lshr i32 %113, 4, !dbg !2559
    #dbg_value(i32 %175, !2332, !DIExpression(), !2399)
  %176 = and i32 %113, 256, !dbg !2560
  %177 = icmp eq i32 %176, 0, !dbg !2560
  br i1 %177, label %181, label %178, !dbg !2560

178:                                              ; preds = %170
  %179 = and i32 %175, 15, !dbg !2562
    #dbg_value(i32 %179, !2332, !DIExpression(), !2399)
  %180 = fdiv double %16, 1.000000e+256, !dbg !2564
    #dbg_value(double %180, !2355, !DIExpression(), !2399)
    #dbg_value(i32 3, !2328, !DIExpression(), !2399)
  br label %181, !dbg !2565

181:                                              ; preds = %178, %170
  %182 = phi i32 [ 3, %178 ], [ 2, %170 ], !dbg !2566
  %183 = phi i32 [ %179, %178 ], [ %175, %170 ], !dbg !2567
  %184 = phi double [ %180, %178 ], [ %16, %170 ], !dbg !2399
    #dbg_value(double %184, !2355, !DIExpression(), !2399)
    #dbg_value(i32 %183, !2332, !DIExpression(), !2399)
    #dbg_value(i32 %182, !2328, !DIExpression(), !2399)
    #dbg_value(double %174, !2354, !DIExpression(), !2399)
    #dbg_value(i32 0, !2327, !DIExpression(), !2399)
  %185 = icmp eq i32 %183, 0, !dbg !2568
  br i1 %185, label %204, label %186, !dbg !2568

186:                                              ; preds = %181, %198
  %187 = phi i64 [ %202, %198 ], [ 0, %181 ]
  %188 = phi double [ %200, %198 ], [ %174, %181 ]
  %189 = phi i32 [ %201, %198 ], [ %183, %181 ]
  %190 = phi i32 [ %199, %198 ], [ %182, %181 ]
    #dbg_value(double %188, !2354, !DIExpression(), !2399)
    #dbg_value(i32 %189, !2332, !DIExpression(), !2399)
    #dbg_value(i32 %190, !2328, !DIExpression(), !2399)
    #dbg_value(i64 %187, !2327, !DIExpression(), !2399)
  %191 = and i32 %189, 1, !dbg !2570
  %192 = icmp eq i32 %191, 0, !dbg !2570
  br i1 %192, label %198, label %193, !dbg !2570

193:                                              ; preds = %186
  %194 = add i32 %190, 1, !dbg !2573
    #dbg_value(i32 %194, !2328, !DIExpression(), !2399)
  %195 = getelementptr [5 x double], ptr @bigtens, i64 0, i64 %187, !dbg !2575
  %196 = load double, ptr %195, align 8, !dbg !2575, !tbaa !948
  %197 = fmul double %188, %196, !dbg !2576
    #dbg_value(double %197, !2354, !DIExpression(), !2399)
  br label %198, !dbg !2577

198:                                              ; preds = %186, %193
  %199 = phi i32 [ %194, %193 ], [ %190, %186 ], !dbg !2567
  %200 = phi double [ %197, %193 ], [ %188, %186 ], !dbg !2567
    #dbg_value(double %200, !2354, !DIExpression(), !2399)
    #dbg_value(i32 %199, !2328, !DIExpression(), !2399)
  %201 = lshr i32 %189, 1, !dbg !2578
    #dbg_value(i32 %201, !2332, !DIExpression(), !2399)
  %202 = add nuw nsw i64 %187, 1, !dbg !2579
    #dbg_value(i64 %202, !2327, !DIExpression(), !2399)
  %203 = icmp samesign ult i32 %189, 2, !dbg !2568
  br i1 %203, label %204, label %186, !dbg !2568, !llvm.loop !2580

204:                                              ; preds = %198, %181
  %205 = phi i32 [ %182, %181 ], [ %199, %198 ], !dbg !2567
  %206 = phi double [ %174, %181 ], [ %200, %198 ], !dbg !2567
  %207 = fdiv double %184, %206, !dbg !2582
    #dbg_value(double %207, !2355, !DIExpression(), !2399)
  br label %239, !dbg !2583

208:                                              ; preds = %168
    #dbg_value(!DIArgList(i32 0, i32 %113), !2333, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_arg, 1, DW_OP_minus, DW_OP_stack_value), !2399)
  %209 = icmp eq i32 %113, 0, !dbg !2584
  br i1 %209, label %239, label %210, !dbg !2584

210:                                              ; preds = %208
  %211 = sub i32 0, %113, !dbg !2586
    #dbg_value(i32 %211, !2333, !DIExpression(), !2399)
  %212 = and i32 %211, 15, !dbg !2587
  %213 = zext nneg i32 %212 to i64, !dbg !2589
  %214 = getelementptr [23 x double], ptr @tens, i64 0, i64 %213, !dbg !2589
  %215 = load double, ptr %214, align 8, !dbg !2589, !tbaa !948
  %216 = fmul double %16, %215, !dbg !2590
    #dbg_value(i32 %211, !2332, !DIExpression(DW_OP_constu, 4, DW_OP_shra, DW_OP_stack_value), !2399)
    #dbg_value(double %216, !2355, !DIExpression(), !2399)
    #dbg_value(i32 2, !2328, !DIExpression(), !2399)
    #dbg_value(i32 0, !2327, !DIExpression(), !2399)
  %217 = icmp ult i32 %211, 16, !dbg !2591
  br i1 %217, label %239, label %218, !dbg !2591

218:                                              ; preds = %210
  %219 = ashr i32 %211, 4, !dbg !2593
    #dbg_value(i32 %219, !2332, !DIExpression(), !2399)
  br label %220, !dbg !2591

220:                                              ; preds = %218, %233
  %221 = phi double [ %235, %233 ], [ %216, %218 ]
  %222 = phi i32 [ %236, %233 ], [ %219, %218 ]
  %223 = phi i32 [ %234, %233 ], [ 2, %218 ]
  %224 = phi i32 [ %237, %233 ], [ 0, %218 ]
    #dbg_value(double %221, !2355, !DIExpression(), !2399)
    #dbg_value(i32 %222, !2332, !DIExpression(), !2399)
    #dbg_value(i32 %223, !2328, !DIExpression(), !2399)
    #dbg_value(i32 %224, !2327, !DIExpression(), !2399)
  %225 = and i32 %222, 1, !dbg !2594
  %226 = icmp eq i32 %225, 0, !dbg !2594
  br i1 %226, label %233, label %227, !dbg !2594

227:                                              ; preds = %220
  %228 = add i32 %223, 1, !dbg !2597
    #dbg_value(i32 %228, !2328, !DIExpression(), !2399)
  %229 = sext i32 %224 to i64, !dbg !2599
  %230 = getelementptr [5 x double], ptr @bigtens, i64 0, i64 %229, !dbg !2599
  %231 = load double, ptr %230, align 8, !dbg !2599, !tbaa !948
  %232 = fmul double %221, %231, !dbg !2600
    #dbg_value(double %232, !2355, !DIExpression(), !2399)
  br label %233, !dbg !2601

233:                                              ; preds = %220, %227
  %234 = phi i32 [ %228, %227 ], [ %223, %220 ], !dbg !2566
  %235 = phi double [ %232, %227 ], [ %221, %220 ], !dbg !2602
    #dbg_value(double %235, !2355, !DIExpression(), !2399)
    #dbg_value(i32 %234, !2328, !DIExpression(), !2399)
  %236 = ashr i32 %222, 1, !dbg !2603
    #dbg_value(i32 %236, !2332, !DIExpression(), !2399)
  %237 = add i32 %224, 1, !dbg !2604
    #dbg_value(i32 %237, !2327, !DIExpression(), !2399)
  %238 = icmp ult i32 %222, 2, !dbg !2591
  br i1 %238, label %239, label %220, !dbg !2591, !llvm.loop !2605

239:                                              ; preds = %233, %210, %208, %204
  %240 = phi i32 [ %205, %204 ], [ 2, %208 ], [ 2, %210 ], [ %234, %233 ], !dbg !2566
  %241 = phi double [ %207, %204 ], [ %16, %208 ], [ %216, %210 ], [ %235, %233 ], !dbg !2399
    #dbg_value(double %241, !2355, !DIExpression(), !2399)
    #dbg_value(i32 %240, !2328, !DIExpression(), !2399)
  %242 = fcmp olt double %241, 1.000000e+00
  %243 = select i1 %104, i1 %242, i1 false, !dbg !2607
  %244 = icmp sgt i32 %155, 0
  %245 = and i1 %244, %243, !dbg !2607
  br i1 %245, label %246, label %252, !dbg !2607

246:                                              ; preds = %239
  %247 = icmp slt i32 %156, 1, !dbg !2609
  br i1 %247, label %354, label %248, !dbg !2609

248:                                              ; preds = %246
    #dbg_value(i32 %156, !2329, !DIExpression(), !2399)
  %249 = add i32 %113, -1, !dbg !2612
    #dbg_value(i32 %249, !2334, !DIExpression(), !2399)
  %250 = fmul double %241, 1.000000e+01, !dbg !2613
    #dbg_value(double %250, !2355, !DIExpression(), !2399)
  %251 = add i32 %240, 1, !dbg !2614
    #dbg_value(i32 %251, !2328, !DIExpression(), !2399)
  br label %252, !dbg !2615

252:                                              ; preds = %248, %239
  %253 = phi i32 [ %251, %248 ], [ %240, %239 ], !dbg !2566
  %254 = phi i32 [ %156, %248 ], [ %155, %239 ], !dbg !2399
  %255 = phi i32 [ %249, %248 ], [ %113, %239 ], !dbg !2399
  %256 = phi double [ %250, %248 ], [ %241, %239 ], !dbg !2566
    #dbg_value(double %256, !2355, !DIExpression(), !2399)
    #dbg_value(i32 %255, !2334, !DIExpression(), !2399)
    #dbg_value(i32 %254, !2329, !DIExpression(), !2399)
    #dbg_value(i32 %253, !2328, !DIExpression(), !2399)
  %257 = sitofp i32 %253 to double, !dbg !2616
  %258 = tail call double @llvm.fmuladd.f64(double %257, double %256, double 7.000000e+00), !dbg !2617
    #dbg_value(double %258, !2357, !DIExpression(), !2399)
  %259 = bitcast double %258 to i64, !dbg !2618
  %260 = and i64 %259, -4294967296, !dbg !2618
  %261 = add i64 %260, -234187180623265792, !dbg !2618
  %262 = and i64 %259, 4294967295, !dbg !2618
  %263 = or disjoint i64 %261, %262, !dbg !2618
  %264 = bitcast i64 %263 to double, !dbg !2618
    #dbg_value(double %264, !2357, !DIExpression(DW_OP_LLVM_fragment, 32, 32), !2399)
  %265 = icmp eq i32 %254, 0, !dbg !2619
  br i1 %265, label %266, label %272, !dbg !2619

266:                                              ; preds = %252
    #dbg_value(ptr null, !2352, !DIExpression(), !2399)
    #dbg_value(ptr null, !2353, !DIExpression(), !2399)
  %267 = fadd double %256, -5.000000e+00, !dbg !2621
    #dbg_value(double %267, !2355, !DIExpression(), !2399)
  %268 = fcmp ogt double %267, %264, !dbg !2623
  br i1 %268, label %676, label %269, !dbg !2623

269:                                              ; preds = %266
  %270 = fneg double %264, !dbg !2625
  %271 = fcmp olt double %267, %270, !dbg !2627
  br i1 %271, label %671, label %354, !dbg !2627

272:                                              ; preds = %252
  %273 = icmp eq i32 %157, 0, !dbg !2628
  %274 = add nsw i32 %254, -1, !dbg !2630
  %275 = zext nneg i32 %274 to i64, !dbg !2630
  %276 = getelementptr [23 x double], ptr @tens, i64 0, i64 %275, !dbg !2630
  %277 = load double, ptr %276, align 8, !dbg !2630, !tbaa !948
  %278 = getelementptr i8, ptr %161, i64 1, !dbg !2630
  br i1 %273, label %311, label %279, !dbg !2628

279:                                              ; preds = %272
  %280 = fdiv double 5.000000e-01, %277, !dbg !2631
  %281 = fsub double %280, %264, !dbg !2633
    #dbg_value(double %281, !2357, !DIExpression(), !2399)
    #dbg_value(i32 0, !2327, !DIExpression(), !2399)
    #dbg_value(ptr %161, !2358, !DIExpression(), !2399)
    #dbg_value(double %256, !2355, !DIExpression(), !2399)
  %282 = fptosi double %256 to i32, !dbg !2634
  %283 = sitofp i32 %282 to double, !dbg !2638
  %284 = fsub double %256, %283, !dbg !2639
  %285 = trunc i32 %282 to i8, !dbg !2640
  %286 = add i8 %285, 48, !dbg !2640
  store i8 %286, ptr %161, align 1, !dbg !2641, !tbaa !176
  %287 = fcmp olt double %284, %281, !dbg !2642
  br i1 %287, label %1036, label %288, !dbg !2642

288:                                              ; preds = %279
  %289 = tail call i32 @llvm.smax.i32(i32 %254, i32 1), !dbg !2644
  %290 = add nsw i32 %289, -1, !dbg !2644
  br label %291, !dbg !2644

291:                                              ; preds = %288, %300
  %292 = phi ptr [ %309, %300 ], [ %278, %288 ]
  %293 = phi double [ %306, %300 ], [ %284, %288 ]
  %294 = phi double [ %302, %300 ], [ %281, %288 ]
  %295 = phi i32 [ %301, %300 ], [ 0, %288 ]
    #dbg_value(double %294, !2357, !DIExpression(), !2399)
    #dbg_value(i32 %295, !2327, !DIExpression(), !2399)
  %296 = fsub double 1.000000e+00, %293, !dbg !2645
  %297 = fcmp olt double %296, %294, !dbg !2647
  br i1 %297, label %402, label %298, !dbg !2647

298:                                              ; preds = %291
    #dbg_value(i32 %295, !2327, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !2399)
  %299 = icmp eq i32 %295, %290, !dbg !2648
  br i1 %299, label %354, label %300, !dbg !2648

300:                                              ; preds = %298
  %301 = add nuw nsw i32 %295, 1, !dbg !2650
    #dbg_value(i32 %301, !2327, !DIExpression(), !2399)
  %302 = fmul double %294, 1.000000e+01, !dbg !2651
    #dbg_value(double %302, !2357, !DIExpression(), !2399)
  %303 = fmul double %293, 1.000000e+01, !dbg !2652
    #dbg_value(ptr %292, !2358, !DIExpression(), !2399)
    #dbg_value(double %303, !2355, !DIExpression(), !2399)
  %304 = fptosi double %303 to i32, !dbg !2634
    #dbg_value(i32 %304, !2345, !DIExpression(), !2399)
  %305 = sitofp i32 %304 to double, !dbg !2638
  %306 = fsub double %303, %305, !dbg !2639
    #dbg_value(double %306, !2355, !DIExpression(), !2399)
  %307 = trunc i32 %304 to i8, !dbg !2640
  %308 = add i8 %307, 48, !dbg !2640
  %309 = getelementptr i8, ptr %292, i64 1, !dbg !2653
    #dbg_value(ptr %309, !2358, !DIExpression(), !2399)
  store i8 %308, ptr %292, align 1, !dbg !2641, !tbaa !176
  %310 = fcmp olt double %306, %302, !dbg !2642
  br i1 %310, label %1036, label %291, !dbg !2642, !llvm.loop !2654

311:                                              ; preds = %272
  %312 = fmul double %277, %264, !dbg !2656
    #dbg_value(double %312, !2357, !DIExpression(), !2399)
    #dbg_value(i32 1, !2327, !DIExpression(), !2399)
    #dbg_value(ptr %161, !2358, !DIExpression(), !2399)
    #dbg_value(double %256, !2355, !DIExpression(), !2399)
    #dbg_value(i32 %254, !2329, !DIExpression(), !2399)
  %313 = fptosi double %256 to i32, !dbg !2658
  %314 = sitofp i32 %313 to double, !dbg !2662
  %315 = fsub double %256, %314, !dbg !2664
  %316 = fcmp oeq double %315, 0.000000e+00, !dbg !2664
  %317 = trunc i32 %313 to i8, !dbg !2665
  %318 = add i8 %317, 48, !dbg !2665
  store i8 %318, ptr %161, align 1, !dbg !2666, !tbaa !176
  %319 = icmp eq i32 %254, 1, !dbg !2667
  %320 = or i1 %316, %319, !dbg !2667
  br i1 %320, label %321, label %338, !dbg !2667

321:                                              ; preds = %338, %311
  %322 = phi double [ %315, %311 ], [ %347, %338 ], !dbg !2664
  %323 = phi i8 [ %317, %311 ], [ %350, %338 ], !dbg !2665
  %324 = phi ptr [ %278, %311 ], [ %352, %338 ], !dbg !2669
  %325 = fadd double %312, 5.000000e-01, !dbg !2670
  %326 = fcmp ogt double %322, %325, !dbg !2673
  br i1 %326, label %402, label %327, !dbg !2673

327:                                              ; preds = %321
  %328 = fsub double 5.000000e-01, %312, !dbg !2674
  %329 = fcmp olt double %322, %328, !dbg !2676
  br i1 %329, label %330, label %335, !dbg !2676

330:                                              ; preds = %327, %330
  %331 = phi ptr [ %332, %330 ], [ %324, %327 ], !dbg !2677
    #dbg_value(ptr %331, !2358, !DIExpression(), !2399)
  %332 = getelementptr i8, ptr %331, i64 -1, !dbg !2678
    #dbg_value(ptr %332, !2358, !DIExpression(), !2399)
  %333 = load i8, ptr %332, align 1, !dbg !2680, !tbaa !176
  %334 = icmp eq i8 %333, 48, !dbg !2681
  br i1 %334, label %330, label %1036, !dbg !2682, !llvm.loop !2683

335:                                              ; preds = %327
    #dbg_value(i32 1, !2344, !DIExpression(), !2399)
  %336 = and i8 %323, 1, !dbg !2685
  %337 = icmp eq i8 %336, 0, !dbg !2685
  br i1 %337, label %359, label %402, !dbg !2685

338:                                              ; preds = %311, %338
  %339 = phi ptr [ %352, %338 ], [ %278, %311 ]
  %340 = phi i32 [ %349, %338 ], [ %254, %311 ]
  %341 = phi double [ %347, %338 ], [ %315, %311 ]
  %342 = phi i32 [ %343, %338 ], [ 1, %311 ]
    #dbg_value(i32 %342, !2327, !DIExpression(), !2399)
  %343 = add i32 %342, 1, !dbg !2687
    #dbg_value(i32 %343, !2327, !DIExpression(), !2399)
  %344 = fmul double %341, 1.000000e+01, !dbg !2688
    #dbg_value(ptr %339, !2358, !DIExpression(), !2399)
    #dbg_value(double %344, !2355, !DIExpression(), !2399)
    #dbg_value(i32 %340, !2329, !DIExpression(), !2399)
  %345 = fptosi double %344 to i32, !dbg !2658
    #dbg_value(i32 %345, !2345, !DIExpression(), !2399)
  %346 = sitofp i32 %345 to double, !dbg !2662
  %347 = fsub double %344, %346, !dbg !2664
    #dbg_value(double %347, !2355, !DIExpression(), !2399)
  %348 = fcmp une double %347, 0.000000e+00, !dbg !2664
  %349 = select i1 %348, i32 %340, i32 %343, !dbg !2689
    #dbg_value(i32 %349, !2329, !DIExpression(), !2399)
  %350 = trunc i32 %345 to i8, !dbg !2665
  %351 = add i8 %350, 48, !dbg !2665
  %352 = getelementptr i8, ptr %339, i64 1, !dbg !2669
    #dbg_value(ptr %352, !2358, !DIExpression(), !2399)
  store i8 %351, ptr %339, align 1, !dbg !2666, !tbaa !176
  %353 = icmp eq i32 %343, %349, !dbg !2667
  br i1 %353, label %321, label %338, !dbg !2667, !llvm.loop !2690

354:                                              ; preds = %298, %246, %269, %165
    #dbg_value(ptr null, !2353, !DIExpression(), !2399)
    #dbg_value(ptr null, !2352, !DIExpression(), !2399)
    #dbg_value(ptr %161, !2358, !DIExpression(), !2399)
    #dbg_value(double %16, !2355, !DIExpression(), !2399)
    #dbg_value(i1 poison, !2344, !DIExpression(DW_OP_LLVM_convert, 1, DW_ATE_signed, DW_OP_LLVM_convert, 32, DW_ATE_signed, DW_OP_stack_value), !2399)
    #dbg_value(i32 %113, !2334, !DIExpression(), !2399)
    #dbg_value(i32 %155, !2329, !DIExpression(), !2399)
  %355 = load i32, ptr %8, align 4, !dbg !2693, !tbaa !202
  %356 = icmp sgt i32 %355, -1, !dbg !2694
  %357 = icmp slt i32 %113, 15
  %358 = and i1 %357, %356, !dbg !2695
  br i1 %358, label %364, label %483, !dbg !2695

359:                                              ; preds = %335
    #dbg_value(ptr null, !2353, !DIExpression(), !2399)
    #dbg_value(ptr null, !2352, !DIExpression(), !2399)
    #dbg_value(ptr %161, !2358, !DIExpression(), !2399)
    #dbg_value(double %16, !2355, !DIExpression(), !2399)
    #dbg_value(i1 poison, !2344, !DIExpression(DW_OP_LLVM_convert, 1, DW_ATE_signed, DW_OP_LLVM_convert, 32, DW_ATE_signed, DW_OP_stack_value), !2399)
    #dbg_value(i32 %113, !2334, !DIExpression(), !2399)
    #dbg_value(i32 %155, !2329, !DIExpression(), !2399)
  %360 = load i32, ptr %8, align 4, !dbg !2693, !tbaa !202
  %361 = icmp sgt i32 %360, -1, !dbg !2694
  %362 = icmp slt i32 %113, 15
  %363 = and i1 %362, %361, !dbg !2695
  br i1 %363, label %364, label %496, !dbg !2695

364:                                              ; preds = %359, %354
  %365 = sext i32 %113 to i64, !dbg !2696
  %366 = getelementptr [23 x double], ptr @tens, i64 0, i64 %365, !dbg !2696
  %367 = load double, ptr %366, align 8, !dbg !2696, !tbaa !948
    #dbg_value(double %367, !2354, !DIExpression(), !2399)
  %368 = icmp slt i32 %158, 0, !dbg !2697
  %369 = icmp slt i32 %155, 1
  %370 = and i1 %369, %368, !dbg !2699
  br i1 %370, label %383, label %371, !dbg !2699

371:                                              ; preds = %364
    #dbg_value(ptr %161, !2358, !DIExpression(), !2399)
    #dbg_value(double %16, !2355, !DIExpression(), !2399)
    #dbg_value(i32 1, !2327, !DIExpression(), !2399)
  %372 = fdiv double %16, %367, !dbg !2700
  %373 = fptosi double %372 to i32, !dbg !2701
  %374 = sitofp i32 %373 to double, !dbg !2702
  %375 = fneg double %374, !dbg !2703
  %376 = tail call double @llvm.fmuladd.f64(double %375, double %367, double %16), !dbg !2703
  %377 = trunc i32 %373 to i8, !dbg !2704
  %378 = add i8 %377, 48, !dbg !2704
  %379 = getelementptr i8, ptr %161, i64 1, !dbg !2705
  store i8 %378, ptr %161, align 1, !dbg !2706, !tbaa !176
  %380 = fcmp une double %376, 0.000000e+00, !dbg !2707
  br i1 %380, label %381, label %1036, !dbg !2709

381:                                              ; preds = %371
    #dbg_value(i32 1, !2327, !DIExpression(), !2399)
  %382 = icmp eq i32 %155, 1, !dbg !2710
  br i1 %382, label %391, label %469, !dbg !2710

383:                                              ; preds = %364
    #dbg_value(ptr null, !2352, !DIExpression(), !2399)
    #dbg_value(ptr null, !2353, !DIExpression(), !2399)
  %384 = icmp sgt i32 %155, -1, !dbg !2711
  %385 = fmul double %367, 5.000000e+00
  %386 = fcmp ugt double %16, %385
  %387 = select i1 %384, i1 %386, i1 false, !dbg !2714
  br i1 %387, label %676, label %671, !dbg !2714

388:                                              ; preds = %469
  %389 = add i32 %470, 1, !dbg !2715
    #dbg_value(i32 %389, !2327, !DIExpression(), !2399)
    #dbg_value(i32 %389, !2327, !DIExpression(), !2399)
  %390 = icmp eq i32 %389, %155, !dbg !2710
  br i1 %390, label %391, label %469, !dbg !2710, !llvm.loop !2716

391:                                              ; preds = %388, %381
  %392 = phi ptr [ %379, %381 ], [ %481, %388 ]
  %393 = phi double [ %376, %381 ], [ %478, %388 ]
  %394 = phi i32 [ %373, %381 ], [ %475, %388 ]
  %395 = fadd double %393, %393, !dbg !2719
    #dbg_value(double %395, !2355, !DIExpression(), !2399)
  %396 = fcmp ogt double %395, %367, !dbg !2720
  br i1 %396, label %402, label %397, !dbg !2721

397:                                              ; preds = %391
  %398 = fcmp une double %395, %367, !dbg !2722
  %399 = and i32 %394, 1
  %400 = icmp eq i32 %399, 0
  %401 = select i1 %398, i1 true, i1 %400, !dbg !2723
  br i1 %401, label %1036, label %402, !dbg !2723

402:                                              ; preds = %291, %397, %391, %335, %321
  %403 = phi i32 [ %113, %391 ], [ %255, %321 ], [ %255, %335 ], [ %113, %397 ], [ %255, %291 ], !dbg !2566
  %404 = phi ptr [ %392, %391 ], [ %324, %321 ], [ %324, %335 ], [ %392, %397 ], [ %292, %291 ], !dbg !2399
    #dbg_value(ptr %404, !2358, !DIExpression(), !2399)
    #dbg_value(i32 %403, !2334, !DIExpression(), !2399)
    #dbg_label(!2363, !2724)
  %405 = ptrtoint ptr %404 to i64, !dbg !2725
  %406 = add i64 %162, 1, !dbg !2725
  %407 = ptrtoint ptr %404 to i64, !dbg !2725
  %408 = sub i64 %406, %407, !dbg !2725
  %409 = getelementptr i8, ptr %404, i64 %408, !dbg !2725
  %410 = sub i64 %162, %407, !dbg !2725
  %411 = getelementptr i8, ptr %404, i64 %410, !dbg !2725
  %412 = sub i64 %405, %162, !dbg !2725
  %413 = add i64 %412, -1, !dbg !2725
  %414 = and i64 %412, 3, !dbg !2725
  %415 = icmp eq i64 %414, 0, !dbg !2725
  br i1 %415, label %425, label %416, !dbg !2725

416:                                              ; preds = %402, %422
  %417 = phi ptr [ %419, %422 ], [ %404, %402 ], !dbg !2726
  %418 = phi i64 [ %423, %422 ], [ 0, %402 ]
    #dbg_value(ptr %417, !2358, !DIExpression(), !2399)
  %419 = getelementptr i8, ptr %417, i64 -1, !dbg !2727
    #dbg_value(ptr %419, !2358, !DIExpression(), !2399)
  %420 = load i8, ptr %419, align 1, !dbg !2728, !tbaa !176
  %421 = icmp eq i8 %420, 57, !dbg !2729
  br i1 %421, label %422, label %459, !dbg !2725

422:                                              ; preds = %416
  %423 = add i64 %418, 1, !dbg !2730
  %424 = icmp eq i64 %423, %414, !dbg !2730
  br i1 %424, label %425, label %416, !dbg !2730, !llvm.loop !2732

425:                                              ; preds = %422, %402
  %426 = phi ptr [ %404, %402 ], [ %419, %422 ]
  %427 = icmp ult i64 %413, 3, !dbg !2725
  br i1 %427, label %447, label %428, !dbg !2725

428:                                              ; preds = %425, %445
  %429 = phi ptr [ %442, %445 ], [ %426, %425 ], !dbg !2726
    #dbg_value(ptr %429, !2358, !DIExpression(), !2399)
  %430 = getelementptr i8, ptr %429, i64 -1, !dbg !2727
    #dbg_value(ptr %430, !2358, !DIExpression(), !2399)
  %431 = load i8, ptr %430, align 1, !dbg !2728, !tbaa !176
  %432 = icmp eq i8 %431, 57, !dbg !2729
  br i1 %432, label %433, label %457, !dbg !2725

433:                                              ; preds = %428
    #dbg_value(ptr %430, !2358, !DIExpression(), !2399)
  %434 = getelementptr i8, ptr %429, i64 -2, !dbg !2727
    #dbg_value(ptr %434, !2358, !DIExpression(), !2399)
  %435 = load i8, ptr %434, align 1, !dbg !2728, !tbaa !176
  %436 = icmp eq i8 %435, 57, !dbg !2729
  br i1 %436, label %437, label %454, !dbg !2725

437:                                              ; preds = %433
    #dbg_value(ptr %434, !2358, !DIExpression(), !2399)
  %438 = getelementptr i8, ptr %429, i64 -3, !dbg !2727
    #dbg_value(ptr %438, !2358, !DIExpression(), !2399)
  %439 = load i8, ptr %438, align 1, !dbg !2728, !tbaa !176
  %440 = icmp eq i8 %439, 57, !dbg !2729
  br i1 %440, label %441, label %451, !dbg !2725

441:                                              ; preds = %437
    #dbg_value(ptr %438, !2358, !DIExpression(), !2399)
  %442 = getelementptr i8, ptr %429, i64 -4, !dbg !2727
    #dbg_value(ptr %442, !2358, !DIExpression(), !2399)
  %443 = load i8, ptr %442, align 1, !dbg !2728, !tbaa !176
  %444 = icmp eq i8 %443, 57, !dbg !2729
  br i1 %444, label %445, label %449, !dbg !2725

445:                                              ; preds = %441
  %446 = icmp eq ptr %442, %161, !dbg !2730
  br i1 %446, label %447, label %428, !dbg !2730, !llvm.loop !2734

447:                                              ; preds = %445, %425
  %448 = add i32 %403, 1, !dbg !2736
    #dbg_value(i32 %448, !2334, !DIExpression(), !2399)
  store i8 48, ptr %411, align 1, !dbg !2738, !tbaa !176
  br label %464, !dbg !2739

449:                                              ; preds = %441
  %450 = getelementptr i8, ptr %429, i64 -3
  br label %459, !dbg !2740

451:                                              ; preds = %437
  %452 = getelementptr i8, ptr %429, i64 -2
  %453 = getelementptr i8, ptr %429, i64 -3
  br label %459, !dbg !2740

454:                                              ; preds = %433
  %455 = getelementptr i8, ptr %429, i64 -1
  %456 = getelementptr i8, ptr %429, i64 -2
  br label %459, !dbg !2740

457:                                              ; preds = %428
  %458 = getelementptr i8, ptr %429, i64 -1
  br label %459, !dbg !2740

459:                                              ; preds = %416, %449, %451, %454, %457
  %460 = phi ptr [ %450, %449 ], [ %452, %451 ], [ %455, %454 ], [ %429, %457 ], [ %417, %416 ], !dbg !2726
  %461 = phi ptr [ %442, %449 ], [ %453, %451 ], [ %456, %454 ], [ %458, %457 ], [ %419, %416 ], !dbg !2727
  %462 = phi i8 [ %443, %449 ], [ %439, %451 ], [ %435, %454 ], [ %431, %457 ], [ %420, %416 ], !dbg !2728
  %463 = add i8 %462, 1, !dbg !2740
  br label %464, !dbg !2740

464:                                              ; preds = %459, %447
  %465 = phi i8 [ 49, %447 ], [ %463, %459 ], !dbg !2740
  %466 = phi ptr [ %409, %447 ], [ %460, %459 ]
  %467 = phi ptr [ %411, %447 ], [ %461, %459 ]
  %468 = phi i32 [ %448, %447 ], [ %403, %459 ], !dbg !2399
    #dbg_value(i32 %468, !2334, !DIExpression(), !2399)
    #dbg_value(ptr %466, !2358, !DIExpression(), !2399)
  store i8 %465, ptr %467, align 1, !dbg !2740, !tbaa !176
  br label %1036, !dbg !2741

469:                                              ; preds = %381, %388
  %470 = phi i32 [ %389, %388 ], [ 1, %381 ]
  %471 = phi double [ %478, %388 ], [ %376, %381 ]
  %472 = phi ptr [ %481, %388 ], [ %379, %381 ]
    #dbg_value(i32 %470, !2327, !DIExpression(), !2399)
    #dbg_value(i32 %470, !2327, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !2399)
  %473 = fmul double %471, 1.000000e+01, !dbg !2742
    #dbg_value(ptr %472, !2358, !DIExpression(), !2399)
    #dbg_value(double %473, !2355, !DIExpression(), !2399)
  %474 = fdiv double %473, %367, !dbg !2700
  %475 = fptosi double %474 to i32, !dbg !2701
    #dbg_value(i32 %475, !2345, !DIExpression(), !2399)
  %476 = sitofp i32 %475 to double, !dbg !2702
  %477 = fneg double %476, !dbg !2703
  %478 = tail call double @llvm.fmuladd.f64(double %477, double %367, double %473), !dbg !2703
    #dbg_value(double %478, !2355, !DIExpression(), !2399)
  %479 = trunc i32 %475 to i8, !dbg !2704
  %480 = add i8 %479, 48, !dbg !2704
  %481 = getelementptr i8, ptr %472, i64 1, !dbg !2705
    #dbg_value(ptr %481, !2358, !DIExpression(), !2399)
  store i8 %480, ptr %472, align 1, !dbg !2706, !tbaa !176
  %482 = fcmp une double %478, 0.000000e+00, !dbg !2707
  br i1 %482, label %388, label %1036, !dbg !2709, !llvm.loop !2716

483:                                              ; preds = %354
    #dbg_value(i32 %129, !2338, !DIExpression(), !2399)
    #dbg_value(i32 %128, !2339, !DIExpression(), !2399)
  %484 = icmp eq i32 %157, 0, !dbg !2743
  br i1 %484, label %496, label %485, !dbg !2743

485:                                              ; preds = %483
    #dbg_value(i32 poison, !2327, !DIExpression(), !2399)
    #dbg_value(!DIArgList(i32 poison, i32 poison), !2323, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_arg, 1, DW_OP_plus, DW_OP_stack_value), !2399)
    #dbg_value(!DIArgList(i32 poison, i32 poison), !2340, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_arg, 1, DW_OP_plus, DW_OP_stack_value), !2399)
    #dbg_value(i32 1, !1198, !DIExpression(), !2745)
    #dbg_value(i32 1, !1103, !DIExpression(), !2748)
    #dbg_value(i32 2, !1108, !DIExpression(), !2748)
  %486 = tail call dereferenceable_or_null(36) ptr @malloc(i64 noundef 36) #25, !dbg !2750
    #dbg_value(ptr %486, !1109, !DIExpression(), !2748)
  %487 = icmp eq ptr %486, null, !dbg !2751
  br i1 %487, label %1069, label %488, !dbg !2752

488:                                              ; preds = %485
  %489 = add i32 %355, 1075, !dbg !2753
  %490 = sub i32 54, %114, !dbg !2753
  %491 = select i1 %58, i32 %489, i32 %490, !dbg !2753
    #dbg_value(!DIArgList(i32 %130, i32 %491), !2340, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_arg, 1, DW_OP_plus, DW_OP_stack_value), !2399)
    #dbg_value(!DIArgList(i32 %129, i32 %491), !2323, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_arg, 1, DW_OP_plus, DW_OP_stack_value), !2399)
    #dbg_value(i32 %491, !2327, !DIExpression(), !2399)
  %492 = add i32 %491, %130, !dbg !2754
    #dbg_value(i32 %492, !2340, !DIExpression(), !2399)
  %493 = add i32 %491, %129, !dbg !2755
    #dbg_value(i32 %493, !2323, !DIExpression(), !2399)
  %494 = getelementptr i8, ptr %486, i64 8, !dbg !2756
    #dbg_value(ptr %486, !1201, !DIExpression(), !2745)
  %495 = getelementptr i8, ptr %486, i64 24, !dbg !2757
  store i32 1, ptr %495, align 8, !dbg !2758, !tbaa !202
  store <4 x i32> <i32 1, i32 2, i32 0, i32 1>, ptr %494, align 8, !dbg !2759, !tbaa !202
    #dbg_value(ptr %486, !2352, !DIExpression(), !2399)
  br label %496, !dbg !2760

496:                                              ; preds = %359, %488, %483
  %497 = phi i1 [ true, %483 ], [ false, %488 ], [ true, %359 ]
  %498 = phi i1 [ false, %483 ], [ false, %488 ], [ true, %359 ]
  %499 = phi ptr [ null, %483 ], [ %486, %488 ], [ null, %359 ], !dbg !2399
  %500 = phi i32 [ %129, %483 ], [ %493, %488 ], [ %129, %359 ], !dbg !2399
  %501 = phi i32 [ %130, %483 ], [ %492, %488 ], [ %130, %359 ], !dbg !2399
    #dbg_value(ptr %499, !2352, !DIExpression(), !2399)
    #dbg_value(i32 %501, !2340, !DIExpression(), !2399)
    #dbg_value(i32 %500, !2323, !DIExpression(), !2399)
  %502 = icmp sgt i32 %129, 0, !dbg !2762
  %503 = icmp sgt i32 %501, 0
  %504 = select i1 %502, i1 %503, i1 false, !dbg !2764
  br i1 %504, label %505, label %510, !dbg !2764

505:                                              ; preds = %496
  %506 = tail call i32 @llvm.umin.i32(i32 %129, i32 %501), !dbg !2765
    #dbg_value(i32 %506, !2327, !DIExpression(), !2399)
  %507 = sub i32 %500, %506, !dbg !2767
    #dbg_value(i32 %507, !2323, !DIExpression(), !2399)
  %508 = sub nsw i32 %129, %506, !dbg !2768
    #dbg_value(i32 %508, !2338, !DIExpression(), !2399)
  %509 = sub nsw i32 %501, %506, !dbg !2769
    #dbg_value(i32 %509, !2340, !DIExpression(), !2399)
  br label %510, !dbg !2770

510:                                              ; preds = %505, %496
  %511 = phi i32 [ %508, %505 ], [ %129, %496 ], !dbg !2399
  %512 = phi i32 [ %507, %505 ], [ %500, %496 ], !dbg !2399
  %513 = phi i32 [ %509, %505 ], [ %501, %496 ], !dbg !2399
    #dbg_value(i32 %513, !2340, !DIExpression(), !2399)
    #dbg_value(i32 %512, !2323, !DIExpression(), !2399)
    #dbg_value(i32 %511, !2338, !DIExpression(), !2399)
  %514 = icmp sgt i32 %128, 0, !dbg !2771
  br i1 %514, label %515, label %525, !dbg !2771

515:                                              ; preds = %510
  br i1 %497, label %522, label %516, !dbg !2773

516:                                              ; preds = %515
  %517 = tail call fastcc ptr @pow5mult(ptr noundef %499, i32 noundef %128), !dbg !2776
    #dbg_value(ptr %517, !2352, !DIExpression(), !2399)
  %518 = icmp eq ptr %517, null, !dbg !2780
  br i1 %518, label %1069, label %519, !dbg !2782

519:                                              ; preds = %516
  %520 = tail call fastcc ptr @mult(ptr noundef nonnull %517, ptr noundef nonnull %53), !dbg !2783
    #dbg_value(ptr %520, !2349, !DIExpression(), !2399)
    #dbg_value(ptr poison, !1238, !DIExpression(), !2784)
    #dbg_value(ptr %53, !1244, !DIExpression(), !2784)
    #dbg_value(ptr null, !2348, !DIExpression(), !2399)
  tail call void @free(ptr noundef nonnull %53), !dbg !2786
    #dbg_value(ptr %520, !2348, !DIExpression(), !2399)
  %521 = icmp eq ptr %520, null, !dbg !2787
  br i1 %521, label %1066, label %525, !dbg !2789

522:                                              ; preds = %515
  %523 = tail call fastcc ptr @pow5mult(ptr noundef nonnull %53, i32 noundef %128), !dbg !2790
    #dbg_value(ptr %523, !2348, !DIExpression(), !2399)
  %524 = icmp eq ptr %523, null, !dbg !2792
  br i1 %524, label %1056, label %525, !dbg !2794

525:                                              ; preds = %519, %522, %510
  %526 = phi ptr [ %523, %522 ], [ %520, %519 ], [ %53, %510 ], !dbg !2399
  %527 = phi ptr [ %499, %522 ], [ %517, %519 ], [ %499, %510 ], !dbg !2399
    #dbg_value(ptr %527, !2352, !DIExpression(), !2399)
    #dbg_value(ptr %526, !2348, !DIExpression(), !2399)
    #dbg_value(i32 1, !1198, !DIExpression(), !2795)
    #dbg_value(i32 1, !1103, !DIExpression(), !2797)
    #dbg_value(i32 2, !1108, !DIExpression(), !2797)
  %528 = tail call dereferenceable_or_null(36) ptr @malloc(i64 noundef 36) #25, !dbg !2799
    #dbg_value(ptr %528, !1109, !DIExpression(), !2797)
  %529 = icmp eq ptr %528, null, !dbg !2800
  br i1 %529, label %1056, label %530, !dbg !2801

530:                                              ; preds = %525
  %531 = getelementptr i8, ptr %528, i64 8, !dbg !2802
    #dbg_value(ptr %528, !1201, !DIExpression(), !2795)
  %532 = getelementptr i8, ptr %528, i64 24, !dbg !2803
  store i32 1, ptr %532, align 8, !dbg !2804, !tbaa !202
  store <4 x i32> <i32 1, i32 2, i32 0, i32 1>, ptr %531, align 8, !dbg !2805, !tbaa !202
    #dbg_value(ptr %528, !2353, !DIExpression(), !2399)
  %533 = icmp sgt i32 %131, 0, !dbg !2806
  br i1 %533, label %534, label %537, !dbg !2806

534:                                              ; preds = %530
  %535 = tail call fastcc ptr @pow5mult(ptr noundef nonnull %528, i32 noundef %131), !dbg !2808
    #dbg_value(ptr %535, !2353, !DIExpression(), !2399)
  %536 = icmp eq ptr %535, null, !dbg !2810
  br i1 %536, label %1056, label %537, !dbg !2812

537:                                              ; preds = %534, %530
  %538 = phi ptr [ %535, %534 ], [ %528, %530 ], !dbg !2399
    #dbg_value(ptr %538, !2353, !DIExpression(), !2399)
    #dbg_value(i32 0, !2342, !DIExpression(), !2399)
  %539 = icmp sgt i32 %136, 1, !dbg !2813
  %540 = and i1 %539, %497, !dbg !2815
  %541 = trunc i64 %13 to i32
  %542 = and i32 %18, 1048575
  %543 = or i32 %542, %541, !dbg !2815
  %544 = icmp ne i32 %543, 0, !dbg !2815
  %545 = or i1 %544, %540, !dbg !2815
  %546 = icmp samesign ult i64 %13, 9007199254740992
  %547 = or i1 %546, %545, !dbg !2815
  %548 = xor i1 %547, true, !dbg !2815
  %549 = zext i1 %548 to i32, !dbg !2815
  %550 = add i32 %512, %549, !dbg !2815
  %551 = add i32 %513, %549, !dbg !2815
    #dbg_value(i32 poison, !2342, !DIExpression(), !2399)
    #dbg_value(i32 %551, !2340, !DIExpression(), !2399)
    #dbg_value(i32 %550, !2323, !DIExpression(), !2399)
  %552 = icmp eq i32 %131, 0, !dbg !2816
  br i1 %552, label %563, label %553, !dbg !2816

553:                                              ; preds = %537
  %554 = getelementptr i8, ptr %538, i64 24, !dbg !2818
  %555 = getelementptr i8, ptr %538, i64 20, !dbg !2819
  %556 = load i32, ptr %555, align 4, !dbg !2819, !tbaa !1188
  %557 = add i32 %556, -1, !dbg !2820
  %558 = sext i32 %557 to i64, !dbg !2821
  %559 = getelementptr [1 x i32], ptr %554, i64 0, i64 %558, !dbg !2821
  %560 = load i32, ptr %559, align 4, !dbg !2821, !tbaa !202
  %561 = tail call fastcc i32 @hi0bits(i32 noundef %560), !dbg !2822
  %562 = sub nuw nsw i32 32, %561, !dbg !2823
  br label %563, !dbg !2816

563:                                              ; preds = %537, %553
  %564 = phi i32 [ %562, %553 ], [ 1, %537 ], !dbg !2816
  %565 = add i32 %564, %551, !dbg !2824
  %566 = and i32 %565, 31, !dbg !2825
    #dbg_value(i32 %566, !2327, !DIExpression(), !2399)
  %567 = icmp eq i32 %566, 0, !dbg !2826
  %568 = sub nuw nsw i32 32, %566
  %569 = select i1 %567, i32 0, i32 %568, !dbg !2826
    #dbg_value(i32 %569, !2327, !DIExpression(), !2399)
  %570 = icmp samesign ugt i32 %569, 4, !dbg !2827
  br i1 %570, label %571, label %576, !dbg !2827

571:                                              ; preds = %563
  %572 = add nsw i32 %569, -4, !dbg !2829
    #dbg_value(i32 %572, !2327, !DIExpression(), !2399)
  %573 = add i32 %572, %550, !dbg !2831
    #dbg_value(i32 %573, !2323, !DIExpression(), !2399)
  %574 = add i32 %572, %511, !dbg !2832
    #dbg_value(i32 %574, !2338, !DIExpression(), !2399)
  %575 = add i32 %572, %551, !dbg !2833
    #dbg_value(i32 %575, !2340, !DIExpression(), !2399)
  br label %583, !dbg !2834

576:                                              ; preds = %563
  %577 = icmp eq i32 %569, 4, !dbg !2835
  br i1 %577, label %583, label %578, !dbg !2835

578:                                              ; preds = %576
  %579 = add nuw nsw i32 %569, 28, !dbg !2837
    #dbg_value(i32 %579, !2327, !DIExpression(), !2399)
  %580 = add i32 %579, %550, !dbg !2839
    #dbg_value(i32 %580, !2323, !DIExpression(), !2399)
  %581 = add i32 %579, %511, !dbg !2840
    #dbg_value(i32 %581, !2338, !DIExpression(), !2399)
  %582 = add i32 %579, %551, !dbg !2841
    #dbg_value(i32 %582, !2340, !DIExpression(), !2399)
  br label %583, !dbg !2842

583:                                              ; preds = %576, %578, %571
  %584 = phi i32 [ %574, %571 ], [ %581, %578 ], [ %511, %576 ], !dbg !2399
  %585 = phi i32 [ %573, %571 ], [ %580, %578 ], [ %550, %576 ], !dbg !2399
  %586 = phi i32 [ %575, %571 ], [ %582, %578 ], [ %551, %576 ], !dbg !2399
    #dbg_value(i32 %586, !2340, !DIExpression(), !2399)
    #dbg_value(i32 %585, !2323, !DIExpression(), !2399)
    #dbg_value(i32 %584, !2338, !DIExpression(), !2399)
  %587 = icmp sgt i32 %585, 0, !dbg !2843
  br i1 %587, label %588, label %591, !dbg !2843

588:                                              ; preds = %583
  %589 = tail call fastcc ptr @lshift(ptr noundef nonnull %526, i32 noundef %585), !dbg !2845
    #dbg_value(ptr %589, !2348, !DIExpression(), !2399)
  %590 = icmp eq ptr %589, null, !dbg !2847
  br i1 %590, label %1051, label %591, !dbg !2849

591:                                              ; preds = %588, %583
  %592 = phi ptr [ %589, %588 ], [ %526, %583 ], !dbg !2399
    #dbg_value(ptr %592, !2348, !DIExpression(), !2399)
  %593 = icmp sgt i32 %586, 0, !dbg !2850
  br i1 %593, label %594, label %597, !dbg !2850

594:                                              ; preds = %591
  %595 = tail call fastcc ptr @lshift(ptr noundef nonnull %538, i32 noundef %586), !dbg !2852
    #dbg_value(ptr %595, !2353, !DIExpression(), !2399)
  %596 = icmp eq ptr %595, null, !dbg !2854
  br i1 %596, label %1056, label %597, !dbg !2856

597:                                              ; preds = %594, %591
  %598 = phi ptr [ %595, %594 ], [ %538, %591 ], !dbg !2399
    #dbg_value(ptr %598, !2353, !DIExpression(), !2399)
  br i1 %104, label %599, label %634, !dbg !2857

599:                                              ; preds = %597
    #dbg_value(ptr %592, !1288, !DIExpression(), !2859)
    #dbg_value(ptr %598, !1293, !DIExpression(), !2859)
  %600 = getelementptr i8, ptr %592, i64 20, !dbg !2863
  %601 = load i32, ptr %600, align 4, !dbg !2863, !tbaa !1188
    #dbg_value(i32 %601, !1299, !DIExpression(), !2859)
  %602 = getelementptr i8, ptr %598, i64 20, !dbg !2864
  %603 = load i32, ptr %602, align 4, !dbg !2864, !tbaa !1188
    #dbg_value(i32 %603, !1300, !DIExpression(), !2859)
    #dbg_value(!DIArgList(i32 %601, i32 %603), !1299, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_arg, 1, DW_OP_minus, DW_OP_stack_value), !2859)
  %604 = icmp eq i32 %601, %603, !dbg !2865
  br i1 %604, label %605, label %623, !dbg !2865

605:                                              ; preds = %599
  %606 = getelementptr i8, ptr %592, i64 24, !dbg !2866
    #dbg_value(ptr %606, !1296, !DIExpression(), !2859)
  %607 = sext i32 %601 to i64, !dbg !2867
  %608 = getelementptr i32, ptr %606, i64 %607, !dbg !2867
    #dbg_value(ptr %608, !1294, !DIExpression(), !2859)
  %609 = getelementptr i8, ptr %598, i64 24, !dbg !2868
    #dbg_value(ptr %609, !1298, !DIExpression(), !2859)
  %610 = getelementptr i32, ptr %609, i64 %607, !dbg !2869
    #dbg_value(ptr %610, !1297, !DIExpression(), !2859)
  br label %611, !dbg !2870

611:                                              ; preds = %621, %605
  %612 = phi ptr [ %610, %605 ], [ %616, %621 ], !dbg !2859
  %613 = phi ptr [ %608, %605 ], [ %614, %621 ], !dbg !2859
    #dbg_value(ptr %613, !1294, !DIExpression(), !2859)
    #dbg_value(ptr %612, !1297, !DIExpression(), !2859)
  %614 = getelementptr i8, ptr %613, i64 -4, !dbg !2871
    #dbg_value(ptr %614, !1294, !DIExpression(), !2859)
  %615 = load i32, ptr %614, align 4, !dbg !2872, !tbaa !202
  %616 = getelementptr i8, ptr %612, i64 -4, !dbg !2873
    #dbg_value(ptr %616, !1297, !DIExpression(), !2859)
  %617 = load i32, ptr %616, align 4, !dbg !2874, !tbaa !202
  %618 = icmp eq i32 %615, %617, !dbg !2875
  br i1 %618, label %621, label %619, !dbg !2875

619:                                              ; preds = %611
  %620 = icmp ult i32 %615, %617, !dbg !2876
  br i1 %620, label %626, label %634, !dbg !2877

621:                                              ; preds = %611
  %622 = icmp ugt ptr %614, %606, !dbg !2878
  br i1 %622, label %611, label %634, !dbg !2878

623:                                              ; preds = %599
  %624 = sub i32 %601, %603, !dbg !2865
    #dbg_value(i32 %624, !1299, !DIExpression(), !2859)
  %625 = icmp slt i32 %624, 0, !dbg !2879
  br i1 %625, label %626, label %634, !dbg !2879

626:                                              ; preds = %619, %623
  %627 = add i32 %113, -1, !dbg !2880
    #dbg_value(i32 %627, !2334, !DIExpression(), !2399)
  %628 = tail call fastcc ptr @multadd(ptr noundef %592, i32 noundef 10, i32 noundef 0), !dbg !2882
    #dbg_value(ptr %628, !2348, !DIExpression(), !2399)
  %629 = icmp eq ptr %628, null, !dbg !2883
  br i1 %629, label %1046, label %630, !dbg !2885

630:                                              ; preds = %626
  br i1 %497, label %634, label %631, !dbg !2886

631:                                              ; preds = %630
  %632 = tail call fastcc ptr @multadd(ptr noundef %527, i32 noundef 10, i32 noundef 0), !dbg !2888
    #dbg_value(ptr %632, !2352, !DIExpression(), !2399)
  %633 = icmp eq ptr %632, null, !dbg !2890
  br i1 %633, label %1046, label %634, !dbg !2892

634:                                              ; preds = %621, %619, %630, %631, %623, %597
  %635 = phi ptr [ %628, %630 ], [ %628, %631 ], [ %592, %623 ], [ %592, %597 ], [ %592, %619 ], [ %592, %621 ], !dbg !2399
  %636 = phi ptr [ %527, %630 ], [ %632, %631 ], [ %527, %623 ], [ %527, %597 ], [ %527, %619 ], [ %527, %621 ], !dbg !2399
  %637 = phi i32 [ %156, %630 ], [ %156, %631 ], [ %155, %623 ], [ %155, %597 ], [ %155, %619 ], [ %155, %621 ], !dbg !2399
  %638 = phi i32 [ %627, %630 ], [ %627, %631 ], [ %113, %623 ], [ %113, %597 ], [ %113, %619 ], [ %113, %621 ], !dbg !2399
    #dbg_value(ptr %636, !2352, !DIExpression(), !2399)
    #dbg_value(ptr %635, !2348, !DIExpression(), !2399)
    #dbg_value(i32 %638, !2334, !DIExpression(), !2399)
    #dbg_value(i32 %637, !2329, !DIExpression(), !2399)
  %639 = icmp slt i32 %637, 1, !dbg !2893
  br i1 %639, label %640, label %683, !dbg !2894

640:                                              ; preds = %634
  switch i32 %136, label %683 [
    i32 5, label %641
    i32 3, label %641
  ], !dbg !2895

641:                                              ; preds = %640, %640
  %642 = icmp slt i32 %637, 0, !dbg !2896
  br i1 %642, label %671, label %643, !dbg !2897

643:                                              ; preds = %641
  %644 = tail call fastcc ptr @multadd(ptr noundef %598, i32 noundef 5, i32 noundef 0), !dbg !2898
    #dbg_value(ptr %644, !2353, !DIExpression(), !2399)
    #dbg_value(ptr %635, !1288, !DIExpression(), !2899)
    #dbg_value(ptr %644, !1293, !DIExpression(), !2899)
  %645 = getelementptr i8, ptr %635, i64 20, !dbg !2901
  %646 = load i32, ptr %645, align 4, !dbg !2901, !tbaa !1188
    #dbg_value(i32 %646, !1299, !DIExpression(), !2899)
  %647 = getelementptr i8, ptr %644, i64 20, !dbg !2902
  %648 = load i32, ptr %647, align 4, !dbg !2902, !tbaa !1188
    #dbg_value(i32 %648, !1300, !DIExpression(), !2899)
    #dbg_value(!DIArgList(i32 %646, i32 %648), !1299, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_arg, 1, DW_OP_minus, DW_OP_stack_value), !2899)
  %649 = icmp eq i32 %646, %648, !dbg !2903
  br i1 %649, label %650, label %668, !dbg !2903

650:                                              ; preds = %643
  %651 = getelementptr i8, ptr %635, i64 24, !dbg !2904
    #dbg_value(ptr %651, !1296, !DIExpression(), !2899)
  %652 = sext i32 %646 to i64, !dbg !2905
  %653 = getelementptr i32, ptr %651, i64 %652, !dbg !2905
    #dbg_value(ptr %653, !1294, !DIExpression(), !2899)
  %654 = getelementptr i8, ptr %644, i64 24, !dbg !2906
    #dbg_value(ptr %654, !1298, !DIExpression(), !2899)
  %655 = getelementptr i32, ptr %654, i64 %652, !dbg !2907
    #dbg_value(ptr %655, !1297, !DIExpression(), !2899)
  br label %656, !dbg !2908

656:                                              ; preds = %666, %650
  %657 = phi ptr [ %655, %650 ], [ %661, %666 ], !dbg !2899
  %658 = phi ptr [ %653, %650 ], [ %659, %666 ], !dbg !2899
    #dbg_value(ptr %658, !1294, !DIExpression(), !2899)
    #dbg_value(ptr %657, !1297, !DIExpression(), !2899)
  %659 = getelementptr i8, ptr %658, i64 -4, !dbg !2909
    #dbg_value(ptr %659, !1294, !DIExpression(), !2899)
  %660 = load i32, ptr %659, align 4, !dbg !2910, !tbaa !202
  %661 = getelementptr i8, ptr %657, i64 -4, !dbg !2911
    #dbg_value(ptr %661, !1297, !DIExpression(), !2899)
  %662 = load i32, ptr %661, align 4, !dbg !2912, !tbaa !202
  %663 = icmp eq i32 %660, %662, !dbg !2913
  br i1 %663, label %666, label %664, !dbg !2913

664:                                              ; preds = %656
  %665 = icmp ult i32 %660, %662, !dbg !2914
  br i1 %665, label %671, label %676, !dbg !2915

666:                                              ; preds = %656
  %667 = icmp ugt ptr %659, %651, !dbg !2916
  br i1 %667, label %656, label %671, !dbg !2916

668:                                              ; preds = %643
  %669 = sub i32 %646, %648, !dbg !2903
    #dbg_value(i32 %669, !1299, !DIExpression(), !2899)
  %670 = icmp slt i32 %669, 1, !dbg !2917
  br i1 %670, label %671, label %676, !dbg !2897

671:                                              ; preds = %666, %664, %641, %668, %383, %269
  %672 = phi ptr [ %53, %383 ], [ %635, %641 ], [ %635, %668 ], [ %53, %269 ], [ %635, %664 ], [ %635, %666 ], !dbg !2399
  %673 = phi ptr [ null, %383 ], [ %636, %641 ], [ %636, %668 ], [ null, %269 ], [ %636, %664 ], [ %636, %666 ], !dbg !2399
  %674 = phi ptr [ null, %383 ], [ %598, %641 ], [ %644, %668 ], [ null, %269 ], [ %644, %664 ], [ %644, %666 ], !dbg !2399
    #dbg_value(ptr %674, !2353, !DIExpression(), !2399)
    #dbg_value(ptr %673, !2352, !DIExpression(), !2399)
    #dbg_value(ptr %672, !2348, !DIExpression(), !2399)
    #dbg_value(ptr %161, !2358, !DIExpression(), !2399)
    #dbg_label(!2373, !2918)
  %675 = xor i32 %158, -1, !dbg !2919
    #dbg_value(i32 %675, !2334, !DIExpression(), !2399)
  br label %1019, !dbg !2920

676:                                              ; preds = %664, %383, %668, %266
  %677 = phi ptr [ %53, %383 ], [ %635, %668 ], [ %53, %266 ], [ %635, %664 ], !dbg !2399
  %678 = phi ptr [ null, %383 ], [ %636, %668 ], [ null, %266 ], [ %636, %664 ], !dbg !2399
  %679 = phi ptr [ null, %383 ], [ %644, %668 ], [ null, %266 ], [ %644, %664 ], !dbg !2399
  %680 = phi i32 [ %113, %383 ], [ %638, %668 ], [ %255, %266 ], [ %638, %664 ], !dbg !2399
    #dbg_value(ptr %679, !2353, !DIExpression(), !2399)
    #dbg_value(ptr %678, !2352, !DIExpression(), !2399)
    #dbg_value(ptr %677, !2348, !DIExpression(), !2399)
    #dbg_value(ptr %161, !2358, !DIExpression(), !2399)
    #dbg_value(i32 %680, !2334, !DIExpression(), !2399)
    #dbg_label(!2378, !2921)
  %681 = getelementptr i8, ptr %161, i64 1, !dbg !2922
    #dbg_value(ptr %681, !2358, !DIExpression(), !2399)
  store i8 49, ptr %161, align 1, !dbg !2923, !tbaa !176
  %682 = add i32 %680, 1, !dbg !2924
    #dbg_value(i32 %682, !2334, !DIExpression(), !2399)
  br label %1019, !dbg !2925

683:                                              ; preds = %640, %634
  br i1 %497, label %684, label %686, !dbg !2926

684:                                              ; preds = %683
  %685 = tail call i32 @llvm.smax.i32(i32 %637, i32 1), !dbg !2927
  br label %885, !dbg !2927

686:                                              ; preds = %683
  %687 = icmp sgt i32 %584, 0, !dbg !2929
  br i1 %687, label %688, label %691, !dbg !2929

688:                                              ; preds = %686
  %689 = tail call fastcc ptr @lshift(ptr noundef %636, i32 noundef %584), !dbg !2931
    #dbg_value(ptr %689, !2352, !DIExpression(), !2399)
  %690 = icmp eq ptr %689, null, !dbg !2933
  br i1 %690, label %1046, label %691, !dbg !2935

691:                                              ; preds = %688, %686
  %692 = phi ptr [ %689, %688 ], [ %636, %686 ], !dbg !2399
    #dbg_value(ptr %692, !2352, !DIExpression(), !2399)
    #dbg_value(ptr %692, !2351, !DIExpression(), !2399)
  br i1 %547, label %711, label %693, !dbg !2936

693:                                              ; preds = %691
  %694 = getelementptr i8, ptr %692, i64 8, !dbg !2938
  %695 = load i32, ptr %694, align 8, !dbg !2938, !tbaa !1123
  %696 = tail call fastcc ptr @Balloc(i32 noundef %695), !dbg !2940
    #dbg_value(ptr %696, !2352, !DIExpression(), !2399)
  %697 = icmp eq ptr %696, null, !dbg !2941
  br i1 %697, label %1046, label %698, !dbg !2943

698:                                              ; preds = %693
  %699 = getelementptr i8, ptr %692, i64 20, !dbg !2944
  %700 = load i32, ptr %699, align 4, !dbg !2944, !tbaa !1188
  %701 = sext i32 %700 to i64, !dbg !2944
  %702 = shl nsw i64 %701, 2, !dbg !2944
  %703 = add nsw i64 %702, 8, !dbg !2944
    #dbg_value(ptr %696, !437, !DIExpression(DW_OP_plus_uconst, 16, DW_OP_stack_value), !2945)
    #dbg_value(ptr %692, !443, !DIExpression(DW_OP_plus_uconst, 16, DW_OP_stack_value), !2945)
    #dbg_value(i64 %703, !444, !DIExpression(), !2945)
  %704 = icmp eq i64 %703, 0, !dbg !2947
  br i1 %704, label %708, label %705, !dbg !2947

705:                                              ; preds = %698
  %706 = getelementptr i8, ptr %692, i64 16, !dbg !2944
    #dbg_value(ptr %706, !443, !DIExpression(), !2945)
  %707 = getelementptr i8, ptr %696, i64 16, !dbg !2944
    #dbg_value(ptr %707, !437, !DIExpression(), !2945)
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %707, ptr noundef readonly align 1 %706, i64 noundef %703, i1 noundef false) #21, !dbg !2948
  br label %708, !dbg !2949

708:                                              ; preds = %698, %705
  %709 = tail call fastcc ptr @lshift(ptr noundef nonnull %696, i32 noundef 1), !dbg !2950
    #dbg_value(ptr %709, !2352, !DIExpression(), !2399)
  %710 = icmp eq ptr %709, null, !dbg !2951
  br i1 %710, label %1046, label %711, !dbg !2953

711:                                              ; preds = %708, %691
  %712 = phi ptr [ %692, %691 ], [ %709, %708 ], !dbg !2954
    #dbg_value(ptr %712, !2352, !DIExpression(), !2399)
    #dbg_value(i32 1, !2327, !DIExpression(), !2399)
  %713 = icmp ne i32 %136, 1
  %714 = and i32 %541, 1
  br label %715, !dbg !2955

715:                                              ; preds = %881, %711
  %716 = phi ptr [ %635, %711 ], [ %868, %881 ], !dbg !2399
  %717 = phi ptr [ %692, %711 ], [ %882, %881 ], !dbg !2954
  %718 = phi ptr [ %712, %711 ], [ %883, %881 ], !dbg !2954
  %719 = phi i32 [ 1, %711 ], [ %884, %881 ], !dbg !2956
  %720 = phi ptr [ %161, %711 ], [ %865, %881 ], !dbg !2399
    #dbg_value(ptr %718, !2352, !DIExpression(), !2399)
    #dbg_value(ptr %717, !2351, !DIExpression(), !2399)
    #dbg_value(ptr %716, !2348, !DIExpression(), !2399)
    #dbg_value(ptr %720, !2358, !DIExpression(), !2399)
    #dbg_value(i32 %719, !2327, !DIExpression(), !2399)
  %721 = tail call fastcc i32 @quorem(ptr noundef %716, ptr noundef %598), !dbg !2957
  %722 = add i32 %721, 48, !dbg !2958
    #dbg_value(i32 %721, !2326, !DIExpression(DW_OP_plus_uconst, 48, DW_OP_stack_value), !2399)
    #dbg_value(ptr %716, !1288, !DIExpression(), !2959)
    #dbg_value(ptr %717, !1293, !DIExpression(), !2959)
  %723 = getelementptr i8, ptr %716, i64 20, !dbg !2961
  %724 = load i32, ptr %723, align 4, !dbg !2961, !tbaa !1188
    #dbg_value(i32 %724, !1299, !DIExpression(), !2959)
  %725 = getelementptr i8, ptr %717, i64 20, !dbg !2962
  %726 = load i32, ptr %725, align 4, !dbg !2962, !tbaa !1188
    #dbg_value(i32 %726, !1300, !DIExpression(), !2959)
  %727 = sub i32 %724, %726, !dbg !2963
    #dbg_value(i32 %727, !1299, !DIExpression(), !2959)
  %728 = icmp eq i32 %727, 0, !dbg !2963
  br i1 %728, label %729, label %748, !dbg !2963

729:                                              ; preds = %715
  %730 = getelementptr i8, ptr %716, i64 24, !dbg !2964
    #dbg_value(ptr %730, !1296, !DIExpression(), !2959)
  %731 = sext i32 %726 to i64, !dbg !2965
  %732 = getelementptr i32, ptr %730, i64 %731, !dbg !2965
    #dbg_value(ptr %732, !1294, !DIExpression(), !2959)
  %733 = getelementptr i8, ptr %717, i64 24, !dbg !2966
    #dbg_value(ptr %733, !1298, !DIExpression(), !2959)
  %734 = getelementptr i32, ptr %733, i64 %731, !dbg !2967
    #dbg_value(ptr %734, !1297, !DIExpression(), !2959)
  br label %735, !dbg !2968

735:                                              ; preds = %746, %729
  %736 = phi ptr [ %734, %729 ], [ %740, %746 ], !dbg !2959
  %737 = phi ptr [ %732, %729 ], [ %738, %746 ], !dbg !2959
    #dbg_value(ptr %737, !1294, !DIExpression(), !2959)
    #dbg_value(ptr %736, !1297, !DIExpression(), !2959)
  %738 = getelementptr i8, ptr %737, i64 -4, !dbg !2969
    #dbg_value(ptr %738, !1294, !DIExpression(), !2959)
  %739 = load i32, ptr %738, align 4, !dbg !2970, !tbaa !202
  %740 = getelementptr i8, ptr %736, i64 -4, !dbg !2971
    #dbg_value(ptr %740, !1297, !DIExpression(), !2959)
  %741 = load i32, ptr %740, align 4, !dbg !2972, !tbaa !202
  %742 = icmp eq i32 %739, %741, !dbg !2973
  br i1 %742, label %746, label %743, !dbg !2973

743:                                              ; preds = %735
  %744 = icmp ult i32 %739, %741, !dbg !2974
  %745 = select i1 %744, i32 -1, i32 1, !dbg !2975
  br label %748, !dbg !2976

746:                                              ; preds = %735
  %747 = icmp ugt ptr %738, %730, !dbg !2977
  br i1 %747, label %735, label %748, !dbg !2977

748:                                              ; preds = %746, %715, %743
  %749 = phi i32 [ %745, %743 ], [ %727, %715 ], [ 0, %746 ], !dbg !2959
    #dbg_value(i32 %749, !2332, !DIExpression(), !2399)
  %750 = tail call fastcc ptr @diff(ptr noundef %598, ptr noundef %718), !dbg !2978
    #dbg_value(ptr %750, !2350, !DIExpression(), !2399)
  %751 = icmp eq ptr %750, null, !dbg !2979
  br i1 %751, label %1046, label %752, !dbg !2981

752:                                              ; preds = %748
  %753 = getelementptr i8, ptr %750, i64 16, !dbg !2982
  %754 = load i32, ptr %753, align 8, !dbg !2982, !tbaa !1286
  %755 = icmp eq i32 %754, 0, !dbg !2983
  br i1 %755, label %756, label %781, !dbg !2983

756:                                              ; preds = %752
    #dbg_value(ptr %716, !1288, !DIExpression(), !2984)
    #dbg_value(ptr %750, !1293, !DIExpression(), !2984)
  %757 = load i32, ptr %723, align 4, !dbg !2986, !tbaa !1188
    #dbg_value(i32 %757, !1299, !DIExpression(), !2984)
  %758 = getelementptr i8, ptr %750, i64 20, !dbg !2987
  %759 = load i32, ptr %758, align 4, !dbg !2987, !tbaa !1188
    #dbg_value(i32 %759, !1300, !DIExpression(), !2984)
  %760 = sub i32 %757, %759, !dbg !2988
    #dbg_value(i32 %760, !1299, !DIExpression(), !2984)
  %761 = icmp eq i32 %760, 0, !dbg !2988
  br i1 %761, label %762, label %781, !dbg !2988

762:                                              ; preds = %756
  %763 = getelementptr i8, ptr %716, i64 24, !dbg !2989
    #dbg_value(ptr %763, !1296, !DIExpression(), !2984)
  %764 = sext i32 %759 to i64, !dbg !2990
  %765 = getelementptr i32, ptr %763, i64 %764, !dbg !2990
    #dbg_value(ptr %765, !1294, !DIExpression(), !2984)
  %766 = getelementptr i8, ptr %750, i64 24, !dbg !2991
    #dbg_value(ptr %766, !1298, !DIExpression(), !2984)
  %767 = getelementptr i32, ptr %766, i64 %764, !dbg !2992
    #dbg_value(ptr %767, !1297, !DIExpression(), !2984)
  br label %768, !dbg !2993

768:                                              ; preds = %779, %762
  %769 = phi ptr [ %767, %762 ], [ %773, %779 ], !dbg !2984
  %770 = phi ptr [ %765, %762 ], [ %771, %779 ], !dbg !2984
    #dbg_value(ptr %770, !1294, !DIExpression(), !2984)
    #dbg_value(ptr %769, !1297, !DIExpression(), !2984)
  %771 = getelementptr i8, ptr %770, i64 -4, !dbg !2994
    #dbg_value(ptr %771, !1294, !DIExpression(), !2984)
  %772 = load i32, ptr %771, align 4, !dbg !2995, !tbaa !202
  %773 = getelementptr i8, ptr %769, i64 -4, !dbg !2996
    #dbg_value(ptr %773, !1297, !DIExpression(), !2984)
  %774 = load i32, ptr %773, align 4, !dbg !2997, !tbaa !202
  %775 = icmp eq i32 %772, %774, !dbg !2998
  br i1 %775, label %779, label %776, !dbg !2998

776:                                              ; preds = %768
  %777 = icmp ult i32 %772, %774, !dbg !2999
  %778 = select i1 %777, i32 -1, i32 1, !dbg !3000
  br label %781, !dbg !3001

779:                                              ; preds = %768
  %780 = icmp ugt ptr %771, %763, !dbg !3002
  br i1 %780, label %768, label %781, !dbg !3002

781:                                              ; preds = %779, %776, %756, %752
  %782 = phi i32 [ 1, %752 ], [ %778, %776 ], [ %760, %756 ], [ 0, %779 ], !dbg !2983
    #dbg_value(i32 %782, !2333, !DIExpression(), !2399)
    #dbg_value(ptr poison, !1238, !DIExpression(), !3003)
    #dbg_value(ptr %750, !1244, !DIExpression(), !3003)
    #dbg_value(ptr null, !2350, !DIExpression(), !2399)
  tail call void @free(ptr noundef nonnull %750), !dbg !3005
  %783 = or i32 %782, %714, !dbg !3006
  %784 = icmp eq i32 %783, 0, !dbg !3006
  %785 = and i1 %713, %784, !dbg !3006
  br i1 %785, label %786, label %794, !dbg !3006

786:                                              ; preds = %781
  %787 = icmp eq i32 %722, 57, !dbg !3008
  br i1 %787, label %856, label %788, !dbg !3008

788:                                              ; preds = %786
  %789 = icmp sgt i32 %749, 0, !dbg !3011
  %790 = add i32 %721, 49
  %791 = select i1 %789, i32 %790, i32 %722, !dbg !3011
    #dbg_value(i32 %791, !2326, !DIExpression(), !2399)
  %792 = trunc i32 %791 to i8, !dbg !3013
  %793 = getelementptr i8, ptr %720, i64 1, !dbg !3014
    #dbg_value(ptr %793, !2358, !DIExpression(), !2399)
  store i8 %792, ptr %720, align 1, !dbg !3015, !tbaa !176
  br label %1019, !dbg !3016

794:                                              ; preds = %781
  %795 = icmp slt i32 %749, 0, !dbg !3017
  br i1 %795, label %800, label %796, !dbg !3018

796:                                              ; preds = %794
  %797 = or i32 %749, %714, !dbg !3019
  %798 = icmp eq i32 %797, 0, !dbg !3019
  %799 = and i1 %713, %798, !dbg !3019
  br i1 %799, label %800, label %852, !dbg !3019

800:                                              ; preds = %796, %794
  %801 = getelementptr i8, ptr %716, i64 24, !dbg !3020
  %802 = load i32, ptr %801, align 8, !dbg !3022, !tbaa !202
  %803 = icmp eq i32 %802, 0, !dbg !3022
  br i1 %803, label %804, label %809, !dbg !3023

804:                                              ; preds = %800
  %805 = load i32, ptr %723, align 4, !dbg !3024, !tbaa !1188
  %806 = icmp sgt i32 %805, 1, !dbg !3025
  %807 = icmp sgt i32 %782, 0
  %808 = and i1 %807, %806, !dbg !3023
  br i1 %808, label %811, label %847, !dbg !3023

809:                                              ; preds = %800
  %810 = icmp sgt i32 %782, 0, !dbg !3026
  br i1 %810, label %811, label %847, !dbg !3026

811:                                              ; preds = %804, %809
  %812 = tail call fastcc ptr @lshift(ptr noundef nonnull %716, i32 noundef 1), !dbg !3028
    #dbg_value(ptr %812, !2348, !DIExpression(), !2399)
  %813 = icmp eq ptr %812, null, !dbg !3030
  br i1 %813, label %1046, label %814, !dbg !3032

814:                                              ; preds = %811
    #dbg_value(ptr %812, !1288, !DIExpression(), !3033)
    #dbg_value(ptr %598, !1293, !DIExpression(), !3033)
  %815 = getelementptr i8, ptr %812, i64 20, !dbg !3035
  %816 = load i32, ptr %815, align 4, !dbg !3035, !tbaa !1188
    #dbg_value(i32 %816, !1299, !DIExpression(), !3033)
  %817 = getelementptr i8, ptr %598, i64 20, !dbg !3036
  %818 = load i32, ptr %817, align 4, !dbg !3036, !tbaa !1188
    #dbg_value(i32 %818, !1300, !DIExpression(), !3033)
    #dbg_value(!DIArgList(i32 %816, i32 %818), !1299, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_arg, 1, DW_OP_minus, DW_OP_stack_value), !3033)
  %819 = icmp eq i32 %816, %818, !dbg !3037
  br i1 %819, label %820, label %838, !dbg !3037

820:                                              ; preds = %814
  %821 = getelementptr i8, ptr %812, i64 24, !dbg !3038
    #dbg_value(ptr %821, !1296, !DIExpression(), !3033)
  %822 = sext i32 %816 to i64, !dbg !3039
  %823 = getelementptr i32, ptr %821, i64 %822, !dbg !3039
    #dbg_value(ptr %823, !1294, !DIExpression(), !3033)
  %824 = getelementptr i8, ptr %598, i64 24, !dbg !3040
    #dbg_value(ptr %824, !1298, !DIExpression(), !3033)
  %825 = getelementptr i32, ptr %824, i64 %822, !dbg !3041
    #dbg_value(ptr %825, !1297, !DIExpression(), !3033)
  br label %826, !dbg !3042

826:                                              ; preds = %836, %820
  %827 = phi ptr [ %825, %820 ], [ %831, %836 ], !dbg !3033
  %828 = phi ptr [ %823, %820 ], [ %829, %836 ], !dbg !3033
    #dbg_value(ptr %828, !1294, !DIExpression(), !3033)
    #dbg_value(ptr %827, !1297, !DIExpression(), !3033)
  %829 = getelementptr i8, ptr %828, i64 -4, !dbg !3043
    #dbg_value(ptr %829, !1294, !DIExpression(), !3033)
  %830 = load i32, ptr %829, align 4, !dbg !3044, !tbaa !202
  %831 = getelementptr i8, ptr %827, i64 -4, !dbg !3045
    #dbg_value(ptr %831, !1297, !DIExpression(), !3033)
  %832 = load i32, ptr %831, align 4, !dbg !3046, !tbaa !202
  %833 = icmp eq i32 %830, %832, !dbg !3047
  br i1 %833, label %836, label %834, !dbg !3047

834:                                              ; preds = %826
  %835 = icmp ult i32 %830, %832, !dbg !3048
  br i1 %835, label %847, label %844, !dbg !3049

836:                                              ; preds = %826
  %837 = icmp ugt ptr %829, %821, !dbg !3050
  br i1 %837, label %826, label %841, !dbg !3050

838:                                              ; preds = %814
  %839 = sub i32 %816, %818, !dbg !3037
    #dbg_value(i32 %839, !1299, !DIExpression(), !3033)
    #dbg_value(i32 %839, !2333, !DIExpression(), !2399)
  %840 = icmp sgt i32 %839, 0, !dbg !3051
  br i1 %840, label %844, label %847, !dbg !3053

841:                                              ; preds = %836
    #dbg_value(i32 0, !2333, !DIExpression(), !2399)
  %842 = and i32 %721, 1
  %843 = icmp eq i32 %842, 0
  br i1 %843, label %847, label %844, !dbg !3054

844:                                              ; preds = %834, %841, %838
  %845 = add i32 %721, 49, !dbg !3055
    #dbg_value(i32 %845, !2326, !DIExpression(), !2399)
  %846 = icmp eq i32 %722, 57, !dbg !3056
  br i1 %846, label %856, label %847, !dbg !3057

847:                                              ; preds = %838, %834, %809, %844, %841, %804
  %848 = phi ptr [ %812, %844 ], [ %812, %841 ], [ %716, %804 ], [ %716, %809 ], [ %812, %834 ], [ %812, %838 ], !dbg !2399
  %849 = phi i32 [ %845, %844 ], [ %722, %841 ], [ %722, %804 ], [ %722, %809 ], [ %722, %834 ], [ %722, %838 ], !dbg !3058
    #dbg_value(ptr %848, !2348, !DIExpression(), !2399)
    #dbg_value(i32 %849, !2326, !DIExpression(), !2399)
    #dbg_label(!2379, !3059)
  %850 = trunc i32 %849 to i8, !dbg !3060
  %851 = getelementptr i8, ptr %720, i64 1, !dbg !3061
    #dbg_value(ptr %851, !2358, !DIExpression(), !2399)
  store i8 %850, ptr %720, align 1, !dbg !3062, !tbaa !176
  br label %1019, !dbg !3063

852:                                              ; preds = %796
  %853 = icmp sgt i32 %782, 0, !dbg !3064
  br i1 %853, label %854, label %863, !dbg !3064

854:                                              ; preds = %852
  %855 = icmp eq i32 %722, 57, !dbg !3065
  br i1 %855, label %856, label %859, !dbg !3065

856:                                              ; preds = %854, %844, %786
  %857 = phi ptr [ %716, %786 ], [ %812, %844 ], [ %716, %854 ], !dbg !2399
    #dbg_value(ptr %857, !2348, !DIExpression(), !2399)
    #dbg_label(!2387, !3066)
  %858 = getelementptr i8, ptr %720, i64 1, !dbg !3067
    #dbg_value(ptr %858, !2358, !DIExpression(), !2399)
  store i8 57, ptr %720, align 1, !dbg !3068, !tbaa !176
  br label %945, !dbg !3069

859:                                              ; preds = %854
  %860 = trunc i32 %721 to i8, !dbg !3070
  %861 = add i8 %860, 49, !dbg !3070
  %862 = getelementptr i8, ptr %720, i64 1, !dbg !3071
    #dbg_value(ptr %862, !2358, !DIExpression(), !2399)
  store i8 %861, ptr %720, align 1, !dbg !3072, !tbaa !176
  br label %1019, !dbg !3073

863:                                              ; preds = %852
  %864 = trunc i32 %722 to i8, !dbg !3074
  %865 = getelementptr i8, ptr %720, i64 1, !dbg !3075
    #dbg_value(ptr %865, !2358, !DIExpression(), !2399)
  store i8 %864, ptr %720, align 1, !dbg !3076, !tbaa !176
  %866 = icmp eq i32 %719, %637, !dbg !3077
  br i1 %866, label %906, label %867, !dbg !3077

867:                                              ; preds = %863
  %868 = tail call fastcc ptr @multadd(ptr noundef %716, i32 noundef 10, i32 noundef 0), !dbg !3079
    #dbg_value(ptr %868, !2348, !DIExpression(), !2399)
  %869 = icmp eq ptr %868, null, !dbg !3080
  br i1 %869, label %1046, label %870, !dbg !3082

870:                                              ; preds = %867
  %871 = icmp eq ptr %717, %718, !dbg !3083
  br i1 %871, label %872, label %875, !dbg !3083

872:                                              ; preds = %870
  %873 = tail call fastcc ptr @multadd(ptr noundef %718, i32 noundef 10, i32 noundef 0), !dbg !3085
    #dbg_value(ptr %873, !2352, !DIExpression(), !2399)
    #dbg_value(ptr %873, !2351, !DIExpression(), !2399)
  %874 = icmp eq ptr %873, null, !dbg !3087
  br i1 %874, label %1046, label %881, !dbg !3089

875:                                              ; preds = %870
  %876 = tail call fastcc ptr @multadd(ptr noundef %717, i32 noundef 10, i32 noundef 0), !dbg !3090
    #dbg_value(ptr %876, !2351, !DIExpression(), !2399)
  %877 = icmp eq ptr %876, null, !dbg !3092
  br i1 %877, label %1046, label %878, !dbg !3094

878:                                              ; preds = %875
  %879 = tail call fastcc ptr @multadd(ptr noundef %718, i32 noundef 10, i32 noundef 0), !dbg !3095
    #dbg_value(ptr %879, !2352, !DIExpression(), !2399)
  %880 = icmp eq ptr %879, null, !dbg !3096
  br i1 %880, label %1046, label %881, !dbg !3098

881:                                              ; preds = %872, %878
  %882 = phi ptr [ %873, %872 ], [ %876, %878 ], !dbg !3099
  %883 = phi ptr [ %873, %872 ], [ %879, %878 ], !dbg !3099
    #dbg_value(ptr %883, !2352, !DIExpression(), !2399)
    #dbg_value(ptr %882, !2351, !DIExpression(), !2399)
  %884 = add i32 %719, 1, !dbg !3100
    #dbg_value(i32 %884, !2327, !DIExpression(), !2399)
  br label %715, !dbg !3101, !llvm.loop !3102

885:                                              ; preds = %684, %902
  %886 = phi ptr [ %903, %902 ], [ %635, %684 ], !dbg !2399
  %887 = phi i32 [ %905, %902 ], [ 1, %684 ], !dbg !3105
  %888 = phi ptr [ %892, %902 ], [ %161, %684 ], !dbg !2399
    #dbg_value(ptr %886, !2348, !DIExpression(), !2399)
    #dbg_value(ptr %888, !2358, !DIExpression(), !2399)
    #dbg_value(i32 %887, !2327, !DIExpression(), !2399)
  %889 = tail call fastcc i32 @quorem(ptr noundef %886, ptr noundef %598), !dbg !3106
  %890 = add i32 %889, 48, !dbg !3109
    #dbg_value(i32 %890, !2326, !DIExpression(), !2399)
  %891 = trunc i32 %890 to i8, !dbg !3110
  %892 = getelementptr i8, ptr %888, i64 1, !dbg !3111
    #dbg_value(ptr %892, !2358, !DIExpression(), !2399)
  store i8 %891, ptr %888, align 1, !dbg !3112, !tbaa !176
  %893 = getelementptr i8, ptr %886, i64 24, !dbg !3113
  %894 = load i32, ptr %893, align 8, !dbg !3115, !tbaa !202
  %895 = icmp eq i32 %894, 0, !dbg !3115
  br i1 %895, label %896, label %900, !dbg !3116

896:                                              ; preds = %885
  %897 = getelementptr i8, ptr %886, i64 20, !dbg !3117
  %898 = load i32, ptr %897, align 4, !dbg !3117, !tbaa !1188
  %899 = icmp slt i32 %898, 2, !dbg !3118
  br i1 %899, label %1019, label %900, !dbg !3116

900:                                              ; preds = %896, %885
  %901 = icmp eq i32 %887, %685, !dbg !3119
  br i1 %901, label %906, label %902, !dbg !3119

902:                                              ; preds = %900
  %903 = tail call fastcc ptr @multadd(ptr noundef nonnull %886, i32 noundef 10, i32 noundef 0), !dbg !3121
    #dbg_value(ptr %903, !2348, !DIExpression(), !2399)
  %904 = icmp eq ptr %903, null, !dbg !3122
  %905 = add nuw i32 %887, 1, !dbg !3124
    #dbg_value(i32 %905, !2327, !DIExpression(), !2399)
  br i1 %904, label %1046, label %885, !dbg !3125, !llvm.loop !3126

906:                                              ; preds = %863, %900
  %907 = phi ptr [ %886, %900 ], [ %716, %863 ], !dbg !3128
  %908 = phi ptr [ null, %900 ], [ %717, %863 ], !dbg !2399
  %909 = phi ptr [ %636, %900 ], [ %718, %863 ], !dbg !2399
  %910 = phi i32 [ %890, %900 ], [ %722, %863 ], !dbg !3129
  %911 = phi ptr [ %892, %900 ], [ %865, %863 ], !dbg !3129
    #dbg_value(ptr %909, !2352, !DIExpression(), !2399)
    #dbg_value(ptr %908, !2351, !DIExpression(), !2399)
    #dbg_value(ptr %907, !2348, !DIExpression(), !2399)
    #dbg_value(ptr %911, !2358, !DIExpression(), !2399)
    #dbg_value(i32 %910, !2326, !DIExpression(), !2399)
  %912 = tail call fastcc ptr @lshift(ptr noundef %907, i32 noundef 1), !dbg !3130
    #dbg_value(ptr %912, !2348, !DIExpression(), !2399)
  %913 = icmp eq ptr %912, null, !dbg !3131
  br i1 %913, label %1046, label %914, !dbg !3133

914:                                              ; preds = %906
    #dbg_value(ptr %912, !1288, !DIExpression(), !3134)
    #dbg_value(ptr %598, !1293, !DIExpression(), !3134)
  %915 = getelementptr i8, ptr %912, i64 20, !dbg !3136
  %916 = load i32, ptr %915, align 4, !dbg !3136, !tbaa !1188
    #dbg_value(i32 %916, !1299, !DIExpression(), !3134)
  %917 = getelementptr i8, ptr %598, i64 20, !dbg !3137
  %918 = load i32, ptr %917, align 4, !dbg !3137, !tbaa !1188
    #dbg_value(i32 %918, !1300, !DIExpression(), !3134)
    #dbg_value(!DIArgList(i32 %916, i32 %918), !1299, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_arg, 1, DW_OP_minus, DW_OP_stack_value), !3134)
  %919 = icmp eq i32 %916, %918, !dbg !3138
  br i1 %919, label %920, label %938, !dbg !3138

920:                                              ; preds = %914
  %921 = getelementptr i8, ptr %912, i64 24, !dbg !3139
    #dbg_value(ptr %921, !1296, !DIExpression(), !3134)
  %922 = sext i32 %916 to i64, !dbg !3140
  %923 = getelementptr i32, ptr %921, i64 %922, !dbg !3140
    #dbg_value(ptr %923, !1294, !DIExpression(), !3134)
  %924 = getelementptr i8, ptr %598, i64 24, !dbg !3141
    #dbg_value(ptr %924, !1298, !DIExpression(), !3134)
  %925 = getelementptr i32, ptr %924, i64 %922, !dbg !3142
    #dbg_value(ptr %925, !1297, !DIExpression(), !3134)
  br label %926, !dbg !3143

926:                                              ; preds = %936, %920
  %927 = phi ptr [ %925, %920 ], [ %931, %936 ], !dbg !3134
  %928 = phi ptr [ %923, %920 ], [ %929, %936 ], !dbg !3134
    #dbg_value(ptr %928, !1294, !DIExpression(), !3134)
    #dbg_value(ptr %927, !1297, !DIExpression(), !3134)
  %929 = getelementptr i8, ptr %928, i64 -4, !dbg !3144
    #dbg_value(ptr %929, !1294, !DIExpression(), !3134)
  %930 = load i32, ptr %929, align 4, !dbg !3145, !tbaa !202
  %931 = getelementptr i8, ptr %927, i64 -4, !dbg !3146
    #dbg_value(ptr %931, !1297, !DIExpression(), !3134)
  %932 = load i32, ptr %931, align 4, !dbg !3147, !tbaa !202
  %933 = icmp eq i32 %930, %932, !dbg !3148
  br i1 %933, label %936, label %934, !dbg !3148

934:                                              ; preds = %926
  %935 = icmp ult i32 %930, %932, !dbg !3149
  br i1 %935, label %944, label %945, !dbg !3150

936:                                              ; preds = %926
  %937 = icmp ugt ptr %929, %921, !dbg !3151
  br i1 %937, label %926, label %941, !dbg !3151

938:                                              ; preds = %914
  %939 = sub i32 %916, %918, !dbg !3138
    #dbg_value(i32 %939, !1299, !DIExpression(), !3134)
    #dbg_value(i32 %939, !2332, !DIExpression(), !2399)
  %940 = icmp sgt i32 %939, 0, !dbg !3152
  br i1 %940, label %945, label %944, !dbg !3153

941:                                              ; preds = %936
  %942 = and i32 %910, 1
  %943 = icmp eq i32 %942, 0
  br i1 %943, label %944, label %945, !dbg !3154

944:                                              ; preds = %934, %938, %941
  br label %1014, !dbg !3155

945:                                              ; preds = %934, %941, %938, %856
  %946 = phi ptr [ %912, %938 ], [ %912, %941 ], [ %857, %856 ], [ %912, %934 ], !dbg !2399
  %947 = phi ptr [ %908, %938 ], [ %908, %941 ], [ %717, %856 ], [ %908, %934 ], !dbg !2399
  %948 = phi ptr [ %909, %938 ], [ %909, %941 ], [ %718, %856 ], [ %909, %934 ], !dbg !2399
  %949 = phi ptr [ %911, %938 ], [ %911, %941 ], [ %858, %856 ], [ %911, %934 ], !dbg !3058
    #dbg_value(ptr %948, !2352, !DIExpression(), !2399)
    #dbg_value(ptr %947, !2351, !DIExpression(), !2399)
    #dbg_value(ptr %946, !2348, !DIExpression(), !2399)
    #dbg_value(ptr %949, !2358, !DIExpression(), !2399)
    #dbg_label(!2392, !3157)
  %950 = freeze ptr %949, !dbg !3158
  %951 = ptrtoint ptr %950 to i64, !dbg !3158
  %952 = add i64 %162, 1, !dbg !3158
  %953 = ptrtoint ptr %950 to i64, !dbg !3158
  %954 = sub i64 %952, %953, !dbg !3158
  %955 = getelementptr i8, ptr %950, i64 %954, !dbg !3158
  %956 = sub i64 %162, %953, !dbg !3158
  %957 = getelementptr i8, ptr %950, i64 %956, !dbg !3158
  %958 = sub i64 %951, %162, !dbg !3158
  %959 = add i64 %958, -1, !dbg !3158
  %960 = and i64 %958, 3, !dbg !3158
  %961 = icmp eq i64 %960, 0, !dbg !3158
  br i1 %961, label %971, label %962, !dbg !3158

962:                                              ; preds = %945, %968
  %963 = phi ptr [ %965, %968 ], [ %950, %945 ], !dbg !2399
  %964 = phi i64 [ %969, %968 ], [ 0, %945 ]
    #dbg_value(ptr %963, !2358, !DIExpression(), !2399)
  %965 = getelementptr i8, ptr %963, i64 -1, !dbg !3159
    #dbg_value(ptr %965, !2358, !DIExpression(), !2399)
  %966 = load i8, ptr %965, align 1, !dbg !3160, !tbaa !176
  %967 = icmp eq i8 %966, 57, !dbg !3161
  br i1 %967, label %968, label %1005, !dbg !3158

968:                                              ; preds = %962
  %969 = add i64 %964, 1, !dbg !3162
  %970 = icmp eq i64 %969, %960, !dbg !3162
  br i1 %970, label %971, label %962, !dbg !3162, !llvm.loop !3164

971:                                              ; preds = %968, %945
  %972 = phi ptr [ %950, %945 ], [ %965, %968 ]
  %973 = icmp ult i64 %959, 3, !dbg !3158
  br i1 %973, label %993, label %974, !dbg !3158

974:                                              ; preds = %971, %991
  %975 = phi ptr [ %988, %991 ], [ %972, %971 ], !dbg !2399
    #dbg_value(ptr %975, !2358, !DIExpression(), !2399)
  %976 = getelementptr i8, ptr %975, i64 -1, !dbg !3159
    #dbg_value(ptr %976, !2358, !DIExpression(), !2399)
  %977 = load i8, ptr %976, align 1, !dbg !3160, !tbaa !176
  %978 = icmp eq i8 %977, 57, !dbg !3161
  br i1 %978, label %979, label %1003, !dbg !3158

979:                                              ; preds = %974
    #dbg_value(ptr %976, !2358, !DIExpression(), !2399)
  %980 = getelementptr i8, ptr %975, i64 -2, !dbg !3159
    #dbg_value(ptr %980, !2358, !DIExpression(), !2399)
  %981 = load i8, ptr %980, align 1, !dbg !3160, !tbaa !176
  %982 = icmp eq i8 %981, 57, !dbg !3161
  br i1 %982, label %983, label %1000, !dbg !3158

983:                                              ; preds = %979
    #dbg_value(ptr %980, !2358, !DIExpression(), !2399)
  %984 = getelementptr i8, ptr %975, i64 -3, !dbg !3159
    #dbg_value(ptr %984, !2358, !DIExpression(), !2399)
  %985 = load i8, ptr %984, align 1, !dbg !3160, !tbaa !176
  %986 = icmp eq i8 %985, 57, !dbg !3161
  br i1 %986, label %987, label %997, !dbg !3158

987:                                              ; preds = %983
    #dbg_value(ptr %984, !2358, !DIExpression(), !2399)
  %988 = getelementptr i8, ptr %975, i64 -4, !dbg !3159
    #dbg_value(ptr %988, !2358, !DIExpression(), !2399)
  %989 = load i8, ptr %988, align 1, !dbg !3160, !tbaa !176
  %990 = icmp eq i8 %989, 57, !dbg !3161
  br i1 %990, label %991, label %995, !dbg !3158

991:                                              ; preds = %987
  %992 = icmp eq ptr %988, %161, !dbg !3162
  br i1 %992, label %993, label %974, !dbg !3162, !llvm.loop !3165

993:                                              ; preds = %991, %971
  %994 = add i32 %638, 1, !dbg !3167
    #dbg_value(i32 %994, !2334, !DIExpression(), !2399)
    #dbg_value(ptr %955, !2358, !DIExpression(), !2399)
  store i8 49, ptr %957, align 1, !dbg !3169, !tbaa !176
  br label %1019, !dbg !3170

995:                                              ; preds = %987
  %996 = getelementptr i8, ptr %975, i64 -3
  br label %1005

997:                                              ; preds = %983
  %998 = getelementptr i8, ptr %975, i64 -2
  %999 = getelementptr i8, ptr %975, i64 -3
  br label %1005

1000:                                             ; preds = %979
  %1001 = getelementptr i8, ptr %975, i64 -1
  %1002 = getelementptr i8, ptr %975, i64 -2
  br label %1005

1003:                                             ; preds = %974
  %1004 = getelementptr i8, ptr %975, i64 -1
  br label %1005

1005:                                             ; preds = %962, %995, %997, %1000, %1003
  %1006 = phi ptr [ %996, %995 ], [ %998, %997 ], [ %1001, %1000 ], [ %975, %1003 ], [ %963, %962 ], !dbg !2399
  %1007 = phi ptr [ %988, %995 ], [ %999, %997 ], [ %1002, %1000 ], [ %1004, %1003 ], [ %965, %962 ], !dbg !3159
  %1008 = phi i8 [ %989, %995 ], [ %985, %997 ], [ %981, %1000 ], [ %977, %1003 ], [ %966, %962 ], !dbg !3160
  %1009 = and i8 %1008, 1
  %1010 = icmp eq i8 %1009, 0
  %1011 = and i1 %498, %1010, !dbg !3171
  br i1 %1011, label %1019, label %1012, !dbg !3171

1012:                                             ; preds = %1005
  %1013 = add i8 %1008, 1, !dbg !3173
  store i8 %1013, ptr %1007, align 1, !dbg !3173, !tbaa !176
  br label %1019, !dbg !3173

1014:                                             ; preds = %944, %1014
  %1015 = phi ptr [ %1016, %1014 ], [ %911, %944 ], !dbg !2399
    #dbg_value(ptr %1015, !2358, !DIExpression(), !2399)
  %1016 = getelementptr i8, ptr %1015, i64 -1, !dbg !3174
    #dbg_value(ptr %1016, !2358, !DIExpression(), !2399)
  %1017 = load i8, ptr %1016, align 1, !dbg !3175, !tbaa !176
  %1018 = icmp eq i8 %1017, 48, !dbg !3176
  br i1 %1018, label %1014, label %1019, !dbg !3155, !llvm.loop !3177

1019:                                             ; preds = %896, %1014, %1012, %1005, %993, %859, %847, %788, %676, %671
  %1020 = phi ptr [ %677, %676 ], [ %672, %671 ], [ %946, %993 ], [ %946, %1005 ], [ %946, %1012 ], [ %716, %788 ], [ %848, %847 ], [ %716, %859 ], [ %912, %1014 ], [ %886, %896 ], !dbg !2399
  %1021 = phi ptr [ null, %676 ], [ null, %671 ], [ %947, %993 ], [ %947, %1005 ], [ %947, %1012 ], [ %717, %788 ], [ %717, %847 ], [ %717, %859 ], [ %908, %1014 ], [ null, %896 ], !dbg !2399
  %1022 = phi ptr [ %678, %676 ], [ %673, %671 ], [ %948, %993 ], [ %948, %1005 ], [ %948, %1012 ], [ %718, %788 ], [ %718, %847 ], [ %718, %859 ], [ %909, %1014 ], [ %636, %896 ], !dbg !2399
  %1023 = phi ptr [ %679, %676 ], [ %674, %671 ], [ %598, %993 ], [ %598, %1005 ], [ %598, %1012 ], [ %598, %788 ], [ %598, %847 ], [ %598, %859 ], [ %598, %1014 ], [ %598, %896 ], !dbg !2399
  %1024 = phi i32 [ %682, %676 ], [ %675, %671 ], [ %994, %993 ], [ %638, %1005 ], [ %638, %1012 ], [ %638, %788 ], [ %638, %847 ], [ %638, %859 ], [ %638, %1014 ], [ %638, %896 ], !dbg !2399
  %1025 = phi ptr [ %681, %676 ], [ %161, %671 ], [ %955, %993 ], [ %1006, %1005 ], [ %1006, %1012 ], [ %793, %788 ], [ %851, %847 ], [ %862, %859 ], [ %1015, %1014 ], [ %892, %896 ], !dbg !2399
    #dbg_value(ptr %1022, !2352, !DIExpression(), !2399)
    #dbg_value(ptr %1021, !2351, !DIExpression(), !2399)
    #dbg_value(ptr %1020, !2348, !DIExpression(), !2399)
    #dbg_value(ptr %1025, !2358, !DIExpression(), !2399)
    #dbg_value(i32 %1024, !2334, !DIExpression(), !2399)
    #dbg_label(!2395, !3179)
    #dbg_value(ptr poison, !1238, !DIExpression(), !3180)
    #dbg_value(ptr %1023, !1244, !DIExpression(), !3180)
    #dbg_value(ptr null, !2353, !DIExpression(), !2399)
  %1026 = icmp eq ptr %1023, null, !dbg !3182
  br i1 %1026, label %1028, label %1027, !dbg !3182

1027:                                             ; preds = %1019
  tail call void @free(ptr noundef nonnull %1023), !dbg !3183
  br label %1028, !dbg !3183

1028:                                             ; preds = %1019, %1027
  %1029 = icmp eq ptr %1022, null, !dbg !3184
  br i1 %1029, label %1036, label %1030, !dbg !3184

1030:                                             ; preds = %1028
  %1031 = icmp eq ptr %1021, null, !dbg !3186
  %1032 = icmp eq ptr %1021, %1022
  %1033 = or i1 %1031, %1032, !dbg !3189
  br i1 %1033, label %1035, label %1034, !dbg !3189

1034:                                             ; preds = %1030
    #dbg_value(ptr poison, !1238, !DIExpression(), !3190)
    #dbg_value(ptr %1021, !1244, !DIExpression(), !3190)
    #dbg_value(ptr null, !2351, !DIExpression(), !2399)
  tail call void @free(ptr noundef nonnull %1021), !dbg !3192
  br label %1035, !dbg !3193

1035:                                             ; preds = %1034, %1030
    #dbg_value(ptr poison, !1238, !DIExpression(), !3194)
    #dbg_value(ptr %1022, !1244, !DIExpression(), !3194)
    #dbg_value(ptr null, !2352, !DIExpression(), !2399)
  tail call void @free(ptr noundef nonnull %1022), !dbg !3196
  br label %1036, !dbg !3197

1036:                                             ; preds = %300, %330, %469, %279, %371, %1028, %1035, %464, %397
  %1037 = phi ptr [ %1020, %1028 ], [ %1020, %1035 ], [ %53, %464 ], [ %53, %397 ], [ %53, %371 ], [ %53, %279 ], [ %53, %469 ], [ %53, %330 ], [ %53, %300 ], !dbg !3198
  %1038 = phi i32 [ %1024, %1028 ], [ %1024, %1035 ], [ %468, %464 ], [ %113, %397 ], [ %113, %371 ], [ %255, %279 ], [ %113, %469 ], [ %255, %330 ], [ %255, %300 ], !dbg !2399
  %1039 = phi ptr [ %1025, %1028 ], [ %1025, %1035 ], [ %466, %464 ], [ %392, %397 ], [ %379, %371 ], [ %278, %279 ], [ %481, %469 ], [ %331, %330 ], [ %309, %300 ], !dbg !2399
    #dbg_value(ptr %1039, !2358, !DIExpression(), !2399)
    #dbg_value(i32 %1038, !2334, !DIExpression(), !2399)
    #dbg_label(!2396, !3199)
    #dbg_value(ptr poison, !1238, !DIExpression(), !3200)
    #dbg_value(ptr %1037, !1244, !DIExpression(), !3200)
    #dbg_value(ptr null, !2348, !DIExpression(), !2399)
  %1040 = icmp eq ptr %1037, null, !dbg !3202
  br i1 %1040, label %1042, label %1041, !dbg !3202

1041:                                             ; preds = %1036
  tail call void @free(ptr noundef nonnull %1037), !dbg !3203
  br label %1042, !dbg !3203

1042:                                             ; preds = %1036, %1041
  store i8 0, ptr %1039, align 1, !dbg !3204, !tbaa !176
  %1043 = add i32 %1038, 1, !dbg !3205
  store i32 %1043, ptr %3, align 4, !dbg !3206, !tbaa !202
  %1044 = icmp eq ptr %5, null, !dbg !3207
  br i1 %1044, label %1074, label %1045, !dbg !3207

1045:                                             ; preds = %1042
  store ptr %1039, ptr %5, align 8, !dbg !3209, !tbaa !357
  br label %1074, !dbg !3210

1046:                                             ; preds = %878, %875, %872, %867, %748, %902, %906, %811, %708, %693, %688, %631, %626
  %1047 = phi ptr [ null, %626 ], [ null, %906 ], [ %635, %688 ], [ null, %811 ], [ %635, %693 ], [ %635, %708 ], [ %628, %631 ], [ null, %902 ], [ %868, %878 ], [ %868, %875 ], [ %868, %872 ], [ null, %867 ], [ %716, %748 ], !dbg !2399
  %1048 = phi ptr [ null, %626 ], [ %908, %906 ], [ null, %688 ], [ %717, %811 ], [ %692, %693 ], [ %692, %708 ], [ null, %631 ], [ null, %902 ], [ %876, %878 ], [ null, %875 ], [ null, %872 ], [ %717, %867 ], [ %717, %748 ], !dbg !2399
  %1049 = phi ptr [ %527, %626 ], [ %909, %906 ], [ null, %688 ], [ %718, %811 ], [ null, %693 ], [ null, %708 ], [ null, %631 ], [ %636, %902 ], [ null, %878 ], [ %718, %875 ], [ null, %872 ], [ %718, %867 ], [ %718, %748 ], !dbg !2399
    #dbg_value(ptr %598, !2353, !DIExpression(), !2399)
    #dbg_value(ptr %1049, !2352, !DIExpression(), !2399)
    #dbg_value(ptr %1048, !2351, !DIExpression(), !2399)
    #dbg_value(ptr %1047, !2348, !DIExpression(), !2399)
    #dbg_label(!2397, !3211)
  %1050 = icmp eq ptr %598, null, !dbg !3212
  br i1 %1050, label %1056, label %1051, !dbg !3212

1051:                                             ; preds = %588, %1046
  %1052 = phi ptr [ %598, %1046 ], [ %538, %588 ]
  %1053 = phi ptr [ %1049, %1046 ], [ %527, %588 ]
  %1054 = phi ptr [ %1048, %1046 ], [ null, %588 ]
  %1055 = phi ptr [ %1047, %1046 ], [ null, %588 ]
    #dbg_value(ptr poison, !1238, !DIExpression(), !3214)
    #dbg_value(ptr %1052, !1244, !DIExpression(), !3214)
    #dbg_value(ptr null, !2353, !DIExpression(), !2399)
  tail call void @free(ptr noundef nonnull %1052), !dbg !3216
  br label %1056, !dbg !3217

1056:                                             ; preds = %525, %594, %534, %522, %1051, %1046
  %1057 = phi ptr [ %1053, %1051 ], [ %1049, %1046 ], [ %527, %594 ], [ %527, %534 ], [ %499, %522 ], [ %527, %525 ]
  %1058 = phi ptr [ %1054, %1051 ], [ %1048, %1046 ], [ null, %594 ], [ null, %534 ], [ null, %522 ], [ null, %525 ]
  %1059 = phi ptr [ %1055, %1051 ], [ %1047, %1046 ], [ %592, %594 ], [ %526, %534 ], [ null, %522 ], [ %526, %525 ]
  %1060 = icmp eq ptr %1057, null, !dbg !3218
  br i1 %1060, label %1069, label %1061, !dbg !3218

1061:                                             ; preds = %1056
  %1062 = icmp eq ptr %1058, null, !dbg !3220
  %1063 = icmp eq ptr %1058, %1057
  %1064 = or i1 %1062, %1063, !dbg !3223
  br i1 %1064, label %1066, label %1065, !dbg !3223

1065:                                             ; preds = %1061
    #dbg_value(ptr poison, !1238, !DIExpression(), !3224)
    #dbg_value(ptr %1058, !1244, !DIExpression(), !3224)
    #dbg_value(ptr null, !2351, !DIExpression(), !2399)
  tail call void @free(ptr noundef nonnull %1058), !dbg !3226
  br label %1066, !dbg !3227

1066:                                             ; preds = %519, %1065, %1061
  %1067 = phi ptr [ %1057, %1065 ], [ %1057, %1061 ], [ %517, %519 ]
  %1068 = phi ptr [ %1059, %1065 ], [ %1059, %1061 ], [ null, %519 ]
    #dbg_value(ptr poison, !1238, !DIExpression(), !3228)
    #dbg_value(ptr %1067, !1244, !DIExpression(), !3228)
    #dbg_value(ptr null, !2352, !DIExpression(), !2399)
  tail call void @free(ptr noundef nonnull %1067), !dbg !3230
  br label %1069, !dbg !3231

1069:                                             ; preds = %485, %516, %1066, %1056
  %1070 = phi ptr [ %1068, %1066 ], [ %1059, %1056 ], [ %53, %516 ], [ %53, %485 ]
  %1071 = icmp eq ptr %1070, null, !dbg !3232
  br i1 %1071, label %1073, label %1072, !dbg !3232

1072:                                             ; preds = %1069
    #dbg_value(ptr poison, !1238, !DIExpression(), !3234)
    #dbg_value(ptr %1070, !1244, !DIExpression(), !3234)
    #dbg_value(ptr null, !2348, !DIExpression(), !2399)
  tail call void @free(ptr noundef nonnull %1070), !dbg !3236
  br label %1073, !dbg !3237

1073:                                             ; preds = %1072, %1069
  tail call void @free(ptr noundef %161), !dbg !3238
  br label %1074, !dbg !3239

1074:                                             ; preds = %51, %48, %45, %41, %38, %35, %33, %30, %27, %1042, %1045, %52, %1073, %164, %147
  %1075 = phi ptr [ null, %1073 ], [ null, %164 ], [ null, %147 ], [ null, %52 ], [ %161, %1045 ], [ %161, %1042 ], [ null, %27 ], [ %28, %30 ], [ %28, %33 ], [ null, %35 ], [ %36, %38 ], [ %36, %41 ], [ null, %45 ], [ %46, %48 ], [ %46, %51 ], !dbg !2399
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %8) #21, !dbg !3240
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %7) #21, !dbg !3240
  ret ptr %1075, !dbg !3240
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.sadd.with.overflow.i32(i32, i32) #8

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite)
declare !dbg !3241 noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #14

; Function Attrs: mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(none) uwtable(sync)
define internal fastcc range(i32 0, 33) i32 @hi0bits(i32 noundef %0) unnamed_addr #15 !dbg !1461 {
    #dbg_value(i32 %0, !1460, !DIExpression(), !3243)
    #dbg_value(i32 0, !1465, !DIExpression(), !3243)
  %2 = icmp ult i32 %0, 65536, !dbg !3244
  %3 = shl nuw i32 %0, 16
  %4 = select i1 %2, i32 %3, i32 %0, !dbg !3245
  %5 = select i1 %2, i32 16, i32 0, !dbg !3245
    #dbg_value(i32 %5, !1465, !DIExpression(), !3243)
    #dbg_value(i32 %4, !1460, !DIExpression(), !3243)
  %6 = icmp ult i32 %4, 16777216, !dbg !3246
  %7 = or disjoint i32 %5, 8, !dbg !3247
  %8 = shl nuw i32 %4, 8, !dbg !3247
  %9 = select i1 %6, i32 %8, i32 %4, !dbg !3247
  %10 = select i1 %6, i32 %7, i32 %5, !dbg !3247
    #dbg_value(i32 %10, !1465, !DIExpression(), !3243)
    #dbg_value(i32 %9, !1460, !DIExpression(), !3243)
  %11 = icmp ult i32 %9, 268435456, !dbg !3248
  %12 = or disjoint i32 %10, 4, !dbg !3249
  %13 = shl nuw i32 %9, 4, !dbg !3249
  %14 = select i1 %11, i32 %13, i32 %9, !dbg !3249
  %15 = select i1 %11, i32 %12, i32 %10, !dbg !3249
    #dbg_value(i32 %15, !1465, !DIExpression(), !3243)
    #dbg_value(i32 %14, !1460, !DIExpression(), !3243)
  %16 = icmp ult i32 %14, 1073741824, !dbg !3250
  %17 = or disjoint i32 %15, 2, !dbg !3251
  %18 = shl nuw i32 %14, 2, !dbg !3251
  %19 = select i1 %16, i32 %18, i32 %14, !dbg !3251
  %20 = select i1 %16, i32 %17, i32 %15, !dbg !3251
    #dbg_value(i32 %20, !1465, !DIExpression(), !3243)
    #dbg_value(i32 %19, !1460, !DIExpression(), !3243)
  %21 = add nuw nsw i32 %20, 1, !dbg !3252
  %22 = icmp ult i32 %19, 1073741824, !dbg !3252
  %23 = select i1 %22, i32 32, i32 %21, !dbg !3252
  %24 = icmp slt i32 %19, 0, !dbg !3252
  %25 = select i1 %24, i32 %20, i32 %23, !dbg !3252
  ret i32 %25, !dbg !3253
}

; Function Attrs: nounwind sspstrong uwtable(sync)
define internal fastcc noundef ptr @multadd(ptr noundef captures(ret: address, provenance) %0, i32 noundef %1, i32 noundef range(i32 -176, 80) %2) unnamed_addr #2 !dbg !3254 {
    #dbg_value(ptr %0, !3258, !DIExpression(), !3267)
    #dbg_value(i32 %1, !3259, !DIExpression(), !3267)
    #dbg_value(i32 %2, !3260, !DIExpression(), !3267)
  %4 = getelementptr i8, ptr %0, i64 20, !dbg !3268
  %5 = load i32, ptr %4, align 4, !dbg !3268, !tbaa !1188
    #dbg_value(i32 %5, !3262, !DIExpression(), !3267)
  %6 = getelementptr i8, ptr %0, i64 24, !dbg !3269
    #dbg_value(ptr %6, !3263, !DIExpression(), !3267)
    #dbg_value(i32 0, !3261, !DIExpression(), !3267)
  %7 = sext i32 %2 to i64, !dbg !3270
    #dbg_value(i64 %7, !3264, !DIExpression(), !3267)
  %8 = sext i32 %1 to i64
  %9 = tail call i32 @llvm.smax.i32(i32 %5, i32 1), !dbg !3271
  br label %10, !dbg !3271

10:                                               ; preds = %10, %3
  %11 = phi ptr [ %6, %3 ], [ %20, %10 ], !dbg !3267
  %12 = phi i64 [ %7, %3 ], [ %18, %10 ], !dbg !3267
  %13 = phi i32 [ 0, %3 ], [ %21, %10 ], !dbg !3267
    #dbg_value(i32 %13, !3261, !DIExpression(), !3267)
    #dbg_value(i64 %12, !3264, !DIExpression(), !3267)
    #dbg_value(ptr %11, !3263, !DIExpression(), !3267)
  %14 = load i32, ptr %11, align 4, !dbg !3272, !tbaa !202
  %15 = zext i32 %14 to i64, !dbg !3272
  %16 = mul nsw i64 %15, %8, !dbg !3274
  %17 = add nsw i64 %16, %12, !dbg !3275
    #dbg_value(i64 %17, !3265, !DIExpression(), !3267)
  %18 = lshr i64 %17, 32, !dbg !3276
    #dbg_value(i64 %18, !3264, !DIExpression(), !3267)
  %19 = trunc i64 %17 to i32, !dbg !3277
  %20 = getelementptr i8, ptr %11, i64 4, !dbg !3278
    #dbg_value(ptr %20, !3263, !DIExpression(), !3267)
  store i32 %19, ptr %11, align 4, !dbg !3279, !tbaa !202
  %21 = add nuw nsw i32 %13, 1, !dbg !3280
    #dbg_value(i32 %21, !3261, !DIExpression(), !3267)
  %22 = icmp eq i32 %21, %9, !dbg !3281
  br i1 %22, label %23, label %10, !dbg !3282, !llvm.loop !3283

23:                                               ; preds = %10
  %24 = icmp ult i64 %17, 4294967296, !dbg !3285
  br i1 %24, label %61, label %25, !dbg !3285

25:                                               ; preds = %23
  %26 = getelementptr i8, ptr %0, i64 12, !dbg !3287
  %27 = load i32, ptr %26, align 4, !dbg !3287, !tbaa !1128
  %28 = icmp slt i32 %5, %27, !dbg !3290
  br i1 %28, label %53, label %29, !dbg !3290

29:                                               ; preds = %25
  %30 = getelementptr i8, ptr %0, i64 8, !dbg !3291
  %31 = load i32, ptr %30, align 8, !dbg !3291, !tbaa !1123
  %32 = add i32 %31, 1, !dbg !3293
    #dbg_value(i32 %32, !1103, !DIExpression(), !3294)
  %33 = shl nuw i32 1, %32, !dbg !3296
    #dbg_value(i32 %33, !1108, !DIExpression(), !3294)
  %34 = add i32 %33, -1, !dbg !3297
  %35 = zext nneg i32 %34 to i64, !dbg !3298
  %36 = shl nuw nsw i64 %35, 2, !dbg !3299
  %37 = add nuw nsw i64 %36, 32, !dbg !3300
  %38 = tail call ptr @malloc(i64 noundef %37) #25, !dbg !3301
    #dbg_value(ptr %38, !1109, !DIExpression(), !3294)
  %39 = icmp eq ptr %38, null, !dbg !3302
  br i1 %39, label %40, label %41, !dbg !3303

40:                                               ; preds = %29
    #dbg_value(ptr %38, !3266, !DIExpression(), !3267)
    #dbg_value(ptr poison, !1238, !DIExpression(), !3304)
    #dbg_value(ptr %0, !1244, !DIExpression(), !3304)
    #dbg_value(ptr null, !3258, !DIExpression(), !3267)
  tail call void @free(ptr noundef nonnull %0), !dbg !3308
  br label %61, !dbg !3309

41:                                               ; preds = %29
  %42 = getelementptr i8, ptr %38, i64 8, !dbg !3310
  store i32 %32, ptr %42, align 8, !dbg !3311, !tbaa !1123
  %43 = getelementptr i8, ptr %38, i64 12, !dbg !3312
  store i32 %33, ptr %43, align 4, !dbg !3313, !tbaa !1128
  %44 = getelementptr i8, ptr %38, i64 16, !dbg !3314
  store <2 x i32> zeroinitializer, ptr %44, align 8, !dbg !3315, !tbaa !202
    #dbg_value(ptr %38, !3266, !DIExpression(), !3267)
  %45 = load i32, ptr %4, align 4, !dbg !3316, !tbaa !1188
  %46 = sext i32 %45 to i64, !dbg !3316
  %47 = shl nsw i64 %46, 2, !dbg !3316
  %48 = add nsw i64 %47, 8, !dbg !3316
    #dbg_value(ptr %38, !437, !DIExpression(DW_OP_plus_uconst, 16, DW_OP_stack_value), !3317)
    #dbg_value(ptr %0, !443, !DIExpression(DW_OP_plus_uconst, 16, DW_OP_stack_value), !3317)
    #dbg_value(i64 %48, !444, !DIExpression(), !3317)
  %49 = icmp eq i64 %48, 0, !dbg !3319
  br i1 %49, label %52, label %50, !dbg !3319

50:                                               ; preds = %41
  %51 = getelementptr i8, ptr %0, i64 16, !dbg !3316
    #dbg_value(ptr %51, !443, !DIExpression(), !3317)
    #dbg_value(ptr %44, !437, !DIExpression(), !3317)
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 %44, ptr noundef readonly align 1 %51, i64 noundef %48, i1 noundef false) #21, !dbg !3320
  br label %52, !dbg !3321

52:                                               ; preds = %41, %50
    #dbg_value(ptr poison, !1238, !DIExpression(), !3322)
    #dbg_value(ptr %0, !1244, !DIExpression(), !3322)
    #dbg_value(ptr null, !3258, !DIExpression(), !3267)
  tail call void @free(ptr noundef nonnull %0), !dbg !3324
    #dbg_value(ptr %38, !3258, !DIExpression(), !3267)
  br label %53, !dbg !3325

53:                                               ; preds = %52, %25
  %54 = phi ptr [ %0, %25 ], [ %38, %52 ]
    #dbg_value(ptr %54, !3258, !DIExpression(), !3267)
  %55 = trunc nuw i64 %18 to i32, !dbg !3326
  %56 = getelementptr i8, ptr %54, i64 24, !dbg !3327
  %57 = add i32 %5, 1, !dbg !3328
    #dbg_value(i32 %57, !3262, !DIExpression(), !3267)
  %58 = sext i32 %5 to i64, !dbg !3329
  %59 = getelementptr [1 x i32], ptr %56, i64 0, i64 %58, !dbg !3329
  store i32 %55, ptr %59, align 4, !dbg !3330, !tbaa !202
  %60 = getelementptr i8, ptr %54, i64 20, !dbg !3331
  store i32 %57, ptr %60, align 4, !dbg !3332, !tbaa !1188
  br label %61, !dbg !3333

61:                                               ; preds = %23, %53, %40
  %62 = phi ptr [ null, %40 ], [ %0, %23 ], [ %54, %53 ], !dbg !3267
  ret ptr %62, !dbg !3334
}

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(argmem: readwrite) uwtable(sync)
define internal fastcc i32 @quorem(ptr noundef captures(address) %0, ptr noundef readonly captures(address) %1) unnamed_addr #0 !dbg !3335 {
    #dbg_value(ptr %0, !3337, !DIExpression(), !3349)
    #dbg_value(ptr %1, !3338, !DIExpression(), !3349)
  %3 = getelementptr i8, ptr %1, i64 20, !dbg !3350
  %4 = load i32, ptr %3, align 4, !dbg !3350, !tbaa !1188
    #dbg_value(i32 %4, !3339, !DIExpression(), !3349)
  %5 = getelementptr i8, ptr %0, i64 20, !dbg !3351
  %6 = load i32, ptr %5, align 4, !dbg !3351, !tbaa !1188
  %7 = icmp slt i32 %6, %4, !dbg !3353
  br i1 %7, label %123, label %8, !dbg !3353

8:                                                ; preds = %2
  %9 = getelementptr i8, ptr %1, i64 24, !dbg !3354
    #dbg_value(ptr %9, !3343, !DIExpression(), !3349)
  %10 = add i32 %4, -1, !dbg !3355
    #dbg_value(i32 %10, !3339, !DIExpression(), !3349)
  %11 = sext i32 %10 to i64, !dbg !3356
  %12 = getelementptr i32, ptr %9, i64 %11, !dbg !3356
    #dbg_value(ptr %12, !3344, !DIExpression(), !3349)
  %13 = getelementptr i8, ptr %0, i64 24, !dbg !3357
    #dbg_value(ptr %13, !3340, !DIExpression(), !3349)
  %14 = getelementptr i32, ptr %13, i64 %11, !dbg !3358
    #dbg_value(ptr %14, !3341, !DIExpression(), !3349)
  %15 = load i32, ptr %14, align 4, !dbg !3359, !tbaa !202
  %16 = load i32, ptr %12, align 4, !dbg !3360, !tbaa !202
  %17 = add i32 %16, 1, !dbg !3361
  %18 = udiv i32 %15, %17, !dbg !3362
    #dbg_value(i32 %18, !3342, !DIExpression(), !3349)
  %19 = icmp ugt i32 %17, %15, !dbg !3363
  br i1 %19, label %62, label %20, !dbg !3363

20:                                               ; preds = %8
  %21 = zext i32 %18 to i64
  br label %22, !dbg !3365

22:                                               ; preds = %20, %22
  %23 = phi ptr [ %41, %22 ], [ %13, %20 ], !dbg !3349
  %24 = phi ptr [ %27, %22 ], [ %9, %20 ], !dbg !3349
  %25 = phi i64 [ %39, %22 ], [ 0, %20 ], !dbg !3367
  %26 = phi i64 [ %32, %22 ], [ 0, %20 ], !dbg !3367
    #dbg_value(i64 %26, !3346, !DIExpression(), !3349)
    #dbg_value(i64 %25, !3345, !DIExpression(), !3349)
    #dbg_value(ptr %24, !3343, !DIExpression(), !3349)
    #dbg_value(ptr %23, !3340, !DIExpression(), !3349)
  %27 = getelementptr i8, ptr %24, i64 4, !dbg !3368
    #dbg_value(ptr %27, !3343, !DIExpression(), !3349)
  %28 = load i32, ptr %24, align 4, !dbg !3370, !tbaa !202
  %29 = zext i32 %28 to i64, !dbg !3370
  %30 = mul nuw i64 %29, %21, !dbg !3371
  %31 = add nuw i64 %30, %26, !dbg !3372
    #dbg_value(i64 %31, !3348, !DIExpression(), !3349)
  %32 = lshr i64 %31, 32, !dbg !3373
    #dbg_value(i64 %32, !3346, !DIExpression(), !3349)
  %33 = load i32, ptr %23, align 4, !dbg !3374, !tbaa !202
  %34 = zext i32 %33 to i64, !dbg !3374
  %35 = and i64 %31, 4294967295, !dbg !3375
  %36 = add nuw nsw i64 %25, %35, !dbg !3376
  %37 = sub nsw i64 %34, %36, !dbg !3376
    #dbg_value(i64 %37, !3347, !DIExpression(), !3349)
  %38 = lshr i64 %37, 32, !dbg !3377
  %39 = and i64 %38, 1, !dbg !3378
    #dbg_value(i64 %39, !3345, !DIExpression(), !3349)
  %40 = trunc i64 %37 to i32, !dbg !3379
  %41 = getelementptr i8, ptr %23, i64 4, !dbg !3380
    #dbg_value(ptr %41, !3340, !DIExpression(), !3349)
  store i32 %40, ptr %23, align 4, !dbg !3381, !tbaa !202
  %42 = icmp ugt ptr %27, %12, !dbg !3382
  br i1 %42, label %43, label %22, !dbg !3383, !llvm.loop !3384

43:                                               ; preds = %22
  %44 = load i32, ptr %14, align 4, !dbg !3386, !tbaa !202
  %45 = icmp eq i32 %44, 0, !dbg !3386
  br i1 %45, label %48, label %46, !dbg !3388

46:                                               ; preds = %43
  %47 = load i32, ptr %5, align 4, !dbg !3389, !tbaa !1188
  br label %62, !dbg !3388

48:                                               ; preds = %43
    #dbg_value(ptr %14, !3341, !DIExpression(), !3349)
    #dbg_value(i32 %10, !3339, !DIExpression(), !3349)
  %49 = getelementptr i8, ptr %14, i64 -4, !dbg !3392
  %50 = icmp ugt ptr %49, %13, !dbg !3394
  br i1 %50, label %51, label %60, !dbg !3395

51:                                               ; preds = %48, %56
  %52 = phi ptr [ %58, %56 ], [ %49, %48 ]
  %53 = phi i32 [ %57, %56 ], [ %10, %48 ]
    #dbg_value(i32 %53, !3339, !DIExpression(), !3349)
  %54 = load i32, ptr %52, align 4, !dbg !3396, !tbaa !202
  %55 = icmp eq i32 %54, 0, !dbg !3397
  br i1 %55, label %56, label %60, !dbg !3398

56:                                               ; preds = %51
  %57 = add i32 %53, -1, !dbg !3399
    #dbg_value(ptr %52, !3341, !DIExpression(), !3349)
    #dbg_value(i32 %57, !3339, !DIExpression(), !3349)
  %58 = getelementptr i8, ptr %52, i64 -4, !dbg !3392
    #dbg_value(ptr %58, !3341, !DIExpression(), !3349)
  %59 = icmp ugt ptr %58, %13, !dbg !3394
  br i1 %59, label %51, label %60, !dbg !3395, !llvm.loop !3400

60:                                               ; preds = %51, %56, %48
  %61 = phi i32 [ %10, %48 ], [ %57, %56 ], [ %53, %51 ], !dbg !3349
  store i32 %61, ptr %5, align 4, !dbg !3402, !tbaa !1188
  br label %62, !dbg !3403

62:                                               ; preds = %46, %60, %8
  %63 = phi i32 [ %47, %46 ], [ %61, %60 ], [ %6, %8 ], !dbg !3389
  %64 = phi i32 [ %10, %46 ], [ %61, %60 ], [ %10, %8 ], !dbg !3355
    #dbg_value(i32 %64, !3339, !DIExpression(), !3349)
    #dbg_value(ptr %0, !1288, !DIExpression(), !3404)
    #dbg_value(ptr %1, !1293, !DIExpression(), !3404)
    #dbg_value(i32 %63, !1299, !DIExpression(), !3404)
  %65 = load i32, ptr %3, align 4, !dbg !3405, !tbaa !1188
    #dbg_value(i32 %65, !1300, !DIExpression(), !3404)
    #dbg_value(!DIArgList(i32 %63, i32 %65), !1299, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_arg, 1, DW_OP_minus, DW_OP_stack_value), !3404)
  %66 = icmp eq i32 %63, %65, !dbg !3406
  br i1 %66, label %67, label %83, !dbg !3406

67:                                               ; preds = %62
    #dbg_value(ptr %13, !1296, !DIExpression(), !3404)
  %68 = sext i32 %63 to i64, !dbg !3407
  %69 = getelementptr i32, ptr %13, i64 %68, !dbg !3407
    #dbg_value(ptr %69, !1294, !DIExpression(), !3404)
    #dbg_value(ptr %9, !1298, !DIExpression(), !3404)
  %70 = getelementptr i32, ptr %9, i64 %68, !dbg !3408
    #dbg_value(ptr %70, !1297, !DIExpression(), !3404)
  br label %71, !dbg !3409

71:                                               ; preds = %81, %67
  %72 = phi ptr [ %70, %67 ], [ %76, %81 ], !dbg !3404
  %73 = phi ptr [ %69, %67 ], [ %74, %81 ], !dbg !3404
    #dbg_value(ptr %73, !1294, !DIExpression(), !3404)
    #dbg_value(ptr %72, !1297, !DIExpression(), !3404)
  %74 = getelementptr i8, ptr %73, i64 -4, !dbg !3410
    #dbg_value(ptr %74, !1294, !DIExpression(), !3404)
  %75 = load i32, ptr %74, align 4, !dbg !3411, !tbaa !202
  %76 = getelementptr i8, ptr %72, i64 -4, !dbg !3412
    #dbg_value(ptr %76, !1297, !DIExpression(), !3404)
  %77 = load i32, ptr %76, align 4, !dbg !3413, !tbaa !202
  %78 = icmp eq i32 %75, %77, !dbg !3414
  br i1 %78, label %81, label %79, !dbg !3414

79:                                               ; preds = %71
  %80 = icmp ult i32 %75, %77, !dbg !3415
  br i1 %80, label %123, label %86, !dbg !3416

81:                                               ; preds = %71
  %82 = icmp ugt ptr %74, %13, !dbg !3417
  br i1 %82, label %71, label %86, !dbg !3417

83:                                               ; preds = %62
  %84 = sub i32 %63, %65, !dbg !3406
    #dbg_value(i32 %84, !1299, !DIExpression(), !3404)
  %85 = icmp sgt i32 %84, -1, !dbg !3418
  br i1 %85, label %86, label %123, !dbg !3418

86:                                               ; preds = %81, %79, %83
  br label %87, !dbg !3419

87:                                               ; preds = %86, %87
  %88 = phi ptr [ %101, %87 ], [ %13, %86 ], !dbg !3421
  %89 = phi ptr [ %91, %87 ], [ %9, %86 ], !dbg !3421
  %90 = phi i64 [ %99, %87 ], [ 0, %86 ], !dbg !3421
    #dbg_value(i64 0, !3346, !DIExpression(), !3349)
    #dbg_value(i64 %90, !3345, !DIExpression(), !3349)
    #dbg_value(ptr %89, !3343, !DIExpression(), !3349)
    #dbg_value(ptr %88, !3340, !DIExpression(), !3349)
  %91 = getelementptr i8, ptr %89, i64 4, !dbg !3422
    #dbg_value(ptr %91, !3343, !DIExpression(), !3349)
  %92 = load i32, ptr %89, align 4, !dbg !3424, !tbaa !202
  %93 = zext i32 %92 to i64, !dbg !3424
    #dbg_value(i64 %93, !3348, !DIExpression(), !3349)
  %94 = load i32, ptr %88, align 4, !dbg !3425, !tbaa !202
  %95 = zext i32 %94 to i64, !dbg !3425
  %96 = add nuw nsw i64 %90, %93, !dbg !3426
  %97 = sub nsw i64 %95, %96, !dbg !3426
    #dbg_value(i64 %97, !3347, !DIExpression(), !3349)
  %98 = lshr i64 %97, 32, !dbg !3427
  %99 = and i64 %98, 1, !dbg !3428
    #dbg_value(i64 %99, !3345, !DIExpression(), !3349)
  %100 = trunc i64 %97 to i32, !dbg !3429
  %101 = getelementptr i8, ptr %88, i64 4, !dbg !3430
    #dbg_value(ptr %101, !3340, !DIExpression(), !3349)
  store i32 %100, ptr %88, align 4, !dbg !3431, !tbaa !202
  %102 = icmp ugt ptr %91, %12, !dbg !3432
  br i1 %102, label %103, label %87, !dbg !3433, !llvm.loop !3434

103:                                              ; preds = %87
  %104 = add i32 %18, 1, !dbg !3436
    #dbg_value(ptr %13, !3340, !DIExpression(), !3349)
  %105 = sext i32 %64 to i64, !dbg !3437
  %106 = getelementptr i32, ptr %13, i64 %105, !dbg !3437
    #dbg_value(ptr %106, !3341, !DIExpression(), !3349)
  %107 = load i32, ptr %106, align 4, !dbg !3438, !tbaa !202
  %108 = icmp eq i32 %107, 0, !dbg !3438
  br i1 %108, label %109, label %123, !dbg !3440

109:                                              ; preds = %103
    #dbg_value(ptr %106, !3341, !DIExpression(), !3349)
    #dbg_value(i32 %64, !3339, !DIExpression(), !3349)
  %110 = getelementptr i8, ptr %106, i64 -4, !dbg !3441
  %111 = icmp ugt ptr %110, %13, !dbg !3443
  br i1 %111, label %112, label %121, !dbg !3444

112:                                              ; preds = %109, %117
  %113 = phi ptr [ %119, %117 ], [ %110, %109 ]
  %114 = phi i32 [ %118, %117 ], [ %64, %109 ]
    #dbg_value(i32 %114, !3339, !DIExpression(), !3349)
  %115 = load i32, ptr %113, align 4, !dbg !3445, !tbaa !202
  %116 = icmp eq i32 %115, 0, !dbg !3446
  br i1 %116, label %117, label %121, !dbg !3447

117:                                              ; preds = %112
  %118 = add i32 %114, -1, !dbg !3448
    #dbg_value(ptr %113, !3341, !DIExpression(), !3349)
    #dbg_value(i32 %118, !3339, !DIExpression(), !3349)
  %119 = getelementptr i8, ptr %113, i64 -4, !dbg !3441
    #dbg_value(ptr %119, !3341, !DIExpression(), !3349)
  %120 = icmp ugt ptr %119, %13, !dbg !3443
  br i1 %120, label %112, label %121, !dbg !3444, !llvm.loop !3449

121:                                              ; preds = %112, %117, %109
  %122 = phi i32 [ %64, %109 ], [ %118, %117 ], [ %114, %112 ], !dbg !3349
  store i32 %122, ptr %5, align 4, !dbg !3451, !tbaa !1188
  br label %123, !dbg !3452

123:                                              ; preds = %79, %83, %121, %103, %2
  %124 = phi i32 [ 0, %2 ], [ %104, %103 ], [ %104, %121 ], [ %18, %83 ], [ %18, %79 ], !dbg !3349
  ret i32 %124, !dbg !3453
}

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare !dbg !3454 void @free(ptr allocptr noundef captures(none)) local_unnamed_addr #16

; Function Attrs: nofree nounwind sspstrong uwtable(sync)
define hidden noundef ptr @ruby_hdtoa(double noundef %0, ptr noundef readonly captures(none) %1, i32 noundef %2, ptr noundef writeonly captures(none) initializes((0, 4)) %3, ptr noundef writeonly captures(none) initializes((0, 4)) %4, ptr noundef writeonly captures(address_is_null) %5) local_unnamed_addr #17 !dbg !3457 {
    #dbg_value(double %0, !3461, !DIExpression(), !3477)
    #dbg_value(ptr %1, !3462, !DIExpression(), !3477)
    #dbg_value(i32 %2, !3463, !DIExpression(), !3477)
    #dbg_value(ptr %3, !3464, !DIExpression(), !3477)
    #dbg_value(ptr %4, !3465, !DIExpression(), !3477)
    #dbg_value(ptr %5, !3466, !DIExpression(), !3477)
    #dbg_value(double %0, !3467, !DIExpression(), !3477)
  %7 = bitcast double %0 to i64, !dbg !3478
  %8 = icmp slt i64 %7, 0, !dbg !3480
  %9 = tail call double @llvm.fabs.f64(double %0)
  %10 = select i1 %8, double %9, double %0, !dbg !3480
  %11 = lshr i64 %7, 63, !dbg !3480
  %12 = trunc nuw nsw i64 %11 to i32, !dbg !3480
  store i32 %12, ptr %4, align 4, !dbg !3481, !tbaa !202
    #dbg_value(double %10, !3467, !DIExpression(), !3477)
    #dbg_value(double %0, !3482, !DIExpression(), !3487)
  %13 = fcmp une double %10, 0x7FF0000000000000, !dbg !3490
  br i1 %13, label %22, label %14, !dbg !3491

14:                                               ; preds = %6
  store i32 2147483647, ptr %3, align 4, !dbg !3492, !tbaa !202
    #dbg_value(ptr poison, !2415, !DIExpression(), !3494)
    #dbg_value(ptr %5, !2420, !DIExpression(), !3494)
    #dbg_value(i64 9, !2421, !DIExpression(), !3494)
  %15 = tail call dereferenceable_or_null(9) ptr @malloc(i64 noundef 9) #25, !dbg !3496
    #dbg_value(ptr %15, !2422, !DIExpression(), !3494)
    #dbg_value(ptr %15, !2423, !DIExpression(), !3494)
  %16 = icmp eq ptr %15, null, !dbg !3497
  br i1 %16, label %189, label %17, !dbg !3498

17:                                               ; preds = %14
    #dbg_value(ptr %15, !2423, !DIExpression(), !3494)
    #dbg_value(ptr poison, !2415, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !3494)
  store i8 73, ptr %15, align 1, !dbg !3499, !tbaa !176
  %18 = getelementptr nuw i8, ptr %15, i64 1, !dbg !3500
  store i64 34186468354778734, ptr %18, align 1, !dbg !3499, !tbaa !176
    #dbg_value(ptr poison, !2423, !DIExpression(), !3494)
    #dbg_value(ptr poison, !2415, !DIExpression(), !3494)
  %19 = icmp eq ptr %5, null, !dbg !3501
  br i1 %19, label %189, label %20, !dbg !3501

20:                                               ; preds = %17
  %21 = getelementptr nuw i8, ptr %15, i64 8, !dbg !3500
  br label %186, !dbg !3502

22:                                               ; preds = %6
    #dbg_value(double %0, !3503, !DIExpression(), !3506)
  %23 = fcmp ord double %0, 0.000000e+00, !dbg !3509
  br i1 %23, label %32, label %24, !dbg !3510

24:                                               ; preds = %22
  store i32 2147483647, ptr %3, align 4, !dbg !3511, !tbaa !202
    #dbg_value(ptr @NANSTR, !2415, !DIExpression(), !3513)
    #dbg_value(ptr %5, !2420, !DIExpression(), !3513)
    #dbg_value(i64 4, !2421, !DIExpression(), !3513)
  %25 = tail call dereferenceable_or_null(4) ptr @malloc(i64 noundef 4) #25, !dbg !3515
    #dbg_value(ptr %25, !2422, !DIExpression(), !3513)
    #dbg_value(ptr %25, !2423, !DIExpression(), !3513)
  %26 = icmp eq ptr %25, null, !dbg !3516
  br i1 %26, label %189, label %27, !dbg !3517

27:                                               ; preds = %24
    #dbg_value(ptr %25, !2423, !DIExpression(), !3513)
    #dbg_value(ptr @NANSTR, !2415, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !3513)
  store i8 78, ptr %25, align 1, !dbg !3518, !tbaa !176
  %28 = getelementptr nuw i8, ptr %25, i64 1, !dbg !3519
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 1 dereferenceable(3) %28, ptr noundef nonnull align 1 dereferenceable(3) getelementptr inbounds nuw (i8, ptr @NANSTR, i64 1), i64 3, i1 false), !dbg !3518, !tbaa !176
    #dbg_value(ptr poison, !2423, !DIExpression(), !3513)
    #dbg_value(ptr poison, !2415, !DIExpression(), !3513)
  %29 = icmp eq ptr %5, null, !dbg !3520
  br i1 %29, label %189, label %30, !dbg !3520

30:                                               ; preds = %27
  %31 = getelementptr nuw i8, ptr %25, i64 3, !dbg !3519
  br label %186, !dbg !3521

32:                                               ; preds = %22
  %33 = fcmp oeq double %0, 0.000000e+00, !dbg !3522
  br i1 %33, label %34, label %40, !dbg !3522

34:                                               ; preds = %32
  store i32 1, ptr %3, align 4, !dbg !3524, !tbaa !202
    #dbg_value(ptr poison, !2415, !DIExpression(), !3526)
    #dbg_value(ptr %5, !2420, !DIExpression(), !3526)
    #dbg_value(i64 2, !2421, !DIExpression(), !3526)
  %35 = tail call dereferenceable_or_null(2) ptr @malloc(i64 noundef 2) #25, !dbg !3528
    #dbg_value(ptr %35, !2422, !DIExpression(), !3526)
    #dbg_value(ptr %35, !2423, !DIExpression(), !3526)
  %36 = icmp eq ptr %35, null, !dbg !3529
  br i1 %36, label %189, label %37, !dbg !3530

37:                                               ; preds = %34
    #dbg_value(ptr %35, !2423, !DIExpression(), !3526)
    #dbg_value(ptr poison, !2415, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !3526)
  store i8 48, ptr %35, align 1, !dbg !3531, !tbaa !176
  %38 = getelementptr i8, ptr %35, i64 1, !dbg !3532
    #dbg_value(ptr %38, !2423, !DIExpression(), !3526)
    #dbg_value(ptr poison, !2415, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !3526)
  store i8 0, ptr %38, align 1, !dbg !3531, !tbaa !176
  %39 = icmp eq ptr %5, null, !dbg !3533
  br i1 %39, label %189, label %186, !dbg !3533

40:                                               ; preds = %32
  %41 = bitcast double %10 to i64, !dbg !3534
  %42 = icmp ult i64 %41, 4503599627370496, !dbg !3534
  %43 = fmul double %10, 0x6010000000000000, !dbg !3534
  %44 = bitcast double %43 to i64, !dbg !3534
  %45 = select i1 %42, i64 %44, i64 %41, !dbg !3534
  %46 = select i1 %42, i32 -1536, i32 -1022, !dbg !3534
  %47 = select i1 %42, double %43, double %10, !dbg !3534
  %48 = lshr i64 %45, 52, !dbg !3536
  %49 = trunc nuw nsw i64 %48 to i32, !dbg !3536
  %50 = add nsw i32 %46, %49, !dbg !3536
  store i32 %50, ptr %3, align 4, !dbg !3536, !tbaa !202
    #dbg_value(double %47, !3467, !DIExpression(), !3477)
  %51 = tail call i32 @llvm.umax.i32(i32 %2, i32 1), !dbg !3537
    #dbg_value(i32 %51, !3463, !DIExpression(), !3477)
  %52 = icmp sgt i32 %51, 0, !dbg !3539
  %53 = select i1 %52, i32 %51, i32 15, !dbg !3540
    #dbg_value(i32 %53, !3470, !DIExpression(), !3477)
  %54 = add nuw i32 %53, 1, !dbg !3541
  %55 = sext i32 %54 to i64, !dbg !3541
  %56 = tail call ptr @malloc(i64 noundef %55) #25, !dbg !3541
    #dbg_value(ptr %56, !3469, !DIExpression(), !3477)
  %57 = icmp eq ptr %56, null, !dbg !3542
  br i1 %57, label %189, label %58, !dbg !3544

58:                                               ; preds = %40
  %59 = icmp ult i32 %2, 15, !dbg !3545
  br i1 %59, label %62, label %60, !dbg !3545

60:                                               ; preds = %58
  %61 = bitcast double %47 to i64, !dbg !3546
  br label %84, !dbg !3545

62:                                               ; preds = %58
    #dbg_value(float 1.000000e+00, !3473, !DIExpression(), !3547)
  %63 = shl nuw nsw i32 %51, 2, !dbg !3548
    #dbg_value(i32 %63, !3476, !DIExpression(DW_OP_plus_uconst, 967, DW_OP_stack_value), !3547)
  %64 = bitcast double %47 to i64, !dbg !3549
  %65 = lshr i64 %64, 32, !dbg !3549
  %66 = trunc nuw i64 %65 to i32, !dbg !3549
  %67 = and i32 %66, -2146435073, !dbg !3549
  %68 = shl nuw nsw i32 %51, 22, !dbg !3549
  %69 = add nuw nsw i32 %68, 1013972992, !dbg !3549
  %70 = or disjoint i32 %67, %69, !dbg !3549
  %71 = zext i32 %70 to i64, !dbg !3549
  %72 = shl nuw i64 %71, 32, !dbg !3549
  %73 = and i64 %64, 4294967295, !dbg !3549
  %74 = or disjoint i64 %72, %73, !dbg !3549
  %75 = bitcast i64 %74 to double, !dbg !3549
    #dbg_value(double %75, !3467, !DIExpression(DW_OP_LLVM_fragment, 32, 32), !3477)
  %76 = fadd double %75, 1.000000e+00, !dbg !3550
    #dbg_value(double %76, !3467, !DIExpression(), !3477)
  %77 = fadd double %76, -1.000000e+00, !dbg !3551
    #dbg_value(double %77, !3467, !DIExpression(), !3477)
  %78 = bitcast double %77 to i64, !dbg !3552
  %79 = lshr i64 %78, 52, !dbg !3552
  %80 = trunc nuw nsw i64 %79 to i32, !dbg !3552
  %81 = sub nsw i32 %50, %63, !dbg !3553
  %82 = add nsw i32 %81, -967, !dbg !3553
  %83 = add nsw i32 %82, %80, !dbg !3554
  store i32 %83, ptr %3, align 4, !dbg !3554, !tbaa !202
  br label %84, !dbg !3555

84:                                               ; preds = %60, %62
  %85 = phi i64 [ %61, %60 ], [ %78, %62 ], !dbg !3546
    #dbg_value(double poison, !3467, !DIExpression(), !3477)
    #dbg_value(i64 %85, !3471, !DIExpression(DW_OP_constu, 32, DW_OP_shr, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_stack_value), !3477)
    #dbg_value(i64 %85, !3472, !DIExpression(DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_stack_value), !3477)
  store i8 49, ptr %56, align 1, !dbg !3556, !tbaa !176
    #dbg_value(ptr %56, !3468, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !3477)
  %86 = zext nneg i32 %53 to i64
  %87 = getelementptr i8, ptr %56, i64 %86
  %88 = getelementptr i8, ptr %56, i64 1, !dbg !3557
  %89 = icmp ult ptr %88, %87, !dbg !3559
  br i1 %89, label %90, label %172, !dbg !3561

90:                                               ; preds = %84
  %91 = trunc i64 %85 to i32, !dbg !3562
    #dbg_value(i32 %91, !3472, !DIExpression(), !3477)
  %92 = lshr i64 %85, 32, !dbg !3546
    #dbg_value(i64 %92, !3471, !DIExpression(DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_LLVM_convert, 32, DW_ATE_unsigned, DW_OP_stack_value), !3477)
  %93 = trunc nuw i64 %92 to i32, !dbg !3546
    #dbg_value(i32 %93, !3471, !DIExpression(), !3477)
  %94 = add nsw i64 %86, -2, !dbg !3561
  %95 = urem i64 %94, 6, !dbg !3561
  %96 = add nuw nsw i64 %95, 1, !dbg !3561
  %97 = icmp eq i64 %96, 6, !dbg !3561
  %98 = select i1 %97, i64 0, i64 %96, !dbg !3561
  br i1 %97, label %114, label %99, !dbg !3561

99:                                               ; preds = %90, %99
  %100 = phi ptr [ %111, %99 ], [ %88, %90 ]
  %101 = phi i32 [ %110, %99 ], [ %91, %90 ]
  %102 = phi i32 [ %109, %99 ], [ %93, %90 ]
  %103 = phi i64 [ %112, %99 ], [ 0, %90 ]
    #dbg_value(i32 %101, !3472, !DIExpression(), !3477)
    #dbg_value(i32 %102, !3471, !DIExpression(), !3477)
  %104 = lshr i32 %102, 16, !dbg !3563
  %105 = and i32 %104, 15, !dbg !3565
  %106 = zext nneg i32 %105 to i64, !dbg !3566
  %107 = getelementptr i8, ptr %1, i64 %106, !dbg !3566
  %108 = load i8, ptr %107, align 1, !dbg !3566, !tbaa !176
  store i8 %108, ptr %100, align 1, !dbg !3567, !tbaa !176
  %109 = tail call i32 @llvm.fshl.i32(i32 %102, i32 %101, i32 4), !dbg !3568
    #dbg_value(i32 %109, !3471, !DIExpression(), !3477)
  %110 = shl i32 %101, 4, !dbg !3569
    #dbg_value(i32 %110, !3472, !DIExpression(), !3477)
    #dbg_value(ptr %100, !3468, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !3477)
  %111 = getelementptr i8, ptr %100, i64 1, !dbg !3557
    #dbg_value(ptr %111, !3468, !DIExpression(), !3477)
  %112 = add i64 %103, 1, !dbg !3561
  %113 = icmp eq i64 %112, %98, !dbg !3561
  br i1 %113, label %114, label %99, !dbg !3561, !llvm.loop !3570

114:                                              ; preds = %99, %90
  %115 = phi ptr [ %88, %90 ], [ %111, %99 ]
  %116 = phi i32 [ %91, %90 ], [ %110, %99 ]
  %117 = phi i32 [ %93, %90 ], [ %109, %99 ]
  %118 = icmp ult i64 %94, 5, !dbg !3561
  br i1 %118, label %172, label %119, !dbg !3561

119:                                              ; preds = %114, %119
  %120 = phi ptr [ %170, %119 ], [ %115, %114 ]
  %121 = phi i32 [ %169, %119 ], [ %116, %114 ]
  %122 = phi i32 [ %168, %119 ], [ %117, %114 ]
    #dbg_value(i32 %121, !3472, !DIExpression(), !3477)
    #dbg_value(i32 %122, !3471, !DIExpression(), !3477)
  %123 = lshr i32 %122, 16, !dbg !3563
  %124 = and i32 %123, 15, !dbg !3565
  %125 = zext nneg i32 %124 to i64, !dbg !3566
  %126 = getelementptr i8, ptr %1, i64 %125, !dbg !3566
  %127 = load i8, ptr %126, align 1, !dbg !3566, !tbaa !176
  store i8 %127, ptr %120, align 1, !dbg !3567, !tbaa !176
  %128 = tail call i32 @llvm.fshl.i32(i32 %122, i32 %121, i32 4), !dbg !3568
    #dbg_value(i32 %128, !3471, !DIExpression(), !3477)
  %129 = shl i32 %121, 4, !dbg !3569
    #dbg_value(i32 %129, !3472, !DIExpression(), !3477)
    #dbg_value(ptr %120, !3468, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !3477)
  %130 = getelementptr i8, ptr %120, i64 1, !dbg !3557
    #dbg_value(ptr %130, !3468, !DIExpression(), !3477)
  %131 = lshr i32 %128, 16, !dbg !3563
  %132 = and i32 %131, 15, !dbg !3565
  %133 = zext nneg i32 %132 to i64, !dbg !3566
  %134 = getelementptr i8, ptr %1, i64 %133, !dbg !3566
  %135 = load i8, ptr %134, align 1, !dbg !3566, !tbaa !176
  store i8 %135, ptr %130, align 1, !dbg !3567, !tbaa !176
  %136 = tail call i32 @llvm.fshl.i32(i32 %128, i32 %129, i32 4), !dbg !3568
    #dbg_value(i32 %136, !3471, !DIExpression(), !3477)
  %137 = shl i32 %121, 8, !dbg !3569
    #dbg_value(i32 %137, !3472, !DIExpression(), !3477)
    #dbg_value(ptr %130, !3468, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !3477)
  %138 = getelementptr i8, ptr %120, i64 2, !dbg !3557
    #dbg_value(ptr %138, !3468, !DIExpression(), !3477)
  %139 = lshr i32 %136, 16, !dbg !3563
  %140 = and i32 %139, 15, !dbg !3565
  %141 = zext nneg i32 %140 to i64, !dbg !3566
  %142 = getelementptr i8, ptr %1, i64 %141, !dbg !3566
  %143 = load i8, ptr %142, align 1, !dbg !3566, !tbaa !176
  store i8 %143, ptr %138, align 1, !dbg !3567, !tbaa !176
  %144 = tail call i32 @llvm.fshl.i32(i32 %136, i32 %137, i32 4), !dbg !3568
    #dbg_value(i32 %144, !3471, !DIExpression(), !3477)
  %145 = shl i32 %121, 12, !dbg !3569
    #dbg_value(i32 %145, !3472, !DIExpression(), !3477)
    #dbg_value(ptr %138, !3468, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !3477)
  %146 = getelementptr i8, ptr %120, i64 3, !dbg !3557
    #dbg_value(ptr %146, !3468, !DIExpression(), !3477)
  %147 = lshr i32 %144, 16, !dbg !3563
  %148 = and i32 %147, 15, !dbg !3565
  %149 = zext nneg i32 %148 to i64, !dbg !3566
  %150 = getelementptr i8, ptr %1, i64 %149, !dbg !3566
  %151 = load i8, ptr %150, align 1, !dbg !3566, !tbaa !176
  store i8 %151, ptr %146, align 1, !dbg !3567, !tbaa !176
  %152 = tail call i32 @llvm.fshl.i32(i32 %144, i32 %145, i32 4), !dbg !3568
    #dbg_value(i32 %152, !3471, !DIExpression(), !3477)
  %153 = shl i32 %121, 16, !dbg !3569
    #dbg_value(i32 %153, !3472, !DIExpression(), !3477)
    #dbg_value(ptr %146, !3468, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !3477)
  %154 = getelementptr i8, ptr %120, i64 4, !dbg !3557
    #dbg_value(ptr %154, !3468, !DIExpression(), !3477)
  %155 = lshr i32 %152, 16, !dbg !3563
  %156 = and i32 %155, 15, !dbg !3565
  %157 = zext nneg i32 %156 to i64, !dbg !3566
  %158 = getelementptr i8, ptr %1, i64 %157, !dbg !3566
  %159 = load i8, ptr %158, align 1, !dbg !3566, !tbaa !176
  store i8 %159, ptr %154, align 1, !dbg !3567, !tbaa !176
  %160 = tail call i32 @llvm.fshl.i32(i32 %152, i32 %153, i32 4), !dbg !3568
    #dbg_value(i32 %160, !3471, !DIExpression(), !3477)
  %161 = shl i32 %121, 20, !dbg !3569
    #dbg_value(i32 %161, !3472, !DIExpression(), !3477)
    #dbg_value(ptr %154, !3468, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !3477)
  %162 = getelementptr i8, ptr %120, i64 5, !dbg !3557
    #dbg_value(ptr %162, !3468, !DIExpression(), !3477)
  %163 = lshr i32 %160, 16, !dbg !3563
  %164 = and i32 %163, 15, !dbg !3565
  %165 = zext nneg i32 %164 to i64, !dbg !3566
  %166 = getelementptr i8, ptr %1, i64 %165, !dbg !3566
  %167 = load i8, ptr %166, align 1, !dbg !3566, !tbaa !176
  store i8 %167, ptr %162, align 1, !dbg !3567, !tbaa !176
  %168 = tail call i32 @llvm.fshl.i32(i32 %160, i32 %161, i32 4), !dbg !3568
    #dbg_value(i32 %168, !3471, !DIExpression(), !3477)
  %169 = shl i32 %121, 24, !dbg !3569
    #dbg_value(i32 %169, !3472, !DIExpression(), !3477)
    #dbg_value(ptr %162, !3468, !DIExpression(DW_OP_plus_uconst, 1, DW_OP_stack_value), !3477)
  %170 = getelementptr i8, ptr %120, i64 6, !dbg !3557
    #dbg_value(ptr %170, !3468, !DIExpression(), !3477)
  %171 = icmp eq ptr %170, %87, !dbg !3559
  br i1 %171, label %172, label %119, !dbg !3561, !llvm.loop !3571

172:                                              ; preds = %114, %119, %84
  %173 = icmp slt i32 %51, 0, !dbg !3573
  br i1 %173, label %174, label %181, !dbg !3573

174:                                              ; preds = %172, %174
  %175 = phi i32 [ %176, %174 ], [ 15, %172 ], !dbg !3575
    #dbg_value(i32 %175, !3463, !DIExpression(), !3477)
  %176 = add i32 %175, -1, !dbg !3578
  %177 = sext i32 %176 to i64, !dbg !3580
  %178 = getelementptr i8, ptr %56, i64 %177, !dbg !3580
  %179 = load i8, ptr %178, align 1, !dbg !3580, !tbaa !176
  %180 = icmp eq i8 %179, 48, !dbg !3581
  br i1 %180, label %174, label %181, !dbg !3582, !llvm.loop !3583

181:                                              ; preds = %174, %172
  %182 = phi i32 [ %51, %172 ], [ %175, %174 ], !dbg !3477
    #dbg_value(i32 %182, !3463, !DIExpression(), !3477)
  %183 = sext i32 %182 to i64, !dbg !3585
  %184 = getelementptr i8, ptr %56, i64 %183, !dbg !3585
    #dbg_value(ptr %184, !3468, !DIExpression(), !3477)
  store i8 0, ptr %184, align 1, !dbg !3586, !tbaa !176
  %185 = icmp eq ptr %5, null, !dbg !3587
  br i1 %185, label %189, label %186, !dbg !3587

186:                                              ; preds = %181, %37, %20, %30
  %187 = phi ptr [ %31, %30 ], [ %21, %20 ], [ %38, %37 ], [ %184, %181 ]
  %188 = phi ptr [ %25, %30 ], [ %15, %20 ], [ %35, %37 ], [ %56, %181 ]
  store ptr %187, ptr %5, align 8, !dbg !3477, !tbaa !357
  br label %189, !dbg !3589

189:                                              ; preds = %186, %37, %34, %27, %24, %17, %14, %181, %40
  %190 = phi ptr [ null, %40 ], [ %56, %181 ], [ null, %14 ], [ %15, %17 ], [ null, %24 ], [ %25, %27 ], [ null, %34 ], [ %35, %37 ], [ %188, %186 ], !dbg !3477
  ret ptr %190, !dbg !3589
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #8

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.umul.with.overflow.i64(i64, i64) #8

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smin.i32(i32, i32) #8

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umax.i32(i32, i32) #8

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.is.fpclass.f64(double, i32 immarg) #8

; Function Attrs: nocallback nofree nounwind willreturn memory(argmem: read)
declare ptr @memchr(ptr, i32, i64) local_unnamed_addr #18

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smax.i32(i32, i32) #8

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fshl.i32(i32, i32, i32) #8

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umax.i64(i64, i64) #8

; Function Attrs: nocallback nofree nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #19

; Function Attrs: nocallback nofree nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #20

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umin.i32(i32, i32) #8

attributes #0 = { nofree norecurse nosync nounwind sspstrong memory(argmem: readwrite) uwtable(sync) "frame-pointer"="non-leaf" "no-trapping-math"="true" "probe-stack"="__chkstk_darwin" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind sspstrong uwtable(sync) "frame-pointer"="non-leaf" "no-trapping-math"="true" "probe-stack"="__chkstk_darwin" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #3 = { "frame-pointer"="non-leaf" "no-trapping-math"="true" "probe-stack"="__chkstk_darwin" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #4 = { mustprogress nocallback nofree nounwind willreturn memory(argmem: read) "frame-pointer"="non-leaf" "no-trapping-math"="true" "probe-stack"="__chkstk_darwin" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #5 = { allocsize(0) "frame-pointer"="non-leaf" "no-trapping-math"="true" "probe-stack"="__chkstk_darwin" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #6 = { noreturn "frame-pointer"="non-leaf" "no-trapping-math"="true" "probe-stack"="__chkstk_darwin" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #7 = { mustprogress nounwind sspstrong willreturn uwtable(sync) "frame-pointer"="non-leaf" "no-trapping-math"="true" "probe-stack"="__chkstk_darwin" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #8 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #9 = { mustprogress nocallback nofree nosync nounwind willreturn memory(none) "frame-pointer"="non-leaf" "no-trapping-math"="true" "probe-stack"="__chkstk_darwin" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #10 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: readwrite) }
attributes #11 = { mustprogress nofree nounwind sspstrong willreturn memory(write, argmem: none, inaccessiblemem: readwrite) uwtable(sync) "frame-pointer"="non-leaf" "no-trapping-math"="true" "probe-stack"="__chkstk_darwin" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #12 = { mustprogress nofree nounwind sspstrong willreturn memory(readwrite, argmem: write) uwtable(sync) "frame-pointer"="non-leaf" "no-trapping-math"="true" "probe-stack"="__chkstk_darwin" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #13 = { nofree nounwind sspstrong memory(readwrite, argmem: read) uwtable(sync) "frame-pointer"="non-leaf" "no-trapping-math"="true" "probe-stack"="__chkstk_darwin" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #14 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="non-leaf" "no-trapping-math"="true" "probe-stack"="__chkstk_darwin" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #15 = { mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(none) uwtable(sync) "frame-pointer"="non-leaf" "no-trapping-math"="true" "probe-stack"="__chkstk_darwin" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #16 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "frame-pointer"="non-leaf" "no-trapping-math"="true" "probe-stack"="__chkstk_darwin" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #17 = { nofree nounwind sspstrong uwtable(sync) "frame-pointer"="non-leaf" "no-trapping-math"="true" "probe-stack"="__chkstk_darwin" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #18 = { nocallback nofree nounwind willreturn memory(argmem: read) }
attributes #19 = { nocallback nofree nounwind willreturn memory(argmem: write) }
attributes #20 = { nocallback nofree nounwind willreturn memory(argmem: readwrite) }
attributes #21 = { nounwind }
attributes #22 = { nounwind allocsize(0) }
attributes #23 = { noreturn nounwind }
attributes #24 = { nounwind willreturn memory(none) }
attributes #25 = { allocsize(0) }

!llvm.module.flags = !{!133, !134, !135, !136, !137, !138, !139, !140}
!llvm.dbg.cu = !{!2}
!llvm.ident = !{!141}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "ruby_hexdigits", scope: !2, file: !3, line: 35, type: !130, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "Apple clang version 21.0.0 (clang-2100.3.34.2)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, enums: !4, retainedTypes: !19, globals: !62, splitDebugInlining: false, nameTableKind: Apple)
!3 = !DIFile(filename: "../util.c", directory: ".", checksumkind: CSK_MD5, checksum: "b7aff025d5a7e46e8ce175d2d50dc854")
!4 = !{!5}
!5 = !DICompositeType(tag: DW_TAG_enumeration_type, name: "ruby_special_consts", file: !6, line: 86, baseType: !7, size: 32, elements: !8, enumKind: DW_APPLE_ENUM_KIND_Closed)
!6 = !DIFile(filename: "../include/ruby/internal/special_consts.h", directory: ".", checksumkind: CSK_MD5, checksum: "389834852d69a96f52ce56b64290dcd8")
!7 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!8 = !{!9, !10, !11, !12, !13, !14, !15, !16, !17, !18}
!9 = !DIEnumerator(name: "RUBY_Qfalse", value: 0)
!10 = !DIEnumerator(name: "RUBY_Qnil", value: 4)
!11 = !DIEnumerator(name: "RUBY_Qtrue", value: 20)
!12 = !DIEnumerator(name: "RUBY_Qundef", value: 36)
!13 = !DIEnumerator(name: "RUBY_IMMEDIATE_MASK", value: 7)
!14 = !DIEnumerator(name: "RUBY_FIXNUM_FLAG", value: 1)
!15 = !DIEnumerator(name: "RUBY_FLONUM_MASK", value: 3)
!16 = !DIEnumerator(name: "RUBY_FLONUM_FLAG", value: 2)
!17 = !DIEnumerator(name: "RUBY_SYMBOL_FLAG", value: 12)
!18 = !DIEnumerator(name: "RUBY_SPECIAL_SHIFT", value: 8)
!19 = !{!20, !25, !26, !27, !24, !29, !31, !32, !33, !34, !35, !36, !38, !40, !55, !56, !59, !61, !7}
!20 = !DIDerivedType(tag: DW_TAG_typedef, name: "ssize_t", file: !21, line: 31, baseType: !22)
!21 = !DIFile(filename: "/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/usr/include/sys/_types/_ssize_t.h", directory: "", checksumkind: CSK_MD5, checksum: "9b4f5bef81dd94a882775a3ce650ab9c")
!22 = !DIDerivedType(tag: DW_TAG_typedef, name: "__darwin_ssize_t", file: !23, line: 118, baseType: !24)
!23 = !DIFile(filename: "/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/usr/include/arm/_types.h", directory: "", checksumkind: CSK_MD5, checksum: "b270144f57ae258d0ce80b8f87be068c")
!24 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!25 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!26 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!27 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !28, size: 64)
!28 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!29 = !DIDerivedType(tag: DW_TAG_typedef, name: "VALUE", file: !30, line: 103, baseType: !25)
!30 = !DIFile(filename: "../include/ruby/internal/value.h", directory: ".", checksumkind: CSK_MD5, checksum: "5806853f6d57883be4fc8aec77cb525f")
!31 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!32 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!33 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!34 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!35 = !DIBasicType(name: "long double", size: 64, encoding: DW_ATE_float)
!36 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint32_t", file: !37, line: 31, baseType: !7)
!37 = !DIFile(filename: "/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/usr/include/_types/_uint32_t.h", directory: "", checksumkind: CSK_MD5, checksum: "0254eb80c6b9719ac45c3c1cf872109b")
!38 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !39, size: 64)
!39 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !28)
!40 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !41, size: 64)
!41 = !DIDerivedType(tag: DW_TAG_typedef, name: "Bigint", file: !42, line: 535, baseType: !43)
!42 = !DIFile(filename: "../missing/dtoa.c", directory: ".", checksumkind: CSK_MD5, checksum: "891cbbba0df321377b9068c2410915a5")
!43 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "Bigint", file: !42, line: 529, size: 256, elements: !44)
!44 = !{!45, !47, !48, !49, !50, !51}
!45 = !DIDerivedType(tag: DW_TAG_member, name: "next", scope: !43, file: !42, line: 530, baseType: !46, size: 64)
!46 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !43, size: 64)
!47 = !DIDerivedType(tag: DW_TAG_member, name: "k", scope: !43, file: !42, line: 531, baseType: !31, size: 32, offset: 64)
!48 = !DIDerivedType(tag: DW_TAG_member, name: "maxwds", scope: !43, file: !42, line: 531, baseType: !31, size: 32, offset: 96)
!49 = !DIDerivedType(tag: DW_TAG_member, name: "sign", scope: !43, file: !42, line: 531, baseType: !31, size: 32, offset: 128)
!50 = !DIDerivedType(tag: DW_TAG_member, name: "wds", scope: !43, file: !42, line: 531, baseType: !31, size: 32, offset: 160)
!51 = !DIDerivedType(tag: DW_TAG_member, name: "x", scope: !43, file: !42, line: 532, baseType: !52, size: 32, offset: 192)
!52 = !DICompositeType(tag: DW_TAG_array_type, baseType: !7, size: 32, elements: !53)
!53 = !{!54}
!54 = !DISubrange(count: 1)
!55 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !32, size: 64)
!56 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !57, line: 50, baseType: !58)
!57 = !DIFile(filename: "/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/usr/include/sys/_types/_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "f7981334d28e0c246f35cd24042aa2a4")
!58 = !DIDerivedType(tag: DW_TAG_typedef, name: "__darwin_size_t", file: !23, line: 87, baseType: !25)
!59 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !60, size: 64)
!60 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !56)
!61 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!62 = !{!0, !63, !70, !75, !81, !86, !88, !113, !115, !120, !125}
!63 = !DIGlobalVariableExpression(var: !64, expr: !DIExpression())
!64 = distinct !DIGlobalVariable(name: "ruby_digit36_to_number_table", scope: !2, file: !3, line: 56, type: !65, isLocal: false, isDefinition: true)
!65 = !DICompositeType(tag: DW_TAG_array_type, baseType: !66, size: 2048, elements: !68)
!66 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !67)
!67 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!68 = !{!69}
!69 = !DISubrange(count: 256)
!70 = !DIGlobalVariableExpression(var: !71, expr: !DIExpression())
!71 = distinct !DIGlobalVariable(scope: null, file: !3, line: 563, type: !72, isLocal: true, isDefinition: true)
!72 = !DICompositeType(tag: DW_TAG_array_type, baseType: !39, size: 56, elements: !73)
!73 = !{!74}
!74 = !DISubrange(count: 7)
!75 = !DIGlobalVariableExpression(var: !76, expr: !DIExpression())
!76 = distinct !DIGlobalVariable(name: "tens", scope: !2, file: !42, line: 1362, type: !77, isLocal: true, isDefinition: true)
!77 = !DICompositeType(tag: DW_TAG_array_type, baseType: !78, size: 1472, elements: !79)
!78 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !34)
!79 = !{!80}
!80 = !DISubrange(count: 23)
!81 = !DIGlobalVariableExpression(var: !82, expr: !DIExpression())
!82 = distinct !DIGlobalVariable(name: "bigtens", scope: !2, file: !42, line: 1373, type: !83, isLocal: true, isDefinition: true)
!83 = !DICompositeType(tag: DW_TAG_array_type, baseType: !78, size: 320, elements: !84)
!84 = !{!85}
!85 = !DISubrange(count: 5)
!86 = !DIGlobalVariableExpression(var: !87, expr: !DIExpression())
!87 = distinct !DIGlobalVariable(name: "tinytens", scope: !2, file: !42, line: 1374, type: !83, isLocal: true, isDefinition: true)
!88 = !DIGlobalVariableExpression(var: !89, expr: !DIExpression())
!89 = distinct !DIGlobalVariable(name: "p05", scope: !90, file: !42, line: 861, type: !109, isLocal: true, isDefinition: true)
!90 = distinct !DISubprogram(name: "pow5mult", scope: !42, file: !42, line: 857, type: !91, scopeLine: 858, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !93)
!91 = !DISubroutineType(types: !92)
!92 = !{!40, !40, !31}
!93 = !{!94, !95, !96, !97, !98, !99, !100, !103}
!94 = !DILocalVariable(name: "b", arg: 1, scope: !90, file: !42, line: 857, type: !40)
!95 = !DILocalVariable(name: "k", arg: 2, scope: !90, file: !42, line: 857, type: !31)
!96 = !DILocalVariable(name: "b1", scope: !90, file: !42, line: 859, type: !40)
!97 = !DILocalVariable(name: "p5", scope: !90, file: !42, line: 859, type: !40)
!98 = !DILocalVariable(name: "p51", scope: !90, file: !42, line: 859, type: !40)
!99 = !DILocalVariable(name: "i", scope: !90, file: !42, line: 860, type: !31)
!100 = !DILocalVariable(name: "tmp", scope: !101, file: !42, line: 890, type: !40)
!101 = distinct !DILexicalBlock(scope: !102, file: !42, line: 890, column: 5)
!102 = distinct !DILexicalBlock(scope: !90, file: !42, line: 890, column: 5)
!103 = !DILocalVariable(name: "tmp", scope: !104, file: !42, line: 900, type: !40)
!104 = distinct !DILexicalBlock(scope: !105, file: !42, line: 900, column: 9)
!105 = distinct !DILexicalBlock(scope: !106, file: !42, line: 900, column: 9)
!106 = distinct !DILexicalBlock(scope: !107, file: !42, line: 891, column: 14)
!107 = distinct !DILexicalBlock(scope: !108, file: !42, line: 891, column: 5)
!108 = distinct !DILexicalBlock(scope: !90, file: !42, line: 891, column: 5)
!109 = !DICompositeType(tag: DW_TAG_array_type, baseType: !110, size: 96, elements: !111)
!110 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !31)
!111 = !{!112}
!112 = !DISubrange(count: 3)
!113 = !DIGlobalVariableExpression(var: !114, expr: !DIExpression())
!114 = distinct !DIGlobalVariable(name: "p5s", scope: !2, file: !42, line: 854, type: !40, isLocal: true, isDefinition: true)
!115 = !DIGlobalVariableExpression(var: !116, expr: !DIExpression())
!116 = distinct !DIGlobalVariable(name: "INFSTR", scope: !2, file: !42, line: 2603, type: !117, isLocal: true, isDefinition: true)
!117 = !DICompositeType(tag: DW_TAG_array_type, baseType: !39, size: 72, elements: !118)
!118 = !{!119}
!119 = !DISubrange(count: 9)
!120 = !DIGlobalVariableExpression(var: !121, expr: !DIExpression())
!121 = distinct !DIGlobalVariable(name: "NANSTR", scope: !2, file: !42, line: 2604, type: !122, isLocal: true, isDefinition: true)
!122 = !DICompositeType(tag: DW_TAG_array_type, baseType: !39, size: 32, elements: !123)
!123 = !{!124}
!124 = !DISubrange(count: 4)
!125 = !DIGlobalVariableExpression(var: !126, expr: !DIExpression())
!126 = distinct !DIGlobalVariable(name: "ZEROSTR", scope: !2, file: !42, line: 2605, type: !127, isLocal: true, isDefinition: true)
!127 = !DICompositeType(tag: DW_TAG_array_type, baseType: !39, size: 16, elements: !128)
!128 = !{!129}
!129 = !DISubrange(count: 2)
!130 = !DICompositeType(tag: DW_TAG_array_type, baseType: !39, size: 264, elements: !131)
!131 = !{!132}
!132 = !DISubrange(count: 33)
!133 = !{i32 2, !"SDK Version", [2 x i32] [i32 27, i32 0]}
!134 = !{i32 7, !"Dwarf Version", i32 5}
!135 = !{i32 2, !"Debug Info Version", i32 3}
!136 = !{i32 1, !"wchar_size", i32 4}
!137 = !{i32 8, !"PIC Level", i32 2}
!138 = !{i32 7, !"uwtable", i32 1}
!139 = !{i32 7, !"frame-pointer", i32 1}
!140 = !{i32 7, !"debug-info-assignment-tracking", i1 true}
!141 = !{!"Apple clang version 21.0.0 (clang-2100.3.34.2)"}
!142 = distinct !DISubprogram(name: "ruby_scan_oct", scope: !3, file: !3, line: 39, type: !143, scopeLine: 40, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !146)
!143 = !DISubroutineType(types: !144)
!144 = !{!25, !38, !56, !145}
!145 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !56, size: 64)
!146 = !{!147, !148, !149, !150, !151}
!147 = !DILocalVariable(name: "start", arg: 1, scope: !142, file: !3, line: 39, type: !38)
!148 = !DILocalVariable(name: "len", arg: 2, scope: !142, file: !3, line: 39, type: !56)
!149 = !DILocalVariable(name: "retlen", arg: 3, scope: !142, file: !3, line: 39, type: !145)
!150 = !DILocalVariable(name: "overflow", scope: !142, file: !3, line: 41, type: !31)
!151 = !DILocalVariable(name: "val", scope: !142, file: !3, line: 42, type: !25)
!152 = !DILocation(line: 0, scope: !142)
!153 = !DILocalVariable(name: "str", arg: 1, scope: !154, file: !3, line: 78, type: !38)
!154 = distinct !DISubprogram(name: "ruby_scan_digits", scope: !3, file: !3, line: 78, type: !155, scopeLine: 79, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !158)
!155 = !DISubroutineType(types: !156)
!156 = !{!25, !38, !20, !31, !145, !157}
!157 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !31, size: 64)
!158 = !{!153, !159, !160, !161, !162, !163, !164, !165, !166, !167}
!159 = !DILocalVariable(name: "len", arg: 2, scope: !154, file: !3, line: 78, type: !20)
!160 = !DILocalVariable(name: "base", arg: 3, scope: !154, file: !3, line: 78, type: !31)
!161 = !DILocalVariable(name: "retlen", arg: 4, scope: !154, file: !3, line: 78, type: !145)
!162 = !DILocalVariable(name: "overflow", arg: 5, scope: !154, file: !3, line: 78, type: !157)
!163 = !DILocalVariable(name: "start", scope: !154, file: !3, line: 83, type: !38)
!164 = !DILocalVariable(name: "ret", scope: !154, file: !3, line: 84, type: !25)
!165 = !DILocalVariable(name: "x", scope: !154, file: !3, line: 84, type: !25)
!166 = !DILocalVariable(name: "mul_overflow", scope: !154, file: !3, line: 85, type: !25)
!167 = !DILocalVariable(name: "d", scope: !168, file: !3, line: 95, type: !31)
!168 = distinct !DILexicalBlock(scope: !154, file: !3, line: 94, column: 8)
!169 = !DILocation(line: 0, scope: !154, inlinedAt: !170)
!170 = distinct !DILocation(line: 42, column: 25, scope: !142)
!171 = !DILocation(line: 89, column: 10, scope: !172, inlinedAt: !170)
!172 = distinct !DILexicalBlock(scope: !154, file: !3, line: 89, column: 9)
!173 = !DILocation(line: 89, column: 9, scope: !172, inlinedAt: !170)
!174 = !DILocation(line: 94, column: 5, scope: !154, inlinedAt: !170)
!175 = !DILocation(line: 95, column: 61, scope: !168, inlinedAt: !170)
!176 = !{!177, !177, i64 0}
!177 = !{!"omnipotent char", !178, i64 0}
!178 = !{!"Simple C/C++ TBAA"}
!179 = !DILocation(line: 95, column: 17, scope: !168, inlinedAt: !170)
!180 = !DILocation(line: 96, column: 15, scope: !181, inlinedAt: !170)
!181 = distinct !DILexicalBlock(scope: !168, file: !3, line: 96, column: 13)
!182 = !DILocation(line: 96, column: 21, scope: !181, inlinedAt: !170)
!183 = !DILocation(line: 95, column: 65, scope: !168, inlinedAt: !170)
!184 = !DILocation(line: 102, column: 13, scope: !168, inlinedAt: !170)
!185 = !DILocation(line: 104, column: 16, scope: !168, inlinedAt: !170)
!186 = !DILocation(line: 104, column: 13, scope: !168, inlinedAt: !170)
!187 = !DILocation(line: 0, scope: !168, inlinedAt: !170)
!188 = !DILocation(line: 107, column: 25, scope: !154, inlinedAt: !170)
!189 = !DILocation(line: 107, column: 22, scope: !154, inlinedAt: !170)
!190 = !DILocation(line: 107, column: 5, scope: !168, inlinedAt: !170)
!191 = distinct !{!191, !174, !192, !193}
!192 = !DILocation(line: 107, column: 30, scope: !154, inlinedAt: !170)
!193 = !{!"llvm.loop.mustprogress"}
!194 = !DILocation(line: 108, column: 19, scope: !154, inlinedAt: !170)
!195 = !DILocation(line: 109, column: 5, scope: !154, inlinedAt: !170)
!196 = !{!197, !197, i64 0}
!197 = !{!"long", !177, i64 0}
!198 = !DILocation(line: 44, column: 5, scope: !142)
!199 = !DILocation(line: 0, scope: !154)
!200 = !DILocation(line: 85, column: 56, scope: !154)
!201 = !DILocation(line: 87, column: 15, scope: !154)
!202 = !{!203, !203, i64 0}
!203 = !{!"int", !177, i64 0}
!204 = !DILocation(line: 89, column: 10, scope: !172)
!205 = !DILocation(line: 89, column: 9, scope: !172)
!206 = !DILocation(line: 94, column: 5, scope: !154)
!207 = !DILocation(line: 95, column: 61, scope: !168)
!208 = !DILocation(line: 95, column: 17, scope: !168)
!209 = !DILocation(line: 96, column: 15, scope: !181)
!210 = !DILocation(line: 96, column: 21, scope: !181)
!211 = !DILocation(line: 95, column: 65, scope: !168)
!212 = !DILocation(line: 100, column: 26, scope: !213)
!213 = distinct !DILexicalBlock(scope: !168, file: !3, line: 100, column: 13)
!214 = !DILocation(line: 102, column: 13, scope: !168)
!215 = !DILocation(line: 104, column: 16, scope: !168)
!216 = !DILocation(line: 104, column: 13, scope: !168)
!217 = !DILocation(line: 105, column: 17, scope: !218)
!218 = distinct !DILexicalBlock(scope: !168, file: !3, line: 105, column: 13)
!219 = !DILocation(line: 107, column: 5, scope: !154)
!220 = !DILocation(line: 0, scope: !168)
!221 = !DILocation(line: 107, column: 25, scope: !154)
!222 = !DILocation(line: 107, column: 22, scope: !154)
!223 = !DILocation(line: 107, column: 5, scope: !168)
!224 = distinct !{!224, !206, !225, !193}
!225 = !DILocation(line: 107, column: 30, scope: !154)
!226 = !DILocation(line: 108, column: 19, scope: !154)
!227 = !DILocation(line: 109, column: 5, scope: !154)
!228 = !DILocation(line: 110, column: 1, scope: !154)
!229 = distinct !DISubprogram(name: "ruby_scan_hex", scope: !3, file: !3, line: 48, type: !143, scopeLine: 49, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !230)
!230 = !{!231, !232, !233, !234, !235}
!231 = !DILocalVariable(name: "start", arg: 1, scope: !229, file: !3, line: 48, type: !38)
!232 = !DILocalVariable(name: "len", arg: 2, scope: !229, file: !3, line: 48, type: !56)
!233 = !DILocalVariable(name: "retlen", arg: 3, scope: !229, file: !3, line: 48, type: !145)
!234 = !DILocalVariable(name: "overflow", scope: !229, file: !3, line: 50, type: !31)
!235 = !DILocalVariable(name: "val", scope: !229, file: !3, line: 51, type: !25)
!236 = !DILocation(line: 0, scope: !229)
!237 = !DILocation(line: 0, scope: !154, inlinedAt: !238)
!238 = distinct !DILocation(line: 51, column: 25, scope: !229)
!239 = !DILocation(line: 89, column: 10, scope: !172, inlinedAt: !238)
!240 = !DILocation(line: 89, column: 9, scope: !172, inlinedAt: !238)
!241 = !DILocation(line: 94, column: 5, scope: !154, inlinedAt: !238)
!242 = !DILocation(line: 95, column: 61, scope: !168, inlinedAt: !238)
!243 = !DILocation(line: 95, column: 17, scope: !168, inlinedAt: !238)
!244 = !DILocation(line: 96, column: 15, scope: !181, inlinedAt: !238)
!245 = !DILocation(line: 96, column: 21, scope: !181, inlinedAt: !238)
!246 = !DILocation(line: 95, column: 65, scope: !168, inlinedAt: !238)
!247 = !DILocation(line: 102, column: 13, scope: !168, inlinedAt: !238)
!248 = !DILocation(line: 104, column: 16, scope: !168, inlinedAt: !238)
!249 = !DILocation(line: 104, column: 13, scope: !168, inlinedAt: !238)
!250 = !DILocation(line: 0, scope: !168, inlinedAt: !238)
!251 = !DILocation(line: 107, column: 25, scope: !154, inlinedAt: !238)
!252 = !DILocation(line: 107, column: 22, scope: !154, inlinedAt: !238)
!253 = !DILocation(line: 107, column: 5, scope: !168, inlinedAt: !238)
!254 = distinct !{!254, !241, !255, !193}
!255 = !DILocation(line: 107, column: 30, scope: !154, inlinedAt: !238)
!256 = !DILocation(line: 108, column: 19, scope: !154, inlinedAt: !238)
!257 = !DILocation(line: 109, column: 5, scope: !154, inlinedAt: !238)
!258 = !DILocation(line: 53, column: 5, scope: !229)
!259 = distinct !DISubprogram(name: "ruby_strtoul", scope: !3, file: !3, line: 113, type: !260, scopeLine: 114, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !263)
!260 = !DISubroutineType(types: !261)
!261 = !{!25, !38, !262, !31}
!262 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !27, size: 64)
!263 = !{!264, !265, !266, !267, !268, !269, !270, !271, !272, !273}
!264 = !DILocalVariable(name: "str", arg: 1, scope: !259, file: !3, line: 113, type: !38)
!265 = !DILocalVariable(name: "endptr", arg: 2, scope: !259, file: !3, line: 113, type: !262)
!266 = !DILocalVariable(name: "base", arg: 3, scope: !259, file: !3, line: 113, type: !31)
!267 = !DILocalVariable(name: "c", scope: !259, file: !3, line: 115, type: !31)
!268 = !DILocalVariable(name: "b", scope: !259, file: !3, line: 115, type: !31)
!269 = !DILocalVariable(name: "overflow", scope: !259, file: !3, line: 115, type: !31)
!270 = !DILocalVariable(name: "sign", scope: !259, file: !3, line: 116, type: !31)
!271 = !DILocalVariable(name: "len", scope: !259, file: !3, line: 117, type: !56)
!272 = !DILocalVariable(name: "ret", scope: !259, file: !3, line: 118, type: !25)
!273 = !DILocalVariable(name: "subject_found", scope: !259, file: !3, line: 119, type: !38)
!274 = !DILocation(line: 0, scope: !259)
!275 = !DILocation(line: 121, column: 14, scope: !276)
!276 = distinct !DILexicalBlock(scope: !259, file: !3, line: 121, column: 9)
!277 = !DILocation(line: 122, column: 9, scope: !278)
!278 = distinct !DILexicalBlock(scope: !276, file: !3, line: 121, column: 19)
!279 = !DILocation(line: 122, column: 15, scope: !278)
!280 = !DILocation(line: 123, column: 9, scope: !278)
!281 = !DILocation(line: 126, column: 14, scope: !282)
!282 = distinct !DILexicalBlock(scope: !259, file: !3, line: 126, column: 9)
!283 = !DILocation(line: 126, column: 19, scope: !282)
!284 = !DILocation(line: 131, column: 17, scope: !259)
!285 = !DILocation(line: 131, column: 23, scope: !259)
!286 = !DILocation(line: 127, column: 9, scope: !287)
!287 = distinct !DILexicalBlock(scope: !282, file: !3, line: 126, column: 33)
!288 = !DILocation(line: 127, column: 15, scope: !287)
!289 = !DILocation(line: 128, column: 9, scope: !287)
!290 = !DILocalVariable(name: "c", arg: 1, scope: !291, file: !292, line: 395, type: !31)
!291 = distinct !DISubprogram(name: "rb_isspace", scope: !292, file: !292, line: 395, type: !293, scopeLine: 396, flags: DIFlagArtificial | DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !295)
!292 = !DIFile(filename: "../include/ruby/internal/ctype.h", directory: ".", checksumkind: CSK_MD5, checksum: "05d1fd6b84023f22b74db620f13a281c")
!293 = !DISubroutineType(types: !294)
!294 = !{!31, !31}
!295 = !{!290}
!296 = !DILocation(line: 0, scope: !291, inlinedAt: !297)
!297 = distinct !DILocation(line: 131, column: 26, scope: !259)
!298 = !DILocation(line: 397, column: 14, scope: !291, inlinedAt: !297)
!299 = !DILocation(line: 397, column: 21, scope: !291, inlinedAt: !297)
!300 = !DILocation(line: 131, column: 5, scope: !259)
!301 = !DILocation(line: 132, column: 12, scope: !259)
!302 = distinct !{!302, !300, !301, !193}
!303 = !DILocation(line: 134, column: 11, scope: !304)
!304 = distinct !DILexicalBlock(scope: !259, file: !3, line: 134, column: 9)
!305 = !DILocation(line: 136, column: 12, scope: !306)
!306 = distinct !DILexicalBlock(scope: !304, file: !3, line: 134, column: 19)
!307 = !DILocation(line: 137, column: 5, scope: !306)
!308 = !DILocation(line: 140, column: 12, scope: !309)
!309 = distinct !DILexicalBlock(scope: !310, file: !3, line: 138, column: 24)
!310 = distinct !DILexicalBlock(scope: !304, file: !3, line: 138, column: 14)
!311 = !DILocation(line: 141, column: 5, scope: !309)
!312 = !DILocation(line: 143, column: 9, scope: !313)
!313 = distinct !DILexicalBlock(scope: !259, file: !3, line: 143, column: 9)
!314 = !DILocation(line: 143, column: 16, scope: !313)
!315 = !DILocation(line: 144, column: 28, scope: !316)
!316 = distinct !DILexicalBlock(scope: !313, file: !3, line: 143, column: 24)
!317 = !DILocation(line: 145, column: 18, scope: !318)
!318 = distinct !DILexicalBlock(scope: !316, file: !3, line: 145, column: 13)
!319 = !DILocation(line: 145, column: 23, scope: !318)
!320 = !DILocation(line: 146, column: 17, scope: !321)
!321 = distinct !DILexicalBlock(scope: !322, file: !3, line: 146, column: 17)
!322 = distinct !DILexicalBlock(scope: !318, file: !3, line: 145, column: 38)
!323 = !DILocation(line: 146, column: 31, scope: !321)
!324 = !DILocation(line: 148, column: 21, scope: !325)
!325 = distinct !DILexicalBlock(scope: !321, file: !3, line: 146, column: 49)
!326 = !DILocation(line: 149, column: 13, scope: !325)
!327 = !DILocation(line: 151, column: 21, scope: !328)
!328 = distinct !DILexicalBlock(scope: !321, file: !3, line: 150, column: 18)
!329 = !DILocation(line: 161, column: 18, scope: !330)
!330 = distinct !DILexicalBlock(scope: !313, file: !3, line: 160, column: 10)
!331 = !DILocation(line: 161, column: 13, scope: !330)
!332 = !DILocation(line: 0, scope: !313)
!333 = !DILocation(line: 0, scope: !154, inlinedAt: !334)
!334 = distinct !DILocation(line: 164, column: 11, scope: !259)
!335 = !DILocation(line: 85, column: 56, scope: !154, inlinedAt: !334)
!336 = !DILocation(line: 95, column: 61, scope: !168, inlinedAt: !334)
!337 = !DILocation(line: 95, column: 17, scope: !168, inlinedAt: !334)
!338 = !DILocation(line: 96, column: 15, scope: !181, inlinedAt: !334)
!339 = !DILocation(line: 96, column: 21, scope: !181, inlinedAt: !334)
!340 = !DILocation(line: 95, column: 65, scope: !168, inlinedAt: !334)
!341 = !DILocation(line: 100, column: 26, scope: !213, inlinedAt: !334)
!342 = !DILocation(line: 102, column: 13, scope: !168, inlinedAt: !334)
!343 = !DILocation(line: 104, column: 16, scope: !168, inlinedAt: !334)
!344 = !DILocation(line: 104, column: 13, scope: !168, inlinedAt: !334)
!345 = !DILocation(line: 105, column: 17, scope: !218, inlinedAt: !334)
!346 = !DILocation(line: 107, column: 5, scope: !154, inlinedAt: !334)
!347 = !DILocation(line: 0, scope: !168, inlinedAt: !334)
!348 = !DILocation(line: 172, column: 9, scope: !349)
!349 = distinct !DILexicalBlock(scope: !259, file: !3, line: 172, column: 9)
!350 = !DILocation(line: 169, column: 9, scope: !351)
!351 = distinct !DILexicalBlock(scope: !259, file: !3, line: 169, column: 9)
!352 = !DILocation(line: 84, column: 19, scope: !154, inlinedAt: !334)
!353 = !DILocation(line: 166, column: 11, scope: !354)
!354 = distinct !DILexicalBlock(scope: !259, file: !3, line: 166, column: 9)
!355 = !DILocation(line: 108, column: 19, scope: !154, inlinedAt: !334)
!356 = !DILocation(line: 170, column: 17, scope: !351)
!357 = !{!358, !358, i64 0}
!358 = !{!"p1 omnipotent char", !359, i64 0}
!359 = !{!"any pointer", !177, i64 0}
!360 = !DILocation(line: 170, column: 9, scope: !351)
!361 = !DILocation(line: 173, column: 9, scope: !362)
!362 = distinct !DILexicalBlock(scope: !349, file: !3, line: 172, column: 19)
!363 = !DILocation(line: 173, column: 15, scope: !362)
!364 = !DILocation(line: 174, column: 9, scope: !362)
!365 = !DILocation(line: 177, column: 14, scope: !366)
!366 = distinct !DILexicalBlock(scope: !259, file: !3, line: 177, column: 9)
!367 = !DILocation(line: 184, column: 1, scope: !259)
!368 = !DISubprogram(name: "rb_errno_ptr", scope: !369, file: !369, line: 372, type: !370, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!369 = !DIFile(filename: "../include/ruby/ruby.h", directory: ".", checksumkind: CSK_MD5, checksum: "11e0e9f7fb2893d44ece43ecea90f8d8")
!370 = !DISubroutineType(types: !371)
!371 = !{!157}
!372 = distinct !DISubprogram(name: "ruby_qsort", scope: !3, file: !3, line: 218, type: !373, scopeLine: 219, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !382)
!373 = !DISubroutineType(types: !374)
!374 = !{null, !32, !375, !375, !376, !32}
!375 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !56)
!376 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !377, size: 64)
!377 = !DIDerivedType(tag: DW_TAG_typedef, name: "cmpfunc_t", file: !3, line: 193, baseType: !378)
!378 = !DISubroutineType(types: !379)
!379 = !{!31, !380, !380, !32}
!380 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !381, size: 64)
!381 = !DIDerivedType(tag: DW_TAG_const_type, baseType: null)
!382 = !{!383, !384, !385, !386, !387, !388}
!383 = !DILocalVariable(name: "base", arg: 1, scope: !372, file: !3, line: 218, type: !32)
!384 = !DILocalVariable(name: "nel", arg: 2, scope: !372, file: !3, line: 218, type: !375)
!385 = !DILocalVariable(name: "size", arg: 3, scope: !372, file: !3, line: 218, type: !375)
!386 = !DILocalVariable(name: "cmp", arg: 4, scope: !372, file: !3, line: 218, type: !376)
!387 = !DILocalVariable(name: "d", arg: 5, scope: !372, file: !3, line: 218, type: !32)
!388 = !DILocalVariable(name: "args", scope: !372, file: !3, line: 220, type: !389)
!389 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "bsd_qsort_r_args", file: !3, line: 205, size: 128, elements: !390)
!390 = !{!391, !392}
!391 = !DIDerivedType(tag: DW_TAG_member, name: "cmp", scope: !389, file: !3, line: 206, baseType: !376, size: 64)
!392 = !DIDerivedType(tag: DW_TAG_member, name: "arg", scope: !389, file: !3, line: 207, baseType: !32, size: 64, offset: 64)
!393 = distinct !DIAssignID()
!394 = !DILocation(line: 0, scope: !372)
!395 = !DILocation(line: 220, column: 5, scope: !372)
!396 = !DILocation(line: 221, column: 14, scope: !372)
!397 = !{!398, !359, i64 0}
!398 = !{!"bsd_qsort_r_args", !359, i64 0, !359, i64 8}
!399 = distinct !DIAssignID()
!400 = !DILocation(line: 222, column: 10, scope: !372)
!401 = !DILocation(line: 222, column: 14, scope: !372)
!402 = !{!398, !359, i64 8}
!403 = distinct !DIAssignID()
!404 = !DILocation(line: 223, column: 5, scope: !372)
!405 = !DILocation(line: 224, column: 1, scope: !372)
!406 = !DISubprogram(name: "qsort_r", scope: !407, file: !407, line: 371, type: !408, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!407 = !DIFile(filename: "/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/usr/include/_stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "9300554b61885f729c16418150784f35")
!408 = !DISubroutineType(types: !409)
!409 = !{null, !32, !56, !56, !32, !410}
!410 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !411, size: 64)
!411 = !DISubroutineType(types: !412)
!412 = !{!31, !32, !380, !380}
!413 = distinct !DISubprogram(name: "cmp_bsd_qsort", scope: !3, file: !3, line: 211, type: !411, scopeLine: 212, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !414)
!414 = !{!415, !416, !417, !418}
!415 = !DILocalVariable(name: "d", arg: 1, scope: !413, file: !3, line: 211, type: !32)
!416 = !DILocalVariable(name: "a", arg: 2, scope: !413, file: !3, line: 211, type: !380)
!417 = !DILocalVariable(name: "b", arg: 3, scope: !413, file: !3, line: 211, type: !380)
!418 = !DILocalVariable(name: "args", scope: !413, file: !3, line: 213, type: !419)
!419 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !420, size: 64)
!420 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !389)
!421 = !DILocation(line: 0, scope: !413)
!422 = !DILocation(line: 214, column: 20, scope: !413)
!423 = !DILocation(line: 214, column: 37, scope: !413)
!424 = !DILocation(line: 214, column: 12, scope: !413)
!425 = !DILocation(line: 214, column: 5, scope: !413)
!426 = distinct !DISubprogram(name: "ruby_strdup", scope: !3, file: !3, line: 511, type: !427, scopeLine: 512, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !429)
!427 = !DISubroutineType(types: !428)
!428 = !{!27, !38}
!429 = !{!430, !431, !432}
!430 = !DILocalVariable(name: "str", arg: 1, scope: !426, file: !3, line: 511, type: !38)
!431 = !DILocalVariable(name: "tmp", scope: !426, file: !3, line: 513, type: !27)
!432 = !DILocalVariable(name: "len", scope: !426, file: !3, line: 514, type: !56)
!433 = !DILocation(line: 0, scope: !426)
!434 = !DILocation(line: 514, column: 18, scope: !426)
!435 = !DILocation(line: 514, column: 30, scope: !426)
!436 = !DILocation(line: 516, column: 11, scope: !426)
!437 = !DILocalVariable(name: "dest", arg: 1, scope: !438, file: !439, line: 711, type: !32)
!438 = distinct !DISubprogram(name: "ruby_nonempty_memcpy", scope: !439, file: !439, line: 711, type: !440, scopeLine: 712, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !442)
!439 = !DIFile(filename: "../include/ruby/internal/memory.h", directory: ".", checksumkind: CSK_MD5, checksum: "3217493138f6af7e9cf08f6200bcdb05")
!440 = !DISubroutineType(types: !441)
!441 = !{!32, !32, !380, !56}
!442 = !{!437, !443, !444}
!443 = !DILocalVariable(name: "src", arg: 2, scope: !438, file: !439, line: 711, type: !380)
!444 = !DILocalVariable(name: "n", arg: 3, scope: !438, file: !439, line: 711, type: !56)
!445 = !DILocation(line: 0, scope: !438, inlinedAt: !446)
!446 = distinct !DILocation(line: 517, column: 5, scope: !426)
!447 = !DILocation(line: 713, column: 9, scope: !448, inlinedAt: !446)
!448 = distinct !DILexicalBlock(scope: !438, file: !439, line: 713, column: 9)
!449 = !DILocation(line: 714, column: 16, scope: !450, inlinedAt: !446)
!450 = distinct !DILexicalBlock(scope: !448, file: !439, line: 713, column: 12)
!451 = !DILocation(line: 714, column: 9, scope: !450, inlinedAt: !446)
!452 = !DILocation(line: 519, column: 5, scope: !426)
!453 = !DISubprogram(name: "strlen", scope: !454, file: !454, line: 96, type: !455, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!454 = !DIFile(filename: "/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/usr/include/_string.h", directory: "", checksumkind: CSK_MD5, checksum: "f3896c7cfc45aebfb770e493ae07cb17")
!455 = !DISubroutineType(types: !456)
!456 = !{!25, !38}
!457 = !DISubprogram(name: "ruby_xmalloc", scope: !458, file: !458, line: 90, type: !459, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!458 = !DIFile(filename: "../include/ruby/internal/xmalloc.h", directory: ".", checksumkind: CSK_MD5, checksum: "c5fac46b3ba93d0733ab73cc59a2d7bf")
!459 = !DISubroutineType(types: !460)
!460 = !{!32, !56}
!461 = distinct !DISubprogram(name: "ruby_getcwd", scope: !3, file: !3, line: 560, type: !462, scopeLine: 561, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !464)
!462 = !DISubroutineType(types: !463)
!463 = !{!27}
!464 = !{!465}
!465 = !DILocalVariable(name: "cwd", scope: !461, file: !3, line: 562, type: !27)
!466 = !DILocation(line: 562, column: 17, scope: !461)
!467 = !DILocation(line: 0, scope: !461)
!468 = !DILocation(line: 563, column: 10, scope: !469)
!469 = distinct !DILexicalBlock(scope: !461, file: !3, line: 563, column: 9)
!470 = !DILocation(line: 563, column: 9, scope: !469)
!471 = !DILocation(line: 563, column: 15, scope: !469)
!472 = !DILocation(line: 564, column: 45, scope: !461)
!473 = !DILocation(line: 564, column: 20, scope: !461)
!474 = !DILocation(line: 564, column: 12, scope: !461)
!475 = !DILocation(line: 564, column: 5, scope: !461)
!476 = !DISubprogram(name: "getcwd", scope: !477, file: !477, line: 461, type: !478, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!477 = !DIFile(filename: "/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/usr/include/unistd.h", directory: "", checksumkind: CSK_MD5, checksum: "89cfe86f03f0fbd36f970c4b849c6a47")
!478 = !DISubroutineType(types: !479)
!479 = !{!27, !27, !56}
!480 = !DISubprogram(name: "rb_sys_fail", scope: !481, file: !481, line: 190, type: !482, flags: DIFlagPrototyped | DIFlagNoReturn, spFlags: DISPFlagOptimized)
!481 = !DIFile(filename: "../include/ruby/internal/error.h", directory: ".", checksumkind: CSK_MD5, checksum: "6baa09bc7bb8297369f654c00c954a94")
!482 = !DISubroutineType(types: !483)
!483 = !{null, !38}
!484 = !DISubprogram(name: "rb_ensure", scope: !485, file: !485, line: 384, type: !486, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!485 = !DIFile(filename: "../include/ruby/internal/iterator.h", directory: ".", checksumkind: CSK_MD5, checksum: "250d45a419a023601d0ac2dd983d320d")
!486 = !DISubroutineType(types: !487)
!487 = !{!29, !488, !29, !488, !29}
!488 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !489, size: 64)
!489 = !DISubroutineType(types: !490)
!490 = !{!29, !29}
!491 = distinct !DISubprogram(name: "getcwd_strdup", scope: !3, file: !3, line: 547, type: !489, scopeLine: 548, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !492)
!492 = !{!493}
!493 = !DILocalVariable(name: "arg", arg: 1, scope: !491, file: !3, line: 547, type: !29)
!494 = !DILocation(line: 0, scope: !491)
!495 = !DILocation(line: 549, column: 31, scope: !491)
!496 = !DILocation(line: 0, scope: !426, inlinedAt: !497)
!497 = distinct !DILocation(line: 549, column: 19, scope: !491)
!498 = !DILocation(line: 514, column: 18, scope: !426, inlinedAt: !497)
!499 = !DILocation(line: 514, column: 30, scope: !426, inlinedAt: !497)
!500 = !DILocation(line: 516, column: 11, scope: !426, inlinedAt: !497)
!501 = !DILocation(line: 0, scope: !438, inlinedAt: !502)
!502 = distinct !DILocation(line: 517, column: 5, scope: !426, inlinedAt: !497)
!503 = !DILocation(line: 713, column: 9, scope: !448, inlinedAt: !502)
!504 = !DILocation(line: 714, column: 16, scope: !450, inlinedAt: !502)
!505 = !DILocation(line: 714, column: 9, scope: !450, inlinedAt: !502)
!506 = !DILocation(line: 549, column: 12, scope: !491)
!507 = !DILocation(line: 549, column: 5, scope: !491)
!508 = distinct !DISubprogram(name: "getcwd_free", scope: !3, file: !3, line: 553, type: !489, scopeLine: 554, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !509)
!509 = !{!510}
!510 = !DILocalVariable(name: "arg", arg: 1, scope: !508, file: !3, line: 553, type: !29)
!511 = !DILocation(line: 0, scope: !508)
!512 = !DILocation(line: 555, column: 10, scope: !508)
!513 = !DILocation(line: 555, column: 5, scope: !508)
!514 = !DILocation(line: 556, column: 5, scope: !508)
!515 = distinct !DISubprogram(name: "ruby_each_words", scope: !3, file: !3, line: 590, type: !516, scopeLine: 591, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !521)
!516 = !DISubroutineType(types: !517)
!517 = !{null, !38, !518, !32}
!518 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !519, size: 64)
!519 = !DISubroutineType(types: !520)
!520 = !{null, !38, !31, !32}
!521 = !{!522, !523, !524, !525, !526}
!522 = !DILocalVariable(name: "str", arg: 1, scope: !515, file: !3, line: 590, type: !38)
!523 = !DILocalVariable(name: "func", arg: 2, scope: !515, file: !3, line: 590, type: !518)
!524 = !DILocalVariable(name: "arg", arg: 3, scope: !515, file: !3, line: 590, type: !32)
!525 = !DILocalVariable(name: "end", scope: !515, file: !3, line: 592, type: !38)
!526 = !DILocalVariable(name: "len", scope: !515, file: !3, line: 593, type: !31)
!527 = !DILocation(line: 0, scope: !515)
!528 = !DILocation(line: 595, column: 10, scope: !529)
!529 = distinct !DILexicalBlock(scope: !515, file: !3, line: 595, column: 9)
!530 = !DILocation(line: 595, column: 9, scope: !529)
!531 = !DILocation(line: 596, column: 12, scope: !532)
!532 = distinct !DILexicalBlock(scope: !533, file: !3, line: 596, column: 5)
!533 = distinct !DILexicalBlock(scope: !515, file: !3, line: 596, column: 5)
!534 = !DILocation(line: 596, column: 5, scope: !533)
!535 = !DILocation(line: 597, column: 24, scope: !536)
!536 = distinct !DILexicalBlock(scope: !532, file: !3, line: 596, column: 29)
!537 = !DILocation(line: 597, column: 30, scope: !536)
!538 = !DILocation(line: 597, column: 49, scope: !536)
!539 = !DILocation(line: 597, column: 9, scope: !536)
!540 = distinct !{!540, !534, !541, !193}
!541 = !DILocation(line: 603, column: 5, scope: !533)
!542 = !DILocation(line: 600, column: 16, scope: !536)
!543 = !DILocation(line: 0, scope: !536)
!544 = !DILocation(line: 600, column: 21, scope: !536)
!545 = !DILocation(line: 600, column: 58, scope: !536)
!546 = !DILocation(line: 600, column: 9, scope: !536)
!547 = distinct !{!547, !546, !545, !193}
!548 = !DILocation(line: 601, column: 25, scope: !536)
!549 = !DILocation(line: 601, column: 15, scope: !536)
!550 = !DILocation(line: 602, column: 9, scope: !536)
!551 = !DILocation(line: 604, column: 1, scope: !515)
!552 = distinct !DISubprogram(name: "ruby_strtod", scope: !42, file: !42, line: 1480, type: !553, scopeLine: 1481, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !555)
!553 = !DISubroutineType(types: !554)
!554 = !{!34, !38, !262}
!555 = !{!556, !557, !558, !559, !560, !561, !562, !563, !564, !565, !566, !567, !568, !569, !570, !571, !572, !573, !574, !575, !576, !577, !578, !579, !580, !581, !582, !583, !584, !585, !593, !594, !595, !596, !597, !598, !599, !600, !601, !602, !603, !604, !605, !611, !612, !617, !624, !631, !640, !641, !642}
!556 = !DILocalVariable(name: "s00", arg: 1, scope: !552, file: !42, line: 1480, type: !38)
!557 = !DILocalVariable(name: "se", arg: 2, scope: !552, file: !42, line: 1480, type: !262)
!558 = !DILocalVariable(name: "scale", scope: !552, file: !42, line: 1483, type: !31)
!559 = !DILocalVariable(name: "bb2", scope: !552, file: !42, line: 1485, type: !31)
!560 = !DILocalVariable(name: "bb5", scope: !552, file: !42, line: 1485, type: !31)
!561 = !DILocalVariable(name: "bbe", scope: !552, file: !42, line: 1485, type: !31)
!562 = !DILocalVariable(name: "bd2", scope: !552, file: !42, line: 1485, type: !31)
!563 = !DILocalVariable(name: "bd5", scope: !552, file: !42, line: 1485, type: !31)
!564 = !DILocalVariable(name: "bbbits", scope: !552, file: !42, line: 1485, type: !31)
!565 = !DILocalVariable(name: "bs2", scope: !552, file: !42, line: 1485, type: !31)
!566 = !DILocalVariable(name: "c", scope: !552, file: !42, line: 1485, type: !31)
!567 = !DILocalVariable(name: "dsign", scope: !552, file: !42, line: 1485, type: !31)
!568 = !DILocalVariable(name: "e", scope: !552, file: !42, line: 1486, type: !31)
!569 = !DILocalVariable(name: "e1", scope: !552, file: !42, line: 1486, type: !31)
!570 = !DILocalVariable(name: "esign", scope: !552, file: !42, line: 1486, type: !31)
!571 = !DILocalVariable(name: "i", scope: !552, file: !42, line: 1486, type: !31)
!572 = !DILocalVariable(name: "j", scope: !552, file: !42, line: 1486, type: !31)
!573 = !DILocalVariable(name: "k", scope: !552, file: !42, line: 1486, type: !31)
!574 = !DILocalVariable(name: "nd", scope: !552, file: !42, line: 1486, type: !31)
!575 = !DILocalVariable(name: "nd0", scope: !552, file: !42, line: 1486, type: !31)
!576 = !DILocalVariable(name: "nf", scope: !552, file: !42, line: 1486, type: !31)
!577 = !DILocalVariable(name: "nz", scope: !552, file: !42, line: 1486, type: !31)
!578 = !DILocalVariable(name: "nz0", scope: !552, file: !42, line: 1486, type: !31)
!579 = !DILocalVariable(name: "sign", scope: !552, file: !42, line: 1486, type: !31)
!580 = !DILocalVariable(name: "s", scope: !552, file: !42, line: 1487, type: !38)
!581 = !DILocalVariable(name: "s0", scope: !552, file: !42, line: 1487, type: !38)
!582 = !DILocalVariable(name: "s1", scope: !552, file: !42, line: 1487, type: !38)
!583 = !DILocalVariable(name: "aadj", scope: !552, file: !42, line: 1488, type: !34)
!584 = !DILocalVariable(name: "adj", scope: !552, file: !42, line: 1488, type: !34)
!585 = !DILocalVariable(name: "aadj1", scope: !552, file: !42, line: 1489, type: !586)
!586 = !DIDerivedType(tag: DW_TAG_typedef, name: "double_u", file: !42, line: 322, baseType: !587)
!587 = !DIDerivedType(tag: DW_TAG_typedef, name: "U", file: !42, line: 309, baseType: !588)
!588 = distinct !DICompositeType(tag: DW_TAG_union_type, file: !42, line: 309, size: 64, elements: !589)
!589 = !{!590, !591}
!590 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !588, file: !42, line: 309, baseType: !34, size: 64)
!591 = !DIDerivedType(tag: DW_TAG_member, name: "L", scope: !588, file: !42, line: 309, baseType: !592, size: 64)
!592 = !DICompositeType(tag: DW_TAG_array_type, baseType: !7, size: 64, elements: !128)
!593 = !DILocalVariable(name: "rv", scope: !552, file: !42, line: 1489, type: !586)
!594 = !DILocalVariable(name: "rv0", scope: !552, file: !42, line: 1489, type: !586)
!595 = !DILocalVariable(name: "L", scope: !552, file: !42, line: 1490, type: !31)
!596 = !DILocalVariable(name: "y", scope: !552, file: !42, line: 1491, type: !7)
!597 = !DILocalVariable(name: "z", scope: !552, file: !42, line: 1491, type: !7)
!598 = !DILocalVariable(name: "bb", scope: !552, file: !42, line: 1492, type: !40)
!599 = !DILocalVariable(name: "bb1", scope: !552, file: !42, line: 1492, type: !40)
!600 = !DILocalVariable(name: "bd", scope: !552, file: !42, line: 1492, type: !40)
!601 = !DILocalVariable(name: "bd0", scope: !552, file: !42, line: 1492, type: !40)
!602 = !DILocalVariable(name: "bs", scope: !552, file: !42, line: 1492, type: !40)
!603 = !DILocalVariable(name: "delta", scope: !552, file: !42, line: 1492, type: !40)
!604 = !DILabel(scope: !552, name: "break2", file: !42, line: 1527, column: 1)
!605 = !DILabel(scope: !606, name: "have_dig", file: !42, line: 1637, column: 1)
!606 = distinct !DILexicalBlock(scope: !607, file: !42, line: 1636, column: 48)
!607 = distinct !DILexicalBlock(scope: !608, file: !42, line: 1636, column: 9)
!608 = distinct !DILexicalBlock(scope: !609, file: !42, line: 1636, column: 9)
!609 = distinct !DILexicalBlock(scope: !610, file: !42, line: 1621, column: 19)
!610 = distinct !DILexicalBlock(scope: !552, file: !42, line: 1621, column: 9)
!611 = !DILabel(scope: !552, name: "dig_done", file: !42, line: 1657, column: 1)
!612 = !DILabel(scope: !613, name: "ret0", file: !42, line: 1724, column: 1)
!613 = distinct !DILexicalBlock(scope: !614, file: !42, line: 1696, column: 26)
!614 = distinct !DILexicalBlock(scope: !615, file: !42, line: 1696, column: 13)
!615 = distinct !DILexicalBlock(scope: !616, file: !42, line: 1695, column: 14)
!616 = distinct !DILexicalBlock(scope: !552, file: !42, line: 1695, column: 9)
!617 = !DILabel(scope: !618, name: "ovfl", file: !42, line: 1848, column: 1)
!618 = distinct !DILexicalBlock(scope: !619, file: !42, line: 1847, column: 38)
!619 = distinct !DILexicalBlock(scope: !620, file: !42, line: 1847, column: 17)
!620 = distinct !DILexicalBlock(scope: !621, file: !42, line: 1846, column: 24)
!621 = distinct !DILexicalBlock(scope: !622, file: !42, line: 1846, column: 13)
!622 = distinct !DILexicalBlock(scope: !623, file: !42, line: 1843, column: 17)
!623 = distinct !DILexicalBlock(scope: !552, file: !42, line: 1843, column: 9)
!624 = !DILabel(scope: !625, name: "undfl", file: !42, line: 1940, column: 1)
!625 = distinct !DILexicalBlock(scope: !626, file: !42, line: 1939, column: 32)
!626 = distinct !DILexicalBlock(scope: !627, file: !42, line: 1939, column: 21)
!627 = distinct !DILexicalBlock(scope: !628, file: !42, line: 1906, column: 23)
!628 = distinct !DILexicalBlock(scope: !629, file: !42, line: 1906, column: 13)
!629 = distinct !DILexicalBlock(scope: !630, file: !42, line: 1902, column: 22)
!630 = distinct !DILexicalBlock(scope: !623, file: !42, line: 1902, column: 14)
!631 = !DILabel(scope: !632, name: "drop_down", file: !42, line: 2207, column: 1)
!632 = distinct !DILexicalBlock(scope: !633, file: !42, line: 2206, column: 63)
!633 = distinct !DILexicalBlock(scope: !634, file: !42, line: 2206, column: 22)
!634 = distinct !DILexicalBlock(scope: !635, file: !42, line: 2184, column: 17)
!635 = distinct !DILexicalBlock(scope: !636, file: !42, line: 2182, column: 21)
!636 = distinct !DILexicalBlock(scope: !637, file: !42, line: 2182, column: 13)
!637 = distinct !DILexicalBlock(scope: !638, file: !42, line: 1967, column: 14)
!638 = distinct !DILexicalBlock(scope: !639, file: !42, line: 1967, column: 5)
!639 = distinct !DILexicalBlock(scope: !552, file: !42, line: 1967, column: 5)
!640 = !DILabel(scope: !637, name: "cont", file: !42, line: 2400, column: 1)
!641 = !DILabel(scope: !552, name: "retfree", file: !42, line: 2436, column: 1)
!642 = !DILabel(scope: !552, name: "ret", file: !42, line: 2442, column: 1)
!643 = distinct !DIAssignID()
!644 = !DILocation(line: 0, scope: !552)
!645 = distinct !DIAssignID()
!646 = !DILocation(line: 1485, column: 5, scope: !552)
!647 = !DILocation(line: 1503, column: 5, scope: !552)
!648 = !DILocation(line: 1503, column: 11, scope: !552)
!649 = !DILocation(line: 1506, column: 10, scope: !650)
!650 = distinct !DILexicalBlock(scope: !552, file: !42, line: 1506, column: 5)
!651 = !DILocation(line: 1506, scope: !650)
!652 = !DILocation(line: 1507, column: 17, scope: !653)
!653 = distinct !DILexicalBlock(scope: !650, file: !42, line: 1506, column: 5)
!654 = !DILocation(line: 1507, column: 9, scope: !653)
!655 = !DILocation(line: 1512, column: 18, scope: !656)
!656 = distinct !DILexicalBlock(scope: !657, file: !42, line: 1512, column: 17)
!657 = distinct !DILexicalBlock(scope: !653, file: !42, line: 1507, column: 21)
!658 = !DILocation(line: 1512, column: 17, scope: !656)
!659 = !DILocation(line: 1506, column: 20, scope: !653)
!660 = !DILocation(line: 1506, column: 5, scope: !653)
!661 = distinct !{!661, !662, !663}
!662 = !DILocation(line: 1506, column: 5, scope: !650)
!663 = !DILocation(line: 1526, column: 9, scope: !650)
!664 = !DILocation(line: 1528, column: 9, scope: !665)
!665 = distinct !DILexicalBlock(scope: !552, file: !42, line: 1528, column: 9)
!666 = !DILocation(line: 0, scope: !650)
!667 = !DILocation(line: 1527, column: 1, scope: !552)
!668 = !DILocation(line: 1528, column: 12, scope: !665)
!669 = !DILocation(line: 1529, column: 6, scope: !670)
!670 = distinct !DILexicalBlock(scope: !671, file: !42, line: 1529, column: 6)
!671 = distinct !DILexicalBlock(scope: !665, file: !42, line: 1528, column: 20)
!672 = !DILocation(line: 1529, column: 18, scope: !670)
!673 = !DILocation(line: 1535, column: 12, scope: !674)
!674 = distinct !DILexicalBlock(scope: !675, file: !42, line: 1535, column: 10)
!675 = distinct !DILexicalBlock(scope: !670, file: !42, line: 1529, column: 34)
!676 = !DILocation(line: 1535, column: 11, scope: !674)
!677 = !DILocation(line: 1535, column: 16, scope: !674)
!678 = !DILocation(line: 1535, column: 44, scope: !674)
!679 = !DILocation(line: 1535, column: 27, scope: !674)
!680 = !DILocation(line: 1535, column: 25, scope: !674)
!681 = !DILocation(line: 1535, column: 49, scope: !674)
!682 = !DILocation(line: 1536, column: 13, scope: !683)
!683 = distinct !DILexicalBlock(scope: !675, file: !42, line: 1536, column: 10)
!684 = !DILocation(line: 0, scope: !675)
!685 = !DILocation(line: 1537, column: 11, scope: !686)
!686 = distinct !DILexicalBlock(scope: !683, file: !42, line: 1536, column: 21)
!687 = !DILocation(line: 1537, column: 10, scope: !686)
!688 = !DILocation(line: 1537, column: 3, scope: !686)
!689 = !DILocation(line: 1539, column: 8, scope: !686)
!690 = !DILocation(line: 1540, column: 6, scope: !686)
!691 = !DILocation(line: 1541, column: 13, scope: !692)
!692 = distinct !DILexicalBlock(scope: !675, file: !42, line: 1541, column: 10)
!693 = !DILocation(line: 1543, column: 26, scope: !694)
!694 = distinct !DILexicalBlock(scope: !695, file: !42, line: 1542, column: 6)
!695 = distinct !DILexicalBlock(scope: !692, file: !42, line: 1541, column: 22)
!696 = !DILocation(line: 1543, column: 38, scope: !694)
!697 = !DILocation(line: 1543, column: 21, scope: !694)
!698 = !DILocation(line: 1543, column: 11, scope: !694)
!699 = !DILocation(line: 1544, column: 11, scope: !694)
!700 = !DILocation(line: 1546, column: 13, scope: !695)
!701 = !DILocation(line: 1546, column: 12, scope: !695)
!702 = !DILocation(line: 1546, column: 17, scope: !695)
!703 = !DILocation(line: 1545, column: 12, scope: !694)
!704 = !DILocation(line: 1546, column: 26, scope: !695)
!705 = !DILocation(line: 1546, column: 3, scope: !694)
!706 = distinct !{!706, !707, !708, !193}
!707 = !DILocation(line: 1542, column: 3, scope: !695)
!708 = !DILocation(line: 1546, column: 47, scope: !695)
!709 = !DILocation(line: 1549, column: 11, scope: !710)
!710 = distinct !DILexicalBlock(scope: !675, file: !42, line: 1549, column: 10)
!711 = !DILocation(line: 1549, column: 14, scope: !710)
!712 = !DILocation(line: 1549, column: 22, scope: !710)
!713 = !DILocation(line: 1549, column: 26, scope: !710)
!714 = !DILocation(line: 1549, column: 25, scope: !710)
!715 = !DILocation(line: 1549, column: 30, scope: !710)
!716 = !DILocation(line: 1549, column: 39, scope: !710)
!717 = !DILocation(line: 1549, column: 37, scope: !710)
!718 = !DILocation(line: 1550, column: 11, scope: !719)
!719 = distinct !DILexicalBlock(scope: !720, file: !42, line: 1550, column: 7)
!720 = distinct !DILexicalBlock(scope: !710, file: !42, line: 1549, column: 62)
!721 = !DILocation(line: 1552, column: 5, scope: !722)
!722 = distinct !DILexicalBlock(scope: !723, file: !42, line: 1551, column: 25)
!723 = distinct !DILexicalBlock(scope: !719, file: !42, line: 1550, column: 16)
!724 = !DILocation(line: 1553, column: 8, scope: !722)
!725 = !DILocation(line: 1551, column: 14, scope: !723)
!726 = !DILocation(line: 1551, column: 7, scope: !723)
!727 = !DILocation(line: 1556, column: 3, scope: !728)
!728 = distinct !DILexicalBlock(scope: !720, file: !42, line: 1556, column: 3)
!729 = !DILocation(line: 1556, column: 10, scope: !730)
!730 = distinct !DILexicalBlock(scope: !728, file: !42, line: 1556, column: 3)
!731 = !DILocation(line: 1556, column: 22, scope: !730)
!732 = !DILocation(line: 1556, column: 13, scope: !730)
!733 = !DILocation(line: 1557, column: 26, scope: !734)
!734 = distinct !DILexicalBlock(scope: !730, file: !42, line: 1556, column: 50)
!735 = !DILocation(line: 1557, column: 38, scope: !734)
!736 = !DILocation(line: 1557, column: 21, scope: !734)
!737 = !DILocation(line: 1557, column: 11, scope: !734)
!738 = !DILocation(line: 1558, column: 17, scope: !739)
!739 = distinct !DILexicalBlock(scope: !734, file: !42, line: 1558, column: 11)
!740 = !DILocation(line: 1558, column: 24, scope: !739)
!741 = !DILocation(line: 0, scope: !710)
!742 = !DILocation(line: 1559, column: 12, scope: !743)
!743 = distinct !DILexicalBlock(scope: !739, file: !42, line: 1558, column: 32)
!744 = !DILocation(line: 1559, column: 11, scope: !743)
!745 = !DILocation(line: 1559, column: 16, scope: !743)
!746 = !DILocation(line: 1559, column: 19, scope: !743)
!747 = !DILocation(line: 1559, column: 4, scope: !743)
!748 = distinct !{!748, !747, !749, !193}
!749 = !DILocation(line: 1559, column: 40, scope: !743)
!750 = !DILocation(line: 1556, column: 45, scope: !730)
!751 = distinct !{!751, !727, !752, !193}
!752 = !DILocation(line: 1562, column: 3, scope: !728)
!753 = !DILocation(line: 1565, column: 10, scope: !754)
!754 = distinct !DILexicalBlock(scope: !675, file: !42, line: 1565, column: 10)
!755 = !DILocation(line: 1565, column: 20, scope: !754)
!756 = !DILocation(line: 1566, column: 19, scope: !757)
!757 = distinct !DILexicalBlock(scope: !754, file: !42, line: 1565, column: 34)
!758 = !DILocation(line: 1566, column: 18, scope: !757)
!759 = !DILocation(line: 1566, column: 16, scope: !757)
!760 = !DILocation(line: 1567, column: 7, scope: !761)
!761 = distinct !DILexicalBlock(scope: !757, file: !42, line: 1567, column: 7)
!762 = !DILocation(line: 1567, column: 18, scope: !761)
!763 = !DILocation(line: 1571, column: 7, scope: !757)
!764 = !DILocation(line: 1572, column: 15, scope: !765)
!765 = distinct !DILexicalBlock(scope: !757, file: !42, line: 1572, column: 7)
!766 = !DILocation(line: 1573, column: 3, scope: !757)
!767 = !DILocation(line: 0, scope: !757)
!768 = !DILocation(line: 1574, column: 10, scope: !769)
!769 = distinct !DILexicalBlock(scope: !757, file: !42, line: 1573, column: 6)
!770 = !DILocation(line: 1575, column: 10, scope: !769)
!771 = !DILocation(line: 1576, column: 10, scope: !769)
!772 = !DILocation(line: 1577, column: 12, scope: !769)
!773 = !DILocation(line: 1577, column: 11, scope: !769)
!774 = !DILocation(line: 1579, column: 14, scope: !775)
!775 = distinct !DILexicalBlock(scope: !769, file: !42, line: 1579, column: 11)
!776 = !DILocation(line: 1579, column: 28, scope: !775)
!777 = !DILocation(line: 1580, column: 20, scope: !778)
!778 = distinct !DILexicalBlock(scope: !775, file: !42, line: 1579, column: 36)
!779 = !DILocation(line: 1580, column: 4, scope: !778)
!780 = !DILocation(line: 1580, column: 38, scope: !778)
!781 = !DILocation(line: 1580, column: 37, scope: !778)
!782 = distinct !{!782, !779, !783, !193}
!783 = !DILocation(line: 1580, column: 40, scope: !778)
!784 = !DILocation(line: 1583, column: 21, scope: !757)
!785 = !DILocation(line: 1583, column: 3, scope: !769)
!786 = distinct !{!786, !766, !787, !193}
!787 = !DILocation(line: 1583, column: 32, scope: !757)
!788 = !DILocation(line: 1584, column: 13, scope: !757)
!789 = !DILocation(line: 1584, column: 7, scope: !757)
!790 = !DILocation(line: 1585, column: 6, scope: !757)
!791 = !DILocation(line: 1586, column: 17, scope: !675)
!792 = !DILocation(line: 1587, column: 6, scope: !675)
!793 = !DILocation(line: 1590, column: 17, scope: !671)
!794 = !DILocation(line: 1590, column: 16, scope: !671)
!795 = !DILocation(line: 1590, column: 9, scope: !671)
!796 = !DILocation(line: 1596, column: 28, scope: !797)
!797 = distinct !DILexicalBlock(scope: !798, file: !42, line: 1596, column: 5)
!798 = distinct !DILexicalBlock(scope: !552, file: !42, line: 1596, column: 5)
!799 = !DILocation(line: 1596, column: 39, scope: !797)
!800 = !DILocation(line: 1596, column: 5, scope: !798)
!801 = !DILocation(line: 1597, column: 16, scope: !802)
!802 = distinct !DILexicalBlock(scope: !797, file: !42, line: 1597, column: 13)
!803 = !DILocation(line: 1598, column: 19, scope: !802)
!804 = !DILocation(line: 1598, column: 22, scope: !802)
!805 = !DILocation(line: 1598, column: 26, scope: !802)
!806 = !DILocation(line: 1598, column: 13, scope: !802)
!807 = !DILocation(line: 1599, column: 21, scope: !808)
!808 = distinct !DILexicalBlock(scope: !802, file: !42, line: 1599, column: 18)
!809 = !DILocation(line: 1600, column: 19, scope: !808)
!810 = !DILocation(line: 1600, column: 22, scope: !808)
!811 = !DILocation(line: 1600, column: 26, scope: !808)
!812 = !DILocation(line: 1600, column: 13, scope: !808)
!813 = !DILocation(line: 1596, column: 54, scope: !797)
!814 = !DILocation(line: 1596, column: 59, scope: !797)
!815 = distinct !{!815, !800, !816, !193}
!816 = !DILocation(line: 1600, column: 28, scope: !798)
!817 = !DILocation(line: 1596, scope: !798)
!818 = !DILocation(line: 1595, column: 11, scope: !552)
!819 = !DILocation(line: 1621, column: 11, scope: !610)
!820 = !DILocation(line: 1622, column: 14, scope: !609)
!821 = !DILocation(line: 1622, column: 13, scope: !609)
!822 = !DILocalVariable(name: "c", arg: 1, scope: !823, file: !292, line: 302, type: !31)
!823 = distinct !DISubprogram(name: "rb_isdigit", scope: !292, file: !292, line: 302, type: !293, scopeLine: 303, flags: DIFlagArtificial | DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !824)
!824 = !{!822}
!825 = !DILocation(line: 0, scope: !823, inlinedAt: !826)
!826 = distinct !DILocation(line: 1623, column: 14, scope: !827)
!827 = distinct !DILexicalBlock(scope: !609, file: !42, line: 1623, column: 13)
!828 = !DILocation(line: 304, column: 21, scope: !823, inlinedAt: !826)
!829 = !DILocation(line: 1623, column: 13, scope: !827)
!830 = !DILocation(line: 1625, column: 14, scope: !831)
!831 = distinct !DILexicalBlock(scope: !609, file: !42, line: 1625, column: 13)
!832 = !DILocation(line: 1625, column: 13, scope: !831)
!833 = !DILocation(line: 1626, column: 22, scope: !834)
!834 = distinct !DILexicalBlock(scope: !835, file: !42, line: 1626, column: 13)
!835 = distinct !DILexicalBlock(scope: !836, file: !42, line: 1626, column: 13)
!836 = distinct !DILexicalBlock(scope: !831, file: !42, line: 1625, column: 18)
!837 = !DILocation(line: 1626, column: 13, scope: !835)
!838 = !DILocation(line: 1627, column: 19, scope: !834)
!839 = !DILocation(line: 1626, column: 35, scope: !834)
!840 = !DILocation(line: 1626, column: 34, scope: !834)
!841 = distinct !{!841, !837, !842, !193}
!842 = !DILocation(line: 1627, column: 19, scope: !835)
!843 = !DILocation(line: 1628, column: 25, scope: !844)
!844 = distinct !DILexicalBlock(scope: !836, file: !42, line: 1628, column: 17)
!845 = !DILocation(line: 0, scope: !609)
!846 = !DILocation(line: 1596, column: 13, scope: !798)
!847 = !DILocation(line: 1596, column: 18, scope: !798)
!848 = !DILocation(line: 1594, column: 8, scope: !552)
!849 = !DILocation(line: 1595, column: 7, scope: !552)
!850 = !DILocation(line: 1636, column: 25, scope: !607)
!851 = !DILocation(line: 1636, column: 9, scope: !608)
!852 = !DILocation(line: 1622, column: 11, scope: !609)
!853 = !DILocation(line: 1637, column: 1, scope: !606)
!854 = !DILocation(line: 1638, column: 15, scope: !606)
!855 = !DILocation(line: 1639, column: 20, scope: !856)
!856 = distinct !DILexicalBlock(scope: !606, file: !42, line: 1639, column: 17)
!857 = !DILocation(line: 1642, column: 19, scope: !858)
!858 = distinct !DILexicalBlock(scope: !606, file: !42, line: 1642, column: 17)
!859 = !DILocation(line: 1643, column: 20, scope: !860)
!860 = distinct !DILexicalBlock(scope: !858, file: !42, line: 1642, column: 27)
!861 = !DILocation(line: 1644, column: 31, scope: !862)
!862 = distinct !DILexicalBlock(scope: !863, file: !42, line: 1644, column: 17)
!863 = distinct !DILexicalBlock(scope: !860, file: !42, line: 1644, column: 17)
!864 = !DILocation(line: 1644, column: 17, scope: !863)
!865 = !DILocation(line: 1645, column: 27, scope: !866)
!866 = distinct !DILexicalBlock(scope: !862, file: !42, line: 1645, column: 25)
!867 = !DILocation(line: 1645, column: 30, scope: !866)
!868 = !DILocation(line: 1644, column: 38, scope: !862)
!869 = distinct !{!869, !864, !870, !193}
!870 = !DILocation(line: 1648, column: 30, scope: !863)
!871 = !DILocation(line: 1649, column: 23, scope: !872)
!872 = distinct !DILexicalBlock(scope: !860, file: !42, line: 1649, column: 21)
!873 = !DILocation(line: 1649, column: 26, scope: !872)
!874 = !DILocation(line: 1650, column: 27, scope: !872)
!875 = !DILocation(line: 1650, column: 30, scope: !872)
!876 = !DILocation(line: 1650, column: 21, scope: !872)
!877 = !DILocation(line: 1651, column: 29, scope: !878)
!878 = distinct !DILexicalBlock(scope: !872, file: !42, line: 1651, column: 26)
!879 = !DILocation(line: 1652, column: 27, scope: !878)
!880 = !DILocation(line: 1652, column: 30, scope: !878)
!881 = !DILocation(line: 1652, column: 21, scope: !878)
!882 = !DILocation(line: 0, scope: !606)
!883 = !DILocation(line: 1636, column: 43, scope: !607)
!884 = !DILocation(line: 1636, column: 42, scope: !607)
!885 = !DILocation(line: 1636, column: 9, scope: !607)
!886 = distinct !{!886, !851, !887, !193}
!887 = !DILocation(line: 1655, column: 9, scope: !608)
!888 = !DILocation(line: 1504, column: 21, scope: !552)
!889 = !DILocation(line: 1657, column: 1, scope: !552)
!890 = !DILocation(line: 1659, column: 18, scope: !891)
!891 = distinct !DILexicalBlock(scope: !552, file: !42, line: 1659, column: 9)
!892 = !DILocation(line: 1660, column: 14, scope: !893)
!893 = distinct !DILexicalBlock(scope: !894, file: !42, line: 1660, column: 13)
!894 = distinct !DILexicalBlock(scope: !891, file: !42, line: 1659, column: 31)
!895 = !DILocation(line: 1660, column: 17, scope: !893)
!896 = !DILocation(line: 1665, column: 22, scope: !894)
!897 = !DILocation(line: 1665, column: 21, scope: !894)
!898 = !DILocation(line: 1665, column: 9, scope: !894)
!899 = !DILocation(line: 1667, column: 13, scope: !900)
!900 = distinct !DILexicalBlock(scope: !894, file: !42, line: 1665, column: 27)
!901 = !DILocation(line: 0, scope: !894)
!902 = !DILocation(line: 1669, column: 18, scope: !900)
!903 = !DILocation(line: 1669, column: 17, scope: !900)
!904 = !DILocation(line: 1670, column: 9, scope: !900)
!905 = !DILocation(line: 1671, column: 22, scope: !906)
!906 = distinct !DILexicalBlock(scope: !894, file: !42, line: 1671, column: 13)
!907 = !DILocation(line: 1672, column: 22, scope: !908)
!908 = distinct !DILexicalBlock(scope: !906, file: !42, line: 1671, column: 35)
!909 = !DILocation(line: 1672, column: 13, scope: !908)
!910 = !DILocation(line: 1673, column: 22, scope: !908)
!911 = !DILocation(line: 1673, column: 21, scope: !908)
!912 = distinct !{!912, !909, !913, !193}
!913 = !DILocation(line: 1673, column: 24, scope: !908)
!914 = !DILocation(line: 1674, column: 25, scope: !915)
!915 = distinct !DILexicalBlock(scope: !908, file: !42, line: 1674, column: 17)
!916 = !DILocation(line: 1675, column: 23, scope: !917)
!917 = distinct !DILexicalBlock(scope: !915, file: !42, line: 1674, column: 38)
!918 = !DILocation(line: 1677, column: 30, scope: !917)
!919 = !DILocation(line: 1677, column: 29, scope: !917)
!920 = !DILocation(line: 1677, column: 42, scope: !917)
!921 = !DILocation(line: 1677, column: 17, scope: !917)
!922 = !DILocation(line: 1678, column: 27, scope: !917)
!923 = !DILocation(line: 1678, column: 30, scope: !917)
!924 = !DILocation(line: 1678, column: 34, scope: !917)
!925 = distinct !{!925, !921, !926, !193}
!926 = !DILocation(line: 1678, column: 36, scope: !917)
!927 = !DILocation(line: 0, scope: !917)
!928 = !DILocation(line: 1679, column: 23, scope: !929)
!929 = distinct !DILexicalBlock(scope: !917, file: !42, line: 1679, column: 21)
!930 = !DILocation(line: 1679, column: 28, scope: !929)
!931 = !DILocation(line: 1686, column: 21, scope: !932)
!932 = distinct !DILexicalBlock(scope: !917, file: !42, line: 1686, column: 21)
!933 = !DILocation(line: 1695, column: 10, scope: !616)
!934 = !DILocation(line: 1695, column: 9, scope: !616)
!935 = !DILocation(line: 1696, column: 14, scope: !614)
!936 = !DILocation(line: 1696, column: 17, scope: !614)
!937 = !DILocation(line: 1730, column: 12, scope: !552)
!938 = !DILocation(line: 1737, column: 10, scope: !939)
!939 = distinct !DILexicalBlock(scope: !552, file: !42, line: 1737, column: 9)
!940 = !DILocation(line: 1737, column: 9, scope: !939)
!941 = !DILocation(line: 1739, column: 9, scope: !552)
!942 = !DILocation(line: 1740, column: 16, scope: !552)
!943 = !DILocation(line: 1741, column: 11, scope: !944)
!944 = distinct !DILexicalBlock(scope: !552, file: !42, line: 1741, column: 9)
!945 = !DILocation(line: 1746, column: 27, scope: !946)
!946 = distinct !DILexicalBlock(scope: !944, file: !42, line: 1741, column: 16)
!947 = !DILocation(line: 1746, column: 20, scope: !946)
!948 = !{!949, !949, i64 0}
!949 = !{!"double", !177, i64 0}
!950 = !DILocation(line: 1746, column: 45, scope: !946)
!951 = !DILocation(line: 1746, column: 43, scope: !946)
!952 = !DILocation(line: 1749, column: 12, scope: !953)
!953 = distinct !DILexicalBlock(scope: !552, file: !42, line: 1749, column: 9)
!954 = !DILocation(line: 1752, column: 9, scope: !953)
!955 = !DILocation(line: 1752, column: 12, scope: !953)
!956 = !DILocation(line: 1752, column: 23, scope: !953)
!957 = !DILocation(line: 1756, column: 14, scope: !958)
!958 = distinct !DILexicalBlock(scope: !959, file: !42, line: 1756, column: 13)
!959 = distinct !DILexicalBlock(scope: !953, file: !42, line: 1755, column: 7)
!960 = !DILocation(line: 1756, column: 13, scope: !958)
!961 = !DILocation(line: 1758, column: 15, scope: !962)
!962 = distinct !DILexicalBlock(scope: !959, file: !42, line: 1758, column: 13)
!963 = !DILocation(line: 1759, column: 19, scope: !964)
!964 = distinct !DILexicalBlock(scope: !965, file: !42, line: 1759, column: 17)
!965 = distinct !DILexicalBlock(scope: !962, file: !42, line: 1758, column: 20)
!966 = !DILocation(line: 1770, column: 28, scope: !967)
!967 = distinct !DILexicalBlock(scope: !964, file: !42, line: 1759, column: 32)
!968 = !DILocation(line: 1771, column: 17, scope: !967)
!969 = !DILocation(line: 1775, column: 31, scope: !970)
!970 = distinct !DILexicalBlock(scope: !965, file: !42, line: 1775, column: 17)
!971 = !DILocation(line: 1775, column: 19, scope: !970)
!972 = !DILocation(line: 1774, column: 25, scope: !965)
!973 = !DILocation(line: 1786, column: 19, scope: !974)
!974 = distinct !DILexicalBlock(scope: !970, file: !42, line: 1775, column: 36)
!975 = !DILocation(line: 1787, column: 29, scope: !974)
!976 = !DILocation(line: 1787, column: 26, scope: !974)
!977 = !DILocation(line: 1800, column: 28, scope: !974)
!978 = !DILocation(line: 1802, column: 17, scope: !974)
!979 = !DILocation(line: 1806, column: 20, scope: !980)
!980 = distinct !DILexicalBlock(scope: !962, file: !42, line: 1806, column: 18)
!981 = !DILocation(line: 1814, column: 24, scope: !982)
!982 = distinct !DILexicalBlock(scope: !980, file: !42, line: 1806, column: 34)
!983 = !DILocation(line: 1815, column: 13, scope: !982)
!984 = !DILocation(line: 1819, column: 14, scope: !552)
!985 = !DILocation(line: 1819, column: 8, scope: !552)
!986 = !DILocation(line: 1843, column: 12, scope: !623)
!987 = !DILocation(line: 1844, column: 21, scope: !988)
!988 = distinct !DILexicalBlock(scope: !622, file: !42, line: 1844, column: 13)
!989 = !DILocation(line: 1844, column: 27, scope: !988)
!990 = !DILocation(line: 1845, column: 25, scope: !988)
!991 = !DILocation(line: 1845, column: 22, scope: !988)
!992 = !DILocation(line: 1845, column: 13, scope: !988)
!993 = !DILocation(line: 1846, column: 16, scope: !621)
!994 = !DILocation(line: 1847, column: 20, scope: !619)
!995 = !DILocation(line: 1848, column: 1, scope: !618)
!996 = !DILocation(line: 1850, column: 17, scope: !618)
!997 = !DILocation(line: 1850, column: 23, scope: !618)
!998 = !DILocation(line: 1878, column: 21, scope: !999)
!999 = distinct !DILexicalBlock(scope: !618, file: !42, line: 1878, column: 21)
!1000 = !DILocation(line: 1883, column: 28, scope: !1001)
!1001 = distinct !DILexicalBlock(scope: !1002, file: !42, line: 1883, column: 13)
!1002 = distinct !DILexicalBlock(scope: !620, file: !42, line: 1883, column: 13)
!1003 = !DILocation(line: 1883, column: 13, scope: !1002)
!1004 = !DILocation(line: 1882, column: 16, scope: !620)
!1005 = !DILocation(line: 1884, column: 24, scope: !1006)
!1006 = distinct !DILexicalBlock(scope: !1001, file: !42, line: 1884, column: 21)
!1007 = !DILocation(line: 1885, column: 33, scope: !1006)
!1008 = !DILocation(line: 1885, column: 30, scope: !1006)
!1009 = !DILocation(line: 1885, column: 21, scope: !1006)
!1010 = !DILocation(line: 0, scope: !622)
!1011 = !DILocation(line: 1883, column: 34, scope: !1001)
!1012 = !DILocation(line: 1883, column: 41, scope: !1001)
!1013 = distinct !{!1013, !1003, !1014, !193}
!1014 = !DILocation(line: 1885, column: 42, scope: !1002)
!1015 = !DILocation(line: 1888, column: 25, scope: !620)
!1016 = !DILocation(line: 1887, column: 23, scope: !620)
!1017 = !DILocation(line: 1883, scope: !1002)
!1018 = !DILocation(line: 1888, column: 22, scope: !620)
!1019 = !DILocation(line: 1889, column: 22, scope: !1020)
!1020 = distinct !DILexicalBlock(scope: !620, file: !42, line: 1889, column: 17)
!1021 = !DILocation(line: 1889, column: 32, scope: !1020)
!1022 = !DILocation(line: 1890, column: 21, scope: !1020)
!1023 = !DILocation(line: 1892, column: 19, scope: !1024)
!1024 = distinct !DILexicalBlock(scope: !620, file: !42, line: 1892, column: 17)
!1025 = !DILocation(line: 1899, column: 27, scope: !1024)
!1026 = !DILocation(line: 1902, column: 17, scope: !630)
!1027 = !DILocation(line: 1903, column: 14, scope: !629)
!1028 = !DILocation(line: 1904, column: 21, scope: !1029)
!1029 = distinct !DILexicalBlock(scope: !629, file: !42, line: 1904, column: 13)
!1030 = !DILocation(line: 1904, column: 27, scope: !1029)
!1031 = !DILocation(line: 1905, column: 25, scope: !1029)
!1032 = !DILocation(line: 1905, column: 22, scope: !1029)
!1033 = !DILocation(line: 1905, column: 13, scope: !1029)
!1034 = !DILocation(line: 1906, column: 16, scope: !628)
!1035 = !DILocation(line: 1907, column: 20, scope: !1036)
!1036 = distinct !DILexicalBlock(scope: !627, file: !42, line: 1907, column: 17)
!1037 = !DILocation(line: 1910, column: 20, scope: !1038)
!1038 = distinct !DILexicalBlock(scope: !627, file: !42, line: 1910, column: 17)
!1039 = !DILocation(line: 1912, column: 28, scope: !1040)
!1040 = distinct !DILexicalBlock(scope: !1041, file: !42, line: 1912, column: 13)
!1041 = distinct !DILexicalBlock(scope: !627, file: !42, line: 1912, column: 13)
!1042 = !DILocation(line: 1912, column: 13, scope: !1041)
!1043 = !DILocation(line: 1913, column: 24, scope: !1044)
!1044 = distinct !DILexicalBlock(scope: !1040, file: !42, line: 1913, column: 21)
!1045 = !DILocation(line: 1914, column: 33, scope: !1044)
!1046 = !DILocation(line: 1914, column: 30, scope: !1044)
!1047 = !DILocation(line: 1914, column: 21, scope: !1044)
!1048 = !DILocation(line: 0, scope: !629)
!1049 = !DILocation(line: 1912, column: 34, scope: !1040)
!1050 = !DILocation(line: 1912, column: 41, scope: !1040)
!1051 = distinct !{!1051, !1042, !1052, !193}
!1052 = !DILocation(line: 1914, column: 43, scope: !1041)
!1053 = !DILocation(line: 1915, column: 23, scope: !1054)
!1054 = distinct !DILexicalBlock(scope: !627, file: !42, line: 1915, column: 17)
!1055 = !DILocation(line: 1915, column: 43, scope: !1054)
!1056 = !DILocation(line: 1916, column: 21, scope: !1054)
!1057 = !DILocation(line: 1915, column: 39, scope: !1054)
!1058 = !DILocation(line: 1916, column: 36, scope: !1054)
!1059 = !DILocation(line: 1918, column: 23, scope: !1060)
!1060 = distinct !DILexicalBlock(scope: !1061, file: !42, line: 1918, column: 21)
!1061 = distinct !DILexicalBlock(scope: !1054, file: !42, line: 1916, column: 41)
!1062 = !DILocation(line: 1920, column: 27, scope: !1063)
!1063 = distinct !DILexicalBlock(scope: !1064, file: !42, line: 1920, column: 25)
!1064 = distinct !DILexicalBlock(scope: !1060, file: !42, line: 1918, column: 30)
!1065 = !DILocation(line: 1923, column: 54, scope: !1063)
!1066 = !DILocation(line: 1923, column: 49, scope: !1063)
!1067 = !DILocation(line: 1923, column: 35, scope: !1063)
!1068 = !DILocation(line: 1926, column: 45, scope: !1060)
!1069 = !DILocation(line: 1926, column: 31, scope: !1060)
!1070 = !DILocation(line: 1939, column: 22, scope: !626)
!1071 = !DILocation(line: 1939, column: 21, scope: !626)
!1072 = !DILocation(line: 1940, column: 1, scope: !625)
!1073 = !DILocation(line: 1943, column: 21, scope: !625)
!1074 = !DILocation(line: 1943, column: 27, scope: !625)
!1075 = !DILocation(line: 1945, column: 25, scope: !1076)
!1076 = distinct !DILexicalBlock(scope: !625, file: !42, line: 1945, column: 25)
!1077 = !DILocalVariable(name: "s", arg: 1, scope: !1078, file: !42, line: 620, type: !38)
!1078 = distinct !DISubprogram(name: "s2b", scope: !42, file: !42, line: 620, type: !1079, scopeLine: 621, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !1081)
!1079 = !DISubroutineType(types: !1080)
!1080 = !{!40, !38, !31, !31, !7}
!1081 = !{!1077, !1082, !1083, !1084, !1085, !1086, !1087, !1088, !1089}
!1082 = !DILocalVariable(name: "nd0", arg: 2, scope: !1078, file: !42, line: 620, type: !31)
!1083 = !DILocalVariable(name: "nd", arg: 3, scope: !1078, file: !42, line: 620, type: !31)
!1084 = !DILocalVariable(name: "y9", arg: 4, scope: !1078, file: !42, line: 620, type: !7)
!1085 = !DILocalVariable(name: "b", scope: !1078, file: !42, line: 622, type: !40)
!1086 = !DILocalVariable(name: "i", scope: !1078, file: !42, line: 623, type: !31)
!1087 = !DILocalVariable(name: "k", scope: !1078, file: !42, line: 623, type: !31)
!1088 = !DILocalVariable(name: "x", scope: !1078, file: !42, line: 624, type: !31)
!1089 = !DILocalVariable(name: "y", scope: !1078, file: !42, line: 624, type: !31)
!1090 = !DILocation(line: 0, scope: !1078, inlinedAt: !1091)
!1091 = distinct !DILocation(line: 1964, column: 11, scope: !552)
!1092 = !DILocation(line: 626, column: 13, scope: !1078, inlinedAt: !1091)
!1093 = !DILocation(line: 626, column: 18, scope: !1078, inlinedAt: !1091)
!1094 = !DILocation(line: 627, column: 26, scope: !1095, inlinedAt: !1091)
!1095 = distinct !DILexicalBlock(scope: !1096, file: !42, line: 627, column: 5)
!1096 = distinct !DILexicalBlock(scope: !1078, file: !42, line: 627, column: 5)
!1097 = !DILocation(line: 627, column: 5, scope: !1096, inlinedAt: !1091)
!1098 = !DILocation(line: 627, column: 33, scope: !1095, inlinedAt: !1091)
!1099 = !DILocation(line: 627, column: 41, scope: !1095, inlinedAt: !1091)
!1100 = distinct !{!1100, !1097, !1101, !193}
!1101 = !DILocation(line: 627, column: 45, scope: !1096, inlinedAt: !1091)
!1102 = !DILocation(line: 627, scope: !1096, inlinedAt: !1091)
!1103 = !DILocalVariable(name: "k", arg: 1, scope: !1104, file: !42, line: 538, type: !31)
!1104 = distinct !DISubprogram(name: "Balloc", scope: !42, file: !42, line: 538, type: !1105, scopeLine: 539, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !1107)
!1105 = !DISubroutineType(types: !1106)
!1106 = !{!40, !31}
!1107 = !{!1103, !1108, !1109}
!1108 = !DILocalVariable(name: "x", scope: !1104, file: !42, line: 540, type: !31)
!1109 = !DILocalVariable(name: "rv", scope: !1104, file: !42, line: 541, type: !40)
!1110 = !DILocation(line: 0, scope: !1104, inlinedAt: !1111)
!1111 = distinct !DILocation(line: 629, column: 9, scope: !1078, inlinedAt: !1091)
!1112 = !DILocation(line: 543, column: 11, scope: !1104, inlinedAt: !1111)
!1113 = !DILocation(line: 544, column: 46, scope: !1104, inlinedAt: !1111)
!1114 = !DILocation(line: 544, column: 44, scope: !1104, inlinedAt: !1111)
!1115 = !DILocation(line: 544, column: 49, scope: !1104, inlinedAt: !1111)
!1116 = !DILocation(line: 544, column: 42, scope: !1104, inlinedAt: !1111)
!1117 = !DILocation(line: 544, column: 20, scope: !1104, inlinedAt: !1111)
!1118 = !DILocation(line: 545, column: 10, scope: !1119, inlinedAt: !1111)
!1119 = distinct !DILexicalBlock(scope: !1104, file: !42, line: 545, column: 9)
!1120 = !DILocation(line: 545, column: 9, scope: !1119, inlinedAt: !1111)
!1121 = !DILocation(line: 546, column: 9, scope: !1104, inlinedAt: !1111)
!1122 = !DILocation(line: 546, column: 11, scope: !1104, inlinedAt: !1111)
!1123 = !{!1124, !203, i64 8}
!1124 = !{!"Bigint", !1125, i64 0, !203, i64 8, !203, i64 12, !203, i64 16, !203, i64 20, !177, i64 24}
!1125 = !{!"p1 _ZTS6Bigint", !359, i64 0}
!1126 = !DILocation(line: 547, column: 9, scope: !1104, inlinedAt: !1111)
!1127 = !DILocation(line: 547, column: 16, scope: !1104, inlinedAt: !1111)
!1128 = !{!1124, !203, i64 12}
!1129 = !DILocation(line: 548, column: 9, scope: !1104, inlinedAt: !1111)
!1130 = !DILocation(line: 631, column: 8, scope: !1078, inlinedAt: !1091)
!1131 = !DILocation(line: 631, column: 13, scope: !1078, inlinedAt: !1091)
!1132 = !DILocation(line: 548, column: 14, scope: !1104, inlinedAt: !1111)
!1133 = !DILocation(line: 641, column: 11, scope: !1134, inlinedAt: !1091)
!1134 = distinct !DILexicalBlock(scope: !1078, file: !42, line: 641, column: 9)
!1135 = !DILocation(line: 642, column: 11, scope: !1136, inlinedAt: !1091)
!1136 = distinct !DILexicalBlock(scope: !1134, file: !42, line: 641, column: 18)
!1137 = !DILocation(line: 643, column: 9, scope: !1136, inlinedAt: !1091)
!1138 = !DILocation(line: 0, scope: !1136, inlinedAt: !1091)
!1139 = !DILocation(line: 644, column: 32, scope: !1140, inlinedAt: !1091)
!1140 = distinct !DILexicalBlock(scope: !1136, file: !42, line: 643, column: 12)
!1141 = !DILocation(line: 644, column: 37, scope: !1140, inlinedAt: !1091)
!1142 = !DILocation(line: 644, column: 17, scope: !1140, inlinedAt: !1091)
!1143 = !DILocation(line: 645, column: 18, scope: !1144, inlinedAt: !1091)
!1144 = distinct !DILexicalBlock(scope: !1140, file: !42, line: 645, column: 17)
!1145 = !DILocation(line: 645, column: 17, scope: !1144, inlinedAt: !1091)
!1146 = !DILocation(line: 644, column: 34, scope: !1140, inlinedAt: !1091)
!1147 = !DILocation(line: 646, column: 18, scope: !1136, inlinedAt: !1091)
!1148 = !DILocation(line: 646, column: 22, scope: !1136, inlinedAt: !1091)
!1149 = !DILocation(line: 646, column: 9, scope: !1140, inlinedAt: !1091)
!1150 = distinct !{!1150, !1137, !1151, !193}
!1151 = !DILocation(line: 646, column: 27, scope: !1136, inlinedAt: !1091)
!1152 = !DILocation(line: 647, column: 10, scope: !1136, inlinedAt: !1091)
!1153 = !DILocation(line: 648, column: 5, scope: !1136, inlinedAt: !1091)
!1154 = !DILocation(line: 650, column: 11, scope: !1134, inlinedAt: !1091)
!1155 = !DILocation(line: 0, scope: !1134, inlinedAt: !1091)
!1156 = !DILocation(line: 651, column: 14, scope: !1157, inlinedAt: !1091)
!1157 = distinct !DILexicalBlock(scope: !1158, file: !42, line: 651, column: 5)
!1158 = distinct !DILexicalBlock(scope: !1078, file: !42, line: 651, column: 5)
!1159 = !DILocation(line: 651, column: 5, scope: !1158, inlinedAt: !1091)
!1160 = !DILocation(line: 652, column: 28, scope: !1161, inlinedAt: !1091)
!1161 = distinct !DILexicalBlock(scope: !1157, file: !42, line: 651, column: 25)
!1162 = !DILocation(line: 652, column: 33, scope: !1161, inlinedAt: !1091)
!1163 = !DILocation(line: 652, column: 13, scope: !1161, inlinedAt: !1091)
!1164 = !DILocation(line: 653, column: 14, scope: !1165, inlinedAt: !1091)
!1165 = distinct !DILexicalBlock(scope: !1161, file: !42, line: 653, column: 13)
!1166 = !DILocation(line: 653, column: 13, scope: !1165, inlinedAt: !1091)
!1167 = !DILocation(line: 652, column: 30, scope: !1161, inlinedAt: !1091)
!1168 = !DILocation(line: 651, column: 21, scope: !1157, inlinedAt: !1091)
!1169 = distinct !{!1169, !1159, !1170, !193}
!1170 = !DILocation(line: 654, column: 5, scope: !1158, inlinedAt: !1091)
!1171 = !DILocation(line: 1968, column: 26, scope: !637)
!1172 = !DILocation(line: 543, column: 11, scope: !1104, inlinedAt: !1173)
!1173 = distinct !DILocation(line: 1968, column: 14, scope: !637)
!1174 = !DILocation(line: 544, column: 46, scope: !1104, inlinedAt: !1173)
!1175 = !DILocation(line: 544, column: 44, scope: !1104, inlinedAt: !1173)
!1176 = !DILocation(line: 544, column: 49, scope: !1104, inlinedAt: !1173)
!1177 = !DILocation(line: 544, column: 42, scope: !1104, inlinedAt: !1173)
!1178 = !DILocation(line: 544, column: 20, scope: !1104, inlinedAt: !1173)
!1179 = !DILocation(line: 545, column: 10, scope: !1119, inlinedAt: !1173)
!1180 = !DILocation(line: 545, column: 9, scope: !1119, inlinedAt: !1173)
!1181 = !DILocation(line: 546, column: 9, scope: !1104, inlinedAt: !1173)
!1182 = !DILocation(line: 546, column: 11, scope: !1104, inlinedAt: !1173)
!1183 = !DILocation(line: 547, column: 9, scope: !1104, inlinedAt: !1173)
!1184 = !DILocation(line: 547, column: 16, scope: !1104, inlinedAt: !1173)
!1185 = !DILocation(line: 548, column: 9, scope: !1104, inlinedAt: !1173)
!1186 = !DILocation(line: 548, column: 14, scope: !1104, inlinedAt: !1173)
!1187 = !DILocation(line: 1970, column: 9, scope: !637)
!1188 = !{!1124, !203, i64 20}
!1189 = !DILocation(line: 0, scope: !438, inlinedAt: !1190)
!1190 = distinct !DILocation(line: 1970, column: 9, scope: !637)
!1191 = !DILocation(line: 713, column: 9, scope: !448, inlinedAt: !1190)
!1192 = !DILocation(line: 714, column: 16, scope: !450, inlinedAt: !1190)
!1193 = !DILocation(line: 714, column: 9, scope: !450, inlinedAt: !1190)
!1194 = !DILocation(line: 1971, column: 14, scope: !637)
!1195 = !DILocation(line: 1972, column: 14, scope: !1196)
!1196 = distinct !DILexicalBlock(scope: !637, file: !42, line: 1972, column: 13)
!1197 = !DILocation(line: 1972, column: 13, scope: !1196)
!1198 = !DILocalVariable(name: "i", arg: 1, scope: !1199, file: !42, line: 731, type: !31)
!1199 = distinct !DISubprogram(name: "i2b", scope: !42, file: !42, line: 731, type: !1105, scopeLine: 732, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !1200)
!1200 = !{!1198, !1201}
!1201 = !DILocalVariable(name: "b", scope: !1199, file: !42, line: 733, type: !40)
!1202 = !DILocation(line: 0, scope: !1199, inlinedAt: !1203)
!1203 = distinct !DILocation(line: 1973, column: 14, scope: !637)
!1204 = !DILocation(line: 0, scope: !1104, inlinedAt: !1205)
!1205 = distinct !DILocation(line: 735, column: 9, scope: !1199, inlinedAt: !1203)
!1206 = !DILocation(line: 544, column: 20, scope: !1104, inlinedAt: !1205)
!1207 = !DILocation(line: 545, column: 10, scope: !1119, inlinedAt: !1205)
!1208 = !DILocation(line: 545, column: 9, scope: !1119, inlinedAt: !1205)
!1209 = !DILocation(line: 546, column: 9, scope: !1104, inlinedAt: !1205)
!1210 = !DILocation(line: 737, column: 8, scope: !1199, inlinedAt: !1203)
!1211 = !DILocation(line: 737, column: 13, scope: !1199, inlinedAt: !1203)
!1212 = !DILocation(line: 546, column: 11, scope: !1104, inlinedAt: !1205)
!1213 = !DILocation(line: 1984, column: 13, scope: !1214)
!1214 = distinct !DILexicalBlock(scope: !637, file: !42, line: 1984, column: 13)
!1215 = !DILocation(line: 1984, column: 17, scope: !1214)
!1216 = !DILocation(line: 1994, column: 17, scope: !637)
!1217 = !DILocation(line: 1995, column: 17, scope: !637)
!1218 = !DILocation(line: 1995, column: 15, scope: !637)
!1219 = !DILocation(line: 1995, column: 24, scope: !637)
!1220 = !DILocation(line: 1996, column: 15, scope: !1221)
!1221 = distinct !DILexicalBlock(scope: !637, file: !42, line: 1996, column: 13)
!1222 = !DILocation(line: 2016, column: 13, scope: !637)
!1223 = !DILocation(line: 2017, column: 13, scope: !637)
!1224 = !DILocation(line: 2019, column: 13, scope: !637)
!1225 = !DILocation(line: 2021, column: 13, scope: !637)
!1226 = !DILocation(line: 2022, column: 15, scope: !1227)
!1227 = distinct !DILexicalBlock(scope: !637, file: !42, line: 2022, column: 13)
!1228 = !DILocation(line: 2024, column: 15, scope: !1229)
!1229 = distinct !DILexicalBlock(scope: !637, file: !42, line: 2024, column: 13)
!1230 = !DILocation(line: 2029, column: 17, scope: !1231)
!1231 = distinct !DILexicalBlock(scope: !637, file: !42, line: 2029, column: 13)
!1232 = !DILocation(line: 2030, column: 18, scope: !1233)
!1233 = distinct !DILexicalBlock(scope: !1231, file: !42, line: 2029, column: 22)
!1234 = !DILocation(line: 2031, column: 18, scope: !1235)
!1235 = distinct !DILexicalBlock(scope: !1233, file: !42, line: 2031, column: 17)
!1236 = !DILocation(line: 2031, column: 17, scope: !1235)
!1237 = !DILocation(line: 2032, column: 19, scope: !1233)
!1238 = !DILocalVariable(name: "vp", arg: 1, scope: !1239, file: !42, line: 553, type: !1242)
!1239 = distinct !DISubprogram(name: "Bclear", scope: !42, file: !42, line: 553, type: !1240, scopeLine: 554, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !1243)
!1240 = !DISubroutineType(types: !1241)
!1241 = !{null, !1242}
!1242 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !40, size: 64)
!1243 = !{!1238, !1244}
!1244 = !DILocalVariable(name: "v", scope: !1239, file: !42, line: 555, type: !40)
!1245 = !DILocation(line: 0, scope: !1239, inlinedAt: !1246)
!1246 = distinct !DILocation(line: 2033, column: 13, scope: !1233)
!1247 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !1246)
!1248 = distinct !DILexicalBlock(scope: !1239, file: !42, line: 557, column: 9)
!1249 = !DILocation(line: 2035, column: 18, scope: !1250)
!1250 = distinct !DILexicalBlock(scope: !1233, file: !42, line: 2035, column: 17)
!1251 = !DILocation(line: 2035, column: 17, scope: !1250)
!1252 = !DILocation(line: 0, scope: !637)
!1253 = !DILocation(line: 2037, column: 17, scope: !1254)
!1254 = distinct !DILexicalBlock(scope: !637, file: !42, line: 2037, column: 13)
!1255 = !DILocation(line: 2038, column: 18, scope: !1256)
!1256 = distinct !DILexicalBlock(scope: !1254, file: !42, line: 2037, column: 22)
!1257 = !DILocation(line: 2039, column: 18, scope: !1258)
!1258 = distinct !DILexicalBlock(scope: !1256, file: !42, line: 2039, column: 17)
!1259 = !DILocation(line: 2039, column: 17, scope: !1258)
!1260 = !DILocation(line: 2041, column: 17, scope: !1261)
!1261 = distinct !DILexicalBlock(scope: !637, file: !42, line: 2041, column: 13)
!1262 = !DILocation(line: 2042, column: 18, scope: !1263)
!1263 = distinct !DILexicalBlock(scope: !1261, file: !42, line: 2041, column: 22)
!1264 = !DILocation(line: 2043, column: 18, scope: !1265)
!1265 = distinct !DILexicalBlock(scope: !1263, file: !42, line: 2043, column: 17)
!1266 = !DILocation(line: 2043, column: 17, scope: !1265)
!1267 = !DILocation(line: 2045, column: 17, scope: !1268)
!1268 = distinct !DILexicalBlock(scope: !637, file: !42, line: 2045, column: 13)
!1269 = !DILocation(line: 2046, column: 18, scope: !1270)
!1270 = distinct !DILexicalBlock(scope: !1268, file: !42, line: 2045, column: 22)
!1271 = !DILocation(line: 2047, column: 18, scope: !1272)
!1272 = distinct !DILexicalBlock(scope: !1270, file: !42, line: 2047, column: 17)
!1273 = !DILocation(line: 2047, column: 17, scope: !1272)
!1274 = !DILocation(line: 2049, column: 17, scope: !1275)
!1275 = distinct !DILexicalBlock(scope: !637, file: !42, line: 2049, column: 13)
!1276 = !DILocation(line: 2050, column: 18, scope: !1277)
!1277 = distinct !DILexicalBlock(scope: !1275, file: !42, line: 2049, column: 22)
!1278 = !DILocation(line: 2051, column: 18, scope: !1279)
!1279 = distinct !DILexicalBlock(scope: !1277, file: !42, line: 2051, column: 17)
!1280 = !DILocation(line: 2051, column: 17, scope: !1279)
!1281 = !DILocation(line: 2053, column: 17, scope: !637)
!1282 = !DILocation(line: 2054, column: 14, scope: !1283)
!1283 = distinct !DILexicalBlock(scope: !637, file: !42, line: 2054, column: 13)
!1284 = !DILocation(line: 2054, column: 13, scope: !1283)
!1285 = !DILocation(line: 2055, column: 24, scope: !637)
!1286 = !{!1124, !203, i64 16}
!1287 = !DILocation(line: 2056, column: 21, scope: !637)
!1288 = !DILocalVariable(name: "a", arg: 1, scope: !1289, file: !42, line: 967, type: !40)
!1289 = distinct !DISubprogram(name: "cmp", scope: !42, file: !42, line: 967, type: !1290, scopeLine: 968, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !1292)
!1290 = !DISubroutineType(types: !1291)
!1291 = !{!31, !40, !40}
!1292 = !{!1288, !1293, !1294, !1296, !1297, !1298, !1299, !1300}
!1293 = !DILocalVariable(name: "b", arg: 2, scope: !1289, file: !42, line: 967, type: !40)
!1294 = !DILocalVariable(name: "xa", scope: !1289, file: !42, line: 969, type: !1295)
!1295 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !7, size: 64)
!1296 = !DILocalVariable(name: "xa0", scope: !1289, file: !42, line: 969, type: !1295)
!1297 = !DILocalVariable(name: "xb", scope: !1289, file: !42, line: 969, type: !1295)
!1298 = !DILocalVariable(name: "xb0", scope: !1289, file: !42, line: 969, type: !1295)
!1299 = !DILocalVariable(name: "i", scope: !1289, file: !42, line: 970, type: !31)
!1300 = !DILocalVariable(name: "j", scope: !1289, file: !42, line: 970, type: !31)
!1301 = !DILocation(line: 0, scope: !1289, inlinedAt: !1302)
!1302 = distinct !DILocation(line: 2057, column: 13, scope: !637)
!1303 = !DILocation(line: 972, column: 12, scope: !1289, inlinedAt: !1302)
!1304 = !DILocation(line: 973, column: 12, scope: !1289, inlinedAt: !1302)
!1305 = !DILocation(line: 980, column: 11, scope: !1306, inlinedAt: !1302)
!1306 = distinct !DILexicalBlock(scope: !1289, file: !42, line: 980, column: 9)
!1307 = !DILocation(line: 982, column: 14, scope: !1289, inlinedAt: !1302)
!1308 = !DILocation(line: 983, column: 14, scope: !1289, inlinedAt: !1302)
!1309 = !DILocation(line: 984, column: 14, scope: !1289, inlinedAt: !1302)
!1310 = !DILocation(line: 985, column: 14, scope: !1289, inlinedAt: !1302)
!1311 = !DILocation(line: 986, column: 5, scope: !1289, inlinedAt: !1302)
!1312 = !DILocation(line: 987, column: 14, scope: !1313, inlinedAt: !1302)
!1313 = distinct !DILexicalBlock(scope: !1314, file: !42, line: 987, column: 13)
!1314 = distinct !DILexicalBlock(scope: !1315, file: !42, line: 986, column: 14)
!1315 = distinct !DILexicalBlock(scope: !1316, file: !42, line: 986, column: 5)
!1316 = distinct !DILexicalBlock(scope: !1289, file: !42, line: 986, column: 5)
!1317 = !DILocation(line: 987, column: 13, scope: !1313, inlinedAt: !1302)
!1318 = !DILocation(line: 987, column: 23, scope: !1313, inlinedAt: !1302)
!1319 = !DILocation(line: 987, column: 22, scope: !1313, inlinedAt: !1302)
!1320 = !DILocation(line: 987, column: 19, scope: !1313, inlinedAt: !1302)
!1321 = !DILocation(line: 988, column: 24, scope: !1313, inlinedAt: !1302)
!1322 = !DILocation(line: 988, scope: !1313, inlinedAt: !1302)
!1323 = !DILocation(line: 989, column: 16, scope: !1324, inlinedAt: !1302)
!1324 = distinct !DILexicalBlock(scope: !1314, file: !42, line: 989, column: 13)
!1325 = !DILocation(line: 2150, column: 15, scope: !1326)
!1326 = distinct !DILexicalBlock(scope: !637, file: !42, line: 2150, column: 13)
!1327 = !DILocation(line: 1136, column: 14, scope: !1328, inlinedAt: !1342)
!1328 = distinct !DISubprogram(name: "b2d", scope: !42, file: !42, line: 1123, type: !1329, scopeLine: 1124, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !1331)
!1329 = !DISubroutineType(types: !1330)
!1330 = !{!34, !40, !157}
!1331 = !{!1332, !1333, !1334, !1335, !1336, !1337, !1338, !1339, !1340, !1341}
!1332 = !DILocalVariable(name: "a", arg: 1, scope: !1328, file: !42, line: 1123, type: !40)
!1333 = !DILocalVariable(name: "e", arg: 2, scope: !1328, file: !42, line: 1123, type: !157)
!1334 = !DILocalVariable(name: "xa", scope: !1328, file: !42, line: 1125, type: !1295)
!1335 = !DILocalVariable(name: "xa0", scope: !1328, file: !42, line: 1125, type: !1295)
!1336 = !DILocalVariable(name: "w", scope: !1328, file: !42, line: 1125, type: !7)
!1337 = !DILocalVariable(name: "y", scope: !1328, file: !42, line: 1125, type: !7)
!1338 = !DILocalVariable(name: "z", scope: !1328, file: !42, line: 1125, type: !7)
!1339 = !DILocalVariable(name: "k", scope: !1328, file: !42, line: 1126, type: !31)
!1340 = !DILocalVariable(name: "d", scope: !1328, file: !42, line: 1127, type: !586)
!1341 = !DILabel(scope: !1328, name: "ret_d", file: !42, line: 1176, column: 1)
!1342 = distinct !DILocation(line: 1331, column: 16, scope: !1343, inlinedAt: !1354)
!1343 = distinct !DISubprogram(name: "ratio", scope: !42, file: !42, line: 1326, type: !1344, scopeLine: 1327, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !1346)
!1344 = !DISubroutineType(types: !1345)
!1345 = !{!34, !40, !40}
!1346 = !{!1347, !1348, !1349, !1350, !1351, !1352, !1353}
!1347 = !DILocalVariable(name: "a", arg: 1, scope: !1343, file: !42, line: 1326, type: !40)
!1348 = !DILocalVariable(name: "b", arg: 2, scope: !1343, file: !42, line: 1326, type: !40)
!1349 = !DILocalVariable(name: "da", scope: !1343, file: !42, line: 1328, type: !586)
!1350 = !DILocalVariable(name: "db", scope: !1343, file: !42, line: 1328, type: !586)
!1351 = !DILocalVariable(name: "k", scope: !1343, file: !42, line: 1329, type: !31)
!1352 = !DILocalVariable(name: "ka", scope: !1343, file: !42, line: 1329, type: !31)
!1353 = !DILocalVariable(name: "kb", scope: !1343, file: !42, line: 1329, type: !31)
!1354 = distinct !DILocation(line: 2266, column: 21, scope: !1355)
!1355 = distinct !DILexicalBlock(scope: !637, file: !42, line: 2266, column: 13)
!1356 = !DILocation(line: 2154, column: 17, scope: !1357)
!1357 = distinct !DILexicalBlock(scope: !1358, file: !42, line: 2154, column: 17)
!1358 = distinct !DILexicalBlock(scope: !1326, file: !42, line: 2150, column: 20)
!1359 = !DILocation(line: 2154, column: 23, scope: !1357)
!1360 = !DILocation(line: 2154, column: 39, scope: !1357)
!1361 = !DILocation(line: 2154, column: 49, scope: !1357)
!1362 = !DILocation(line: 2157, column: 17, scope: !1357)
!1363 = !DILocation(line: 2169, column: 25, scope: !1364)
!1364 = distinct !DILexicalBlock(scope: !1358, file: !42, line: 2169, column: 17)
!1365 = !DILocation(line: 2169, column: 18, scope: !1364)
!1366 = !DILocation(line: 2169, column: 30, scope: !1364)
!1367 = !DILocation(line: 2176, column: 21, scope: !1358)
!1368 = !DILocation(line: 2177, column: 18, scope: !1369)
!1369 = distinct !DILexicalBlock(scope: !1358, file: !42, line: 2177, column: 17)
!1370 = !DILocation(line: 2177, column: 17, scope: !1369)
!1371 = !DILocation(line: 0, scope: !1289, inlinedAt: !1372)
!1372 = distinct !DILocation(line: 2178, column: 17, scope: !1373)
!1373 = distinct !DILexicalBlock(scope: !1358, file: !42, line: 2178, column: 17)
!1374 = !DILocation(line: 972, column: 12, scope: !1289, inlinedAt: !1372)
!1375 = !DILocation(line: 973, column: 12, scope: !1289, inlinedAt: !1372)
!1376 = !DILocation(line: 980, column: 11, scope: !1306, inlinedAt: !1372)
!1377 = !DILocation(line: 982, column: 14, scope: !1289, inlinedAt: !1372)
!1378 = !DILocation(line: 983, column: 14, scope: !1289, inlinedAt: !1372)
!1379 = !DILocation(line: 984, column: 14, scope: !1289, inlinedAt: !1372)
!1380 = !DILocation(line: 985, column: 14, scope: !1289, inlinedAt: !1372)
!1381 = !DILocation(line: 986, column: 5, scope: !1289, inlinedAt: !1372)
!1382 = !DILocation(line: 987, column: 14, scope: !1313, inlinedAt: !1372)
!1383 = !DILocation(line: 987, column: 13, scope: !1313, inlinedAt: !1372)
!1384 = !DILocation(line: 987, column: 23, scope: !1313, inlinedAt: !1372)
!1385 = !DILocation(line: 987, column: 22, scope: !1313, inlinedAt: !1372)
!1386 = !DILocation(line: 987, column: 19, scope: !1313, inlinedAt: !1372)
!1387 = !DILocation(line: 988, column: 24, scope: !1313, inlinedAt: !1372)
!1388 = !DILocation(line: 988, scope: !1313, inlinedAt: !1372)
!1389 = !DILocation(line: 989, column: 16, scope: !1324, inlinedAt: !1372)
!1390 = !DILocation(line: 2178, column: 32, scope: !1373)
!1391 = !DILocation(line: 2184, column: 17, scope: !634)
!1392 = !DILocation(line: 0, scope: !634)
!1393 = !DILocation(line: 2185, column: 22, scope: !1394)
!1394 = distinct !DILexicalBlock(scope: !1395, file: !42, line: 2185, column: 21)
!1395 = distinct !DILexicalBlock(scope: !634, file: !42, line: 2184, column: 24)
!1396 = !DILocation(line: 2185, column: 32, scope: !1394)
!1397 = !DILocation(line: 2185, column: 47, scope: !1394)
!1398 = !DILocation(line: 2186, column: 25, scope: !1394)
!1399 = !DILocation(line: 2186, column: 29, scope: !1394)
!1400 = !DILocation(line: 2188, column: 32, scope: !1394)
!1401 = !DILocation(line: 2188, column: 50, scope: !1394)
!1402 = !DILocation(line: 2188, column: 62, scope: !1394)
!1403 = !DILocation(line: 2188, column: 25, scope: !1394)
!1404 = !DILocation(line: 2189, column: 65, scope: !1394)
!1405 = !DILocation(line: 2189, column: 62, scope: !1394)
!1406 = !DILocation(line: 2189, column: 53, scope: !1394)
!1407 = !DILocation(line: 2186, column: 39, scope: !1394)
!1408 = !DILocation(line: 2193, column: 31, scope: !1409)
!1409 = distinct !DILexicalBlock(scope: !1394, file: !42, line: 2191, column: 38)
!1410 = !DILocation(line: 2199, column: 31, scope: !1409)
!1411 = !DILocation(line: 2203, column: 21, scope: !1409)
!1412 = !DILocation(line: 2206, column: 48, scope: !633)
!1413 = !DILocation(line: 2207, column: 1, scope: !632)
!1414 = !DILocation(line: 0, scope: !632)
!1415 = !DILocation(line: 2224, column: 21, scope: !1416)
!1416 = distinct !DILexicalBlock(scope: !632, file: !42, line: 2224, column: 21)
!1417 = !DILocation(line: 2225, column: 25, scope: !1418)
!1418 = distinct !DILexicalBlock(scope: !1416, file: !42, line: 2224, column: 28)
!1419 = !DILocation(line: 2225, column: 35, scope: !1418)
!1420 = !DILocation(line: 2226, column: 27, scope: !1421)
!1421 = distinct !DILexicalBlock(scope: !1418, file: !42, line: 2226, column: 25)
!1422 = !DILocation(line: 2227, column: 31, scope: !1423)
!1423 = distinct !DILexicalBlock(scope: !1424, file: !42, line: 2227, column: 29)
!1424 = distinct !DILexicalBlock(scope: !1421, file: !42, line: 2226, column: 48)
!1425 = !DILocation(line: 2236, column: 32, scope: !632)
!1426 = !DILocation(line: 2239, column: 27, scope: !632)
!1427 = !DILocation(line: 2243, column: 17, scope: !632)
!1428 = !DILocation(line: 2247, column: 29, scope: !1429)
!1429 = distinct !DILexicalBlock(scope: !635, file: !42, line: 2247, column: 17)
!1430 = !DILocation(line: 2247, column: 17, scope: !1429)
!1431 = !DILocalVariable(name: "x_", arg: 1, scope: !1432, file: !42, line: 1085, type: !34)
!1432 = distinct !DISubprogram(name: "ulp", scope: !42, file: !42, line: 1085, type: !1433, scopeLine: 1086, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !1435)
!1433 = !DISubroutineType(types: !1434)
!1434 = !{!34, !34}
!1435 = !{!1431, !1436, !1437, !1438}
!1436 = !DILocalVariable(name: "L", scope: !1432, file: !42, line: 1087, type: !31)
!1437 = !DILocalVariable(name: "x", scope: !1432, file: !42, line: 1088, type: !586)
!1438 = !DILocalVariable(name: "a", scope: !1432, file: !42, line: 1088, type: !586)
!1439 = !DILocation(line: 0, scope: !1432, inlinedAt: !1440)
!1440 = distinct !DILocation(line: 2251, column: 29, scope: !1441)
!1441 = distinct !DILexicalBlock(scope: !635, file: !42, line: 2250, column: 17)
!1442 = !DILocation(line: 1091, column: 19, scope: !1432, inlinedAt: !1440)
!1443 = !DILocation(line: 1100, column: 18, scope: !1432, inlinedAt: !1440)
!1444 = !DILocation(line: 2251, column: 26, scope: !1441)
!1445 = !DILocation(line: 2251, column: 17, scope: !1441)
!1446 = !DILocation(line: 0, scope: !1432, inlinedAt: !1447)
!1447 = distinct !DILocation(line: 2254, column: 29, scope: !1448)
!1448 = distinct !DILexicalBlock(scope: !1441, file: !42, line: 2253, column: 18)
!1449 = !DILocation(line: 1091, column: 19, scope: !1432, inlinedAt: !1447)
!1450 = !DILocation(line: 1100, column: 18, scope: !1432, inlinedAt: !1447)
!1451 = !DILocation(line: 2254, column: 26, scope: !1448)
!1452 = !DILocation(line: 2256, column: 22, scope: !1453)
!1453 = distinct !DILexicalBlock(scope: !1448, file: !42, line: 2256, column: 21)
!1454 = !DILocation(line: 2256, column: 21, scope: !1453)
!1455 = !DILocation(line: 0, scope: !1343, inlinedAt: !1354)
!1456 = !DILocation(line: 0, scope: !1328, inlinedAt: !1342)
!1457 = !DILocation(line: 1135, column: 14, scope: !1328, inlinedAt: !1342)
!1458 = !DILocation(line: 1137, column: 10, scope: !1328, inlinedAt: !1342)
!1459 = !DILocation(line: 1137, column: 9, scope: !1328, inlinedAt: !1342)
!1460 = !DILocalVariable(name: "x", arg: 1, scope: !1461, file: !42, line: 659, type: !7)
!1461 = distinct !DISubprogram(name: "hi0bits", scope: !42, file: !42, line: 659, type: !1462, scopeLine: 660, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !1464)
!1462 = !DISubroutineType(types: !1463)
!1463 = !{!31, !7}
!1464 = !{!1460, !1465}
!1465 = !DILocalVariable(name: "k", scope: !1461, file: !42, line: 661, type: !31)
!1466 = !DILocation(line: 0, scope: !1461, inlinedAt: !1467)
!1467 = distinct !DILocation(line: 1141, column: 9, scope: !1328, inlinedAt: !1342)
!1468 = !DILocation(line: 663, column: 13, scope: !1469, inlinedAt: !1467)
!1469 = distinct !DILexicalBlock(scope: !1461, file: !42, line: 663, column: 9)
!1470 = !DILocation(line: 663, column: 9, scope: !1469, inlinedAt: !1467)
!1471 = !DILocation(line: 667, column: 13, scope: !1472, inlinedAt: !1467)
!1472 = distinct !DILexicalBlock(scope: !1461, file: !42, line: 667, column: 9)
!1473 = !DILocation(line: 667, column: 9, scope: !1472, inlinedAt: !1467)
!1474 = !DILocation(line: 671, column: 13, scope: !1475, inlinedAt: !1467)
!1475 = distinct !DILexicalBlock(scope: !1461, file: !42, line: 671, column: 9)
!1476 = !DILocation(line: 671, column: 9, scope: !1475, inlinedAt: !1467)
!1477 = !DILocation(line: 675, column: 13, scope: !1478, inlinedAt: !1467)
!1478 = distinct !DILexicalBlock(scope: !1461, file: !42, line: 675, column: 9)
!1479 = !DILocation(line: 675, column: 9, scope: !1478, inlinedAt: !1467)
!1480 = !DILocation(line: 679, column: 9, scope: !1481, inlinedAt: !1467)
!1481 = distinct !DILexicalBlock(scope: !1461, file: !42, line: 679, column: 9)
!1482 = !DILocation(line: 1144, column: 11, scope: !1483, inlinedAt: !1342)
!1483 = distinct !DILexicalBlock(scope: !1328, file: !42, line: 1144, column: 9)
!1484 = !DILocation(line: 1145, column: 34, scope: !1485, inlinedAt: !1342)
!1485 = distinct !DILexicalBlock(scope: !1483, file: !42, line: 1144, column: 20)
!1486 = !DILocation(line: 1145, column: 24, scope: !1485, inlinedAt: !1342)
!1487 = !DILocation(line: 1146, column: 16, scope: !1485, inlinedAt: !1342)
!1488 = !DILocation(line: 1146, column: 13, scope: !1485, inlinedAt: !1342)
!1489 = !DILocation(line: 1146, column: 25, scope: !1485, inlinedAt: !1342)
!1490 = !DILocation(line: 1146, column: 24, scope: !1485, inlinedAt: !1342)
!1491 = !DILocation(line: 1147, column: 31, scope: !1485, inlinedAt: !1342)
!1492 = !DILocation(line: 1147, column: 16, scope: !1485, inlinedAt: !1342)
!1493 = !DILocation(line: 1147, column: 40, scope: !1485, inlinedAt: !1342)
!1494 = !DILocation(line: 1147, column: 36, scope: !1485, inlinedAt: !1342)
!1495 = !DILocation(line: 1148, column: 9, scope: !1485, inlinedAt: !1342)
!1496 = !DILocation(line: 1150, column: 12, scope: !1328, inlinedAt: !1342)
!1497 = !DILocation(line: 1150, column: 9, scope: !1328, inlinedAt: !1342)
!1498 = !DILocation(line: 1150, column: 21, scope: !1328, inlinedAt: !1342)
!1499 = !DILocation(line: 1150, column: 20, scope: !1328, inlinedAt: !1342)
!1500 = !DILocation(line: 1151, column: 11, scope: !1501, inlinedAt: !1342)
!1501 = distinct !DILexicalBlock(scope: !1328, file: !42, line: 1151, column: 9)
!1502 = !DILocation(line: 1152, column: 24, scope: !1503, inlinedAt: !1342)
!1503 = distinct !DILexicalBlock(scope: !1501, file: !42, line: 1151, column: 21)
!1504 = !DILocation(line: 1152, column: 40, scope: !1503, inlinedAt: !1342)
!1505 = !DILocation(line: 1152, column: 33, scope: !1503, inlinedAt: !1342)
!1506 = !DILocation(line: 1152, column: 29, scope: !1503, inlinedAt: !1342)
!1507 = !DILocation(line: 1153, column: 16, scope: !1503, inlinedAt: !1342)
!1508 = !DILocation(line: 1153, column: 13, scope: !1503, inlinedAt: !1342)
!1509 = !DILocation(line: 1153, column: 25, scope: !1503, inlinedAt: !1342)
!1510 = !DILocation(line: 1153, column: 24, scope: !1503, inlinedAt: !1342)
!1511 = !DILocation(line: 1154, column: 16, scope: !1503, inlinedAt: !1342)
!1512 = !DILocation(line: 1154, column: 25, scope: !1503, inlinedAt: !1342)
!1513 = !DILocation(line: 1154, column: 21, scope: !1503, inlinedAt: !1342)
!1514 = !DILocation(line: 1155, column: 5, scope: !1503, inlinedAt: !1342)
!1515 = !DILocation(line: 1176, column: 1, scope: !1328, inlinedAt: !1342)
!1516 = !DILocation(line: 0, scope: !1328, inlinedAt: !1517)
!1517 = distinct !DILocation(line: 1332, column: 16, scope: !1343, inlinedAt: !1354)
!1518 = !DILocation(line: 1135, column: 14, scope: !1328, inlinedAt: !1517)
!1519 = !DILocation(line: 1136, column: 14, scope: !1328, inlinedAt: !1517)
!1520 = !DILocation(line: 1137, column: 10, scope: !1328, inlinedAt: !1517)
!1521 = !DILocation(line: 1137, column: 9, scope: !1328, inlinedAt: !1517)
!1522 = !DILocation(line: 0, scope: !1461, inlinedAt: !1523)
!1523 = distinct !DILocation(line: 1141, column: 9, scope: !1328, inlinedAt: !1517)
!1524 = !DILocation(line: 663, column: 13, scope: !1469, inlinedAt: !1523)
!1525 = !DILocation(line: 663, column: 9, scope: !1469, inlinedAt: !1523)
!1526 = !DILocation(line: 667, column: 13, scope: !1472, inlinedAt: !1523)
!1527 = !DILocation(line: 667, column: 9, scope: !1472, inlinedAt: !1523)
!1528 = !DILocation(line: 671, column: 13, scope: !1475, inlinedAt: !1523)
!1529 = !DILocation(line: 671, column: 9, scope: !1475, inlinedAt: !1523)
!1530 = !DILocation(line: 675, column: 13, scope: !1478, inlinedAt: !1523)
!1531 = !DILocation(line: 675, column: 9, scope: !1478, inlinedAt: !1523)
!1532 = !DILocation(line: 679, column: 9, scope: !1481, inlinedAt: !1523)
!1533 = !DILocation(line: 1144, column: 11, scope: !1483, inlinedAt: !1517)
!1534 = !DILocation(line: 1145, column: 34, scope: !1485, inlinedAt: !1517)
!1535 = !DILocation(line: 1145, column: 24, scope: !1485, inlinedAt: !1517)
!1536 = !DILocation(line: 1146, column: 16, scope: !1485, inlinedAt: !1517)
!1537 = !DILocation(line: 1146, column: 13, scope: !1485, inlinedAt: !1517)
!1538 = !DILocation(line: 1146, column: 25, scope: !1485, inlinedAt: !1517)
!1539 = !DILocation(line: 1146, column: 24, scope: !1485, inlinedAt: !1517)
!1540 = !DILocation(line: 1147, column: 31, scope: !1485, inlinedAt: !1517)
!1541 = !DILocation(line: 1147, column: 16, scope: !1485, inlinedAt: !1517)
!1542 = !DILocation(line: 1147, column: 40, scope: !1485, inlinedAt: !1517)
!1543 = !DILocation(line: 1147, column: 36, scope: !1485, inlinedAt: !1517)
!1544 = !DILocation(line: 1148, column: 9, scope: !1485, inlinedAt: !1517)
!1545 = !DILocation(line: 1150, column: 12, scope: !1328, inlinedAt: !1517)
!1546 = !DILocation(line: 1150, column: 9, scope: !1328, inlinedAt: !1517)
!1547 = !DILocation(line: 1150, column: 21, scope: !1328, inlinedAt: !1517)
!1548 = !DILocation(line: 1150, column: 20, scope: !1328, inlinedAt: !1517)
!1549 = !DILocation(line: 1151, column: 11, scope: !1501, inlinedAt: !1517)
!1550 = !DILocation(line: 1152, column: 24, scope: !1503, inlinedAt: !1517)
!1551 = !DILocation(line: 1152, column: 40, scope: !1503, inlinedAt: !1517)
!1552 = !DILocation(line: 1152, column: 33, scope: !1503, inlinedAt: !1517)
!1553 = !DILocation(line: 1152, column: 29, scope: !1503, inlinedAt: !1517)
!1554 = !DILocation(line: 1153, column: 16, scope: !1503, inlinedAt: !1517)
!1555 = !DILocation(line: 1153, column: 13, scope: !1503, inlinedAt: !1517)
!1556 = !DILocation(line: 1153, column: 25, scope: !1503, inlinedAt: !1517)
!1557 = !DILocation(line: 1153, column: 24, scope: !1503, inlinedAt: !1517)
!1558 = !DILocation(line: 1154, column: 16, scope: !1503, inlinedAt: !1517)
!1559 = !DILocation(line: 1154, column: 25, scope: !1503, inlinedAt: !1517)
!1560 = !DILocation(line: 1154, column: 21, scope: !1503, inlinedAt: !1517)
!1561 = !DILocation(line: 1155, column: 5, scope: !1503, inlinedAt: !1517)
!1562 = !DILocation(line: 1176, column: 1, scope: !1328, inlinedAt: !1517)
!1563 = !DILocation(line: 1334, column: 12, scope: !1343, inlinedAt: !1354)
!1564 = !DILocation(line: 1334, column: 21, scope: !1343, inlinedAt: !1354)
!1565 = !DILocation(line: 1334, column: 17, scope: !1343, inlinedAt: !1354)
!1566 = !DILocation(line: 1351, column: 11, scope: !1567, inlinedAt: !1354)
!1567 = distinct !DILexicalBlock(scope: !1343, file: !42, line: 1351, column: 9)
!1568 = !DILocation(line: 1358, column: 21, scope: !1343, inlinedAt: !1354)
!1569 = !DILocation(line: 2266, column: 39, scope: !1355)
!1570 = !DILocation(line: 2267, column: 17, scope: !1571)
!1571 = distinct !DILexicalBlock(scope: !1572, file: !42, line: 2267, column: 17)
!1572 = distinct !DILexicalBlock(scope: !1355, file: !42, line: 2266, column: 46)
!1573 = !DILocation(line: 2269, column: 22, scope: !1574)
!1574 = distinct !DILexicalBlock(scope: !1571, file: !42, line: 2269, column: 22)
!1575 = !DILocation(line: 2269, column: 32, scope: !1574)
!1576 = !DILocation(line: 2271, column: 40, scope: !1577)
!1577 = distinct !DILexicalBlock(scope: !1578, file: !42, line: 2271, column: 21)
!1578 = distinct !DILexicalBlock(scope: !1574, file: !42, line: 2269, column: 59)
!1579 = !DILocation(line: 2281, column: 26, scope: !1580)
!1580 = distinct !DILexicalBlock(scope: !1581, file: !42, line: 2281, column: 21)
!1581 = distinct !DILexicalBlock(scope: !1574, file: !42, line: 2277, column: 18)
!1582 = !DILocation(line: 2285, column: 31, scope: !1581)
!1583 = !DILocation(line: 2289, column: 18, scope: !1584)
!1584 = distinct !DILexicalBlock(scope: !1355, file: !42, line: 2288, column: 14)
!1585 = !DILocation(line: 2290, column: 27, scope: !1584)
!1586 = !DILocation(line: 2301, column: 17, scope: !1587)
!1587 = distinct !DILexicalBlock(scope: !1584, file: !42, line: 2301, column: 17)
!1588 = !DILocation(line: 2301, column: 28, scope: !1587)
!1589 = !DILocation(line: 0, scope: !1355)
!1590 = !DILocation(line: 2305, column: 13, scope: !637)
!1591 = !DILocation(line: 2305, column: 23, scope: !637)
!1592 = !DILocation(line: 2309, column: 15, scope: !1593)
!1593 = distinct !DILexicalBlock(scope: !637, file: !42, line: 2309, column: 13)
!1594 = !DILocation(line: 2311, column: 23, scope: !1595)
!1595 = distinct !DILexicalBlock(scope: !1593, file: !42, line: 2309, column: 49)
!1596 = !DILocation(line: 0, scope: !1432, inlinedAt: !1597)
!1597 = distinct !DILocation(line: 2312, column: 33, scope: !1595)
!1598 = !DILocation(line: 1091, column: 19, scope: !1432, inlinedAt: !1597)
!1599 = !DILocation(line: 1100, column: 18, scope: !1432, inlinedAt: !1597)
!1600 = !DILocation(line: 2312, column: 31, scope: !1595)
!1601 = !DILocation(line: 2313, column: 22, scope: !1595)
!1602 = !DILocation(line: 2314, column: 18, scope: !1603)
!1603 = distinct !DILexicalBlock(scope: !1595, file: !42, line: 2314, column: 17)
!1604 = !DILocation(line: 2314, column: 40, scope: !1603)
!1605 = !DILocation(line: 2316, column: 32, scope: !1606)
!1606 = distinct !DILexicalBlock(scope: !1607, file: !42, line: 2316, column: 21)
!1607 = distinct !DILexicalBlock(scope: !1603, file: !42, line: 2315, column: 52)
!1608 = !DILocation(line: 2316, column: 40, scope: !1606)
!1609 = !DILocation(line: 2323, column: 27, scope: !1603)
!1610 = !DILocation(line: 2324, column: 9, scope: !1595)
!1611 = !DILocation(line: 2327, column: 23, scope: !1612)
!1612 = distinct !DILexicalBlock(scope: !1613, file: !42, line: 2327, column: 17)
!1613 = distinct !DILexicalBlock(scope: !1593, file: !42, line: 2325, column: 14)
!1614 = !DILocation(line: 2328, column: 26, scope: !1615)
!1615 = distinct !DILexicalBlock(scope: !1616, file: !42, line: 2328, column: 21)
!1616 = distinct !DILexicalBlock(scope: !1612, file: !42, line: 2327, column: 45)
!1617 = !DILocation(line: 2329, column: 30, scope: !1618)
!1618 = distinct !DILexicalBlock(scope: !1619, file: !42, line: 2329, column: 25)
!1619 = distinct !DILexicalBlock(scope: !1615, file: !42, line: 2328, column: 41)
!1620 = !DILocation(line: 2329, column: 41, scope: !1618)
!1621 = !DILocation(line: 2331, column: 28, scope: !1619)
!1622 = !DILocation(line: 2332, column: 35, scope: !1619)
!1623 = !DILocation(line: 2333, column: 17, scope: !1619)
!1624 = !DILocation(line: 2334, column: 30, scope: !1616)
!1625 = !DILocation(line: 2335, column: 13, scope: !1616)
!1626 = !DILocation(line: 0, scope: !1432, inlinedAt: !1627)
!1627 = distinct !DILocation(line: 2336, column: 33, scope: !1613)
!1628 = !DILocation(line: 1091, column: 19, scope: !1432, inlinedAt: !1627)
!1629 = !DILocation(line: 1100, column: 18, scope: !1432, inlinedAt: !1627)
!1630 = !DILocation(line: 2336, column: 31, scope: !1613)
!1631 = !DILocation(line: 2337, column: 22, scope: !1613)
!1632 = !DILocation(line: 0, scope: !1593)
!1633 = !DILocation(line: 2382, column: 13, scope: !637)
!1634 = !DILocation(line: 2385, column: 13, scope: !1635)
!1635 = distinct !DILexicalBlock(scope: !637, file: !42, line: 2385, column: 13)
!1636 = !DILocation(line: 2389, column: 17, scope: !1637)
!1637 = distinct !DILexicalBlock(scope: !1638, file: !42, line: 2387, column: 21)
!1638 = distinct !DILexicalBlock(scope: !1635, file: !42, line: 2387, column: 13)
!1639 = !DILocation(line: 2390, column: 21, scope: !1637)
!1640 = !DILocation(line: 2390, column: 18, scope: !1637)
!1641 = !DILocation(line: 2392, column: 17, scope: !1642)
!1642 = distinct !DILexicalBlock(scope: !1637, file: !42, line: 2392, column: 17)
!1643 = !DILocation(line: 2392, column: 23, scope: !1642)
!1644 = !DILocation(line: 2393, column: 26, scope: !1645)
!1645 = distinct !DILexicalBlock(scope: !1646, file: !42, line: 2393, column: 21)
!1646 = distinct !DILexicalBlock(scope: !1642, file: !42, line: 2392, column: 63)
!1647 = !DILocation(line: 2393, column: 37, scope: !1645)
!1648 = !DILocation(line: 2396, column: 27, scope: !1649)
!1649 = distinct !DILexicalBlock(scope: !1642, file: !42, line: 2396, column: 22)
!1650 = !DILocation(line: 0, scope: !1603)
!1651 = !DILocation(line: 2400, column: 1, scope: !637)
!1652 = !DILocation(line: 0, scope: !1239, inlinedAt: !1653)
!1653 = distinct !DILocation(line: 2401, column: 9, scope: !637)
!1654 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !1653)
!1655 = !DILocation(line: 0, scope: !1239, inlinedAt: !1656)
!1656 = distinct !DILocation(line: 2402, column: 9, scope: !637)
!1657 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !1656)
!1658 = !DILocation(line: 0, scope: !1239, inlinedAt: !1659)
!1659 = distinct !DILocation(line: 2403, column: 9, scope: !637)
!1660 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !1659)
!1661 = !DILocation(line: 0, scope: !1239, inlinedAt: !1662)
!1662 = distinct !DILocation(line: 2404, column: 9, scope: !637)
!1663 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !1662)
!1664 = !DILocation(line: 0, scope: !1104, inlinedAt: !1173)
!1665 = distinct !{!1665, !1666, !1667}
!1666 = !DILocation(line: 1967, column: 5, scope: !639)
!1667 = !DILocation(line: 2405, column: 5, scope: !639)
!1668 = !DILocation(line: 2418, column: 9, scope: !1669)
!1669 = distinct !DILexicalBlock(scope: !552, file: !42, line: 2418, column: 9)
!1670 = !DILocation(line: 2421, column: 18, scope: !1671)
!1671 = distinct !DILexicalBlock(scope: !1669, file: !42, line: 2418, column: 16)
!1672 = !DILocation(line: 2424, column: 28, scope: !1673)
!1673 = distinct !DILexicalBlock(scope: !1671, file: !42, line: 2424, column: 13)
!1674 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !1675)
!1675 = distinct !DILocation(line: 2437, column: 5, scope: !552)
!1676 = !DILocation(line: 0, scope: !1239, inlinedAt: !1677)
!1677 = distinct !DILocation(line: 2438, column: 5, scope: !552)
!1678 = !DILocation(line: 0, scope: !1239, inlinedAt: !1679)
!1679 = distinct !DILocation(line: 2439, column: 5, scope: !552)
!1680 = !DILocation(line: 557, column: 9, scope: !1248, inlinedAt: !1679)
!1681 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !1677)
!1682 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !1679)
!1683 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !1684)
!1684 = distinct !DILocation(line: 2440, column: 5, scope: !552)
!1685 = !DILocation(line: 0, scope: !1239, inlinedAt: !1686)
!1686 = distinct !DILocation(line: 2441, column: 5, scope: !552)
!1687 = !DILocation(line: 557, column: 9, scope: !1248, inlinedAt: !1686)
!1688 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !1686)
!1689 = !DILocation(line: 2442, column: 1, scope: !552)
!1690 = !DILocation(line: 2443, column: 9, scope: !1691)
!1691 = distinct !DILexicalBlock(scope: !552, file: !42, line: 2443, column: 9)
!1692 = !DILocation(line: 2444, column: 13, scope: !1691)
!1693 = !DILocation(line: 2444, column: 9, scope: !1691)
!1694 = !DILocation(line: 2445, column: 12, scope: !552)
!1695 = !DILocation(line: 2446, column: 1, scope: !552)
!1696 = !DILocation(line: 2445, column: 5, scope: !552)
!1697 = !DISubprogram(name: "ldexp", scope: !1698, file: !1698, line: 431, type: !1699, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!1698 = !DIFile(filename: "/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/usr/include/math.h", directory: "", checksumkind: CSK_MD5, checksum: "7d8619330b0c2a0d0db25f5e07644b16")
!1699 = !DISubroutineType(types: !1700)
!1700 = !{!34, !34, !31}
!1701 = !DILocation(line: 0, scope: !1104)
!1702 = !DILocation(line: 543, column: 11, scope: !1104)
!1703 = !DILocation(line: 544, column: 46, scope: !1104)
!1704 = !DILocation(line: 544, column: 44, scope: !1104)
!1705 = !DILocation(line: 544, column: 49, scope: !1104)
!1706 = !DILocation(line: 544, column: 42, scope: !1104)
!1707 = !DILocation(line: 544, column: 20, scope: !1104)
!1708 = !DILocation(line: 545, column: 10, scope: !1119)
!1709 = !DILocation(line: 545, column: 9, scope: !1119)
!1710 = !DILocation(line: 546, column: 9, scope: !1104)
!1711 = !DILocation(line: 546, column: 11, scope: !1104)
!1712 = !DILocation(line: 547, column: 9, scope: !1104)
!1713 = !DILocation(line: 547, column: 16, scope: !1104)
!1714 = !DILocation(line: 548, column: 9, scope: !1104)
!1715 = !DILocation(line: 548, column: 14, scope: !1104)
!1716 = !DILocation(line: 549, column: 5, scope: !1104)
!1717 = !DILocation(line: 550, column: 1, scope: !1104)
!1718 = distinct !DISubprogram(name: "d2b", scope: !42, file: !42, line: 1188, type: !1719, scopeLine: 1189, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !1721)
!1719 = !DISubroutineType(types: !1720)
!1720 = !{!40, !34, !157, !157}
!1721 = !{!1722, !1723, !1724, !1725, !1726, !1727, !1728, !1729, !1730, !1731, !1732}
!1722 = !DILocalVariable(name: "d_", arg: 1, scope: !1718, file: !42, line: 1188, type: !34)
!1723 = !DILocalVariable(name: "e", arg: 2, scope: !1718, file: !42, line: 1188, type: !157)
!1724 = !DILocalVariable(name: "bits", arg: 3, scope: !1718, file: !42, line: 1188, type: !157)
!1725 = !DILocalVariable(name: "d", scope: !1718, file: !42, line: 1190, type: !586)
!1726 = !DILocalVariable(name: "b", scope: !1718, file: !42, line: 1191, type: !40)
!1727 = !DILocalVariable(name: "de", scope: !1718, file: !42, line: 1192, type: !31)
!1728 = !DILocalVariable(name: "k", scope: !1718, file: !42, line: 1192, type: !31)
!1729 = !DILocalVariable(name: "x", scope: !1718, file: !42, line: 1193, type: !1295)
!1730 = !DILocalVariable(name: "y", scope: !1718, file: !42, line: 1193, type: !7)
!1731 = !DILocalVariable(name: "z", scope: !1718, file: !42, line: 1193, type: !7)
!1732 = !DILocalVariable(name: "i", scope: !1718, file: !42, line: 1195, type: !31)
!1733 = !DILocation(line: 0, scope: !1718)
!1734 = !DILocation(line: 0, scope: !1104, inlinedAt: !1735)
!1735 = distinct !DILocation(line: 1210, column: 9, scope: !1718)
!1736 = !DILocation(line: 544, column: 20, scope: !1104, inlinedAt: !1735)
!1737 = !DILocation(line: 545, column: 10, scope: !1119, inlinedAt: !1735)
!1738 = !DILocation(line: 545, column: 9, scope: !1119, inlinedAt: !1735)
!1739 = !DILocation(line: 546, column: 9, scope: !1104, inlinedAt: !1735)
!1740 = !DILocation(line: 546, column: 11, scope: !1104, inlinedAt: !1735)
!1741 = !DILocation(line: 548, column: 20, scope: !1104, inlinedAt: !1735)
!1742 = !DILocation(line: 548, column: 9, scope: !1104, inlinedAt: !1735)
!1743 = !DILocation(line: 548, column: 14, scope: !1104, inlinedAt: !1735)
!1744 = !DILocation(line: 1215, column: 12, scope: !1718)
!1745 = !DILocation(line: 1217, column: 9, scope: !1718)
!1746 = !DILocation(line: 1217, column: 12, scope: !1718)
!1747 = !DILocation(line: 1218, column: 8, scope: !1718)
!1748 = !DILocation(line: 1225, column: 24, scope: !1749)
!1749 = distinct !DILexicalBlock(scope: !1718, file: !42, line: 1225, column: 9)
!1750 = !DILocation(line: 1225, column: 39, scope: !1749)
!1751 = !DILocation(line: 1229, column: 14, scope: !1752)
!1752 = distinct !DILexicalBlock(scope: !1718, file: !42, line: 1229, column: 9)
!1753 = !DILocation(line: 1229, column: 18, scope: !1752)
!1754 = !DILocalVariable(name: "y", arg: 1, scope: !1755, file: !42, line: 688, type: !1295)
!1755 = distinct !DISubprogram(name: "lo0bits", scope: !42, file: !42, line: 688, type: !1756, scopeLine: 689, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !1758)
!1756 = !DISubroutineType(types: !1757)
!1757 = !{!31, !1295}
!1758 = !{!1754, !1759, !1760}
!1759 = !DILocalVariable(name: "k", scope: !1755, file: !42, line: 690, type: !31)
!1760 = !DILocalVariable(name: "x", scope: !1755, file: !42, line: 691, type: !7)
!1761 = !DILocation(line: 0, scope: !1755, inlinedAt: !1762)
!1762 = distinct !DILocation(line: 1230, column: 18, scope: !1763)
!1763 = distinct !DILexicalBlock(scope: !1764, file: !42, line: 1230, column: 13)
!1764 = distinct !DILexicalBlock(scope: !1752, file: !42, line: 1229, column: 24)
!1765 = !DILocation(line: 693, column: 11, scope: !1766, inlinedAt: !1762)
!1766 = distinct !DILexicalBlock(scope: !1755, file: !42, line: 693, column: 9)
!1767 = !DILocation(line: 694, column: 15, scope: !1768, inlinedAt: !1762)
!1768 = distinct !DILexicalBlock(scope: !1769, file: !42, line: 694, column: 13)
!1769 = distinct !DILexicalBlock(scope: !1766, file: !42, line: 693, column: 16)
!1770 = !DILocation(line: 696, column: 15, scope: !1771, inlinedAt: !1762)
!1771 = distinct !DILexicalBlock(scope: !1769, file: !42, line: 696, column: 13)
!1772 = !DILocation(line: 697, column: 20, scope: !1773, inlinedAt: !1762)
!1773 = distinct !DILexicalBlock(scope: !1771, file: !42, line: 696, column: 20)
!1774 = !DILocation(line: 698, column: 13, scope: !1773, inlinedAt: !1762)
!1775 = !DILocation(line: 700, column: 16, scope: !1769, inlinedAt: !1762)
!1776 = !DILocation(line: 701, column: 9, scope: !1769, inlinedAt: !1762)
!1777 = !DILocation(line: 704, column: 13, scope: !1778, inlinedAt: !1762)
!1778 = distinct !DILexicalBlock(scope: !1755, file: !42, line: 704, column: 9)
!1779 = !DILocation(line: 704, column: 9, scope: !1778, inlinedAt: !1762)
!1780 = !DILocation(line: 708, column: 13, scope: !1781, inlinedAt: !1762)
!1781 = distinct !DILexicalBlock(scope: !1755, file: !42, line: 708, column: 9)
!1782 = !DILocation(line: 708, column: 9, scope: !1781, inlinedAt: !1762)
!1783 = !DILocation(line: 712, column: 13, scope: !1784, inlinedAt: !1762)
!1784 = distinct !DILexicalBlock(scope: !1755, file: !42, line: 712, column: 9)
!1785 = !DILocation(line: 712, column: 9, scope: !1784, inlinedAt: !1762)
!1786 = !DILocation(line: 716, column: 13, scope: !1787, inlinedAt: !1762)
!1787 = distinct !DILexicalBlock(scope: !1755, file: !42, line: 716, column: 9)
!1788 = !DILocation(line: 716, column: 9, scope: !1787, inlinedAt: !1762)
!1789 = !DILocation(line: 720, column: 13, scope: !1790, inlinedAt: !1762)
!1790 = distinct !DILexicalBlock(scope: !1755, file: !42, line: 720, column: 9)
!1791 = !DILocation(line: 720, column: 9, scope: !1790, inlinedAt: !1762)
!1792 = !DILocation(line: 721, column: 10, scope: !1793, inlinedAt: !1762)
!1793 = distinct !DILexicalBlock(scope: !1790, file: !42, line: 720, column: 19)
!1794 = !DILocation(line: 722, column: 11, scope: !1793, inlinedAt: !1762)
!1795 = !DILocation(line: 723, column: 14, scope: !1796, inlinedAt: !1762)
!1796 = distinct !DILexicalBlock(scope: !1793, file: !42, line: 723, column: 13)
!1797 = !DILocation(line: 723, column: 13, scope: !1796, inlinedAt: !1762)
!1798 = !DILocation(line: 1230, column: 31, scope: !1763)
!1799 = !DILocation(line: 1231, column: 33, scope: !1800)
!1800 = distinct !DILexicalBlock(scope: !1763, file: !42, line: 1230, column: 37)
!1801 = !DILocation(line: 1231, column: 26, scope: !1800)
!1802 = !DILocation(line: 1231, column: 22, scope: !1800)
!1803 = !DILocation(line: 1231, column: 18, scope: !1800)
!1804 = !DILocation(line: 1232, column: 15, scope: !1800)
!1805 = !DILocation(line: 1233, column: 9, scope: !1800)
!1806 = !DILocation(line: 1235, column: 18, scope: !1763)
!1807 = !DILocation(line: 1239, column: 19, scope: !1764)
!1808 = !DILocation(line: 1239, column: 24, scope: !1764)
!1809 = !DILocation(line: 1239, column: 18, scope: !1764)
!1810 = !DILocation(line: 1239, column: 16, scope: !1764)
!1811 = !DILocation(line: 1240, column: 5, scope: !1764)
!1812 = !DILocation(line: 0, scope: !1755, inlinedAt: !1813)
!1813 = distinct !DILocation(line: 1246, column: 13, scope: !1814)
!1814 = distinct !DILexicalBlock(scope: !1752, file: !42, line: 1241, column: 10)
!1815 = !DILocation(line: 693, column: 11, scope: !1766, inlinedAt: !1813)
!1816 = !DILocation(line: 694, column: 15, scope: !1768, inlinedAt: !1813)
!1817 = !DILocation(line: 696, column: 15, scope: !1771, inlinedAt: !1813)
!1818 = !DILocation(line: 697, column: 20, scope: !1773, inlinedAt: !1813)
!1819 = !DILocation(line: 698, column: 13, scope: !1773, inlinedAt: !1813)
!1820 = !DILocation(line: 700, column: 16, scope: !1769, inlinedAt: !1813)
!1821 = !DILocation(line: 701, column: 9, scope: !1769, inlinedAt: !1813)
!1822 = !DILocation(line: 704, column: 13, scope: !1778, inlinedAt: !1813)
!1823 = !DILocation(line: 704, column: 9, scope: !1778, inlinedAt: !1813)
!1824 = !DILocation(line: 708, column: 13, scope: !1781, inlinedAt: !1813)
!1825 = !DILocation(line: 708, column: 9, scope: !1781, inlinedAt: !1813)
!1826 = !DILocation(line: 712, column: 13, scope: !1784, inlinedAt: !1813)
!1827 = !DILocation(line: 712, column: 9, scope: !1784, inlinedAt: !1813)
!1828 = !DILocation(line: 716, column: 13, scope: !1787, inlinedAt: !1813)
!1829 = !DILocation(line: 716, column: 9, scope: !1787, inlinedAt: !1813)
!1830 = !DILocation(line: 720, column: 13, scope: !1790, inlinedAt: !1813)
!1831 = !DILocation(line: 720, column: 9, scope: !1790, inlinedAt: !1813)
!1832 = !DILocation(line: 721, column: 10, scope: !1793, inlinedAt: !1813)
!1833 = !DILocation(line: 722, column: 11, scope: !1793, inlinedAt: !1813)
!1834 = !DILocation(line: 723, column: 14, scope: !1796, inlinedAt: !1813)
!1835 = !DILocation(line: 723, column: 13, scope: !1796, inlinedAt: !1813)
!1836 = !DILocation(line: 1247, column: 14, scope: !1814)
!1837 = !DILocation(line: 1251, column: 16, scope: !1814)
!1838 = !DILocation(line: 1252, column: 11, scope: !1814)
!1839 = !DILocation(line: 0, scope: !1752)
!1840 = !DILocation(line: 1300, column: 9, scope: !1841)
!1841 = distinct !DILexicalBlock(scope: !1718, file: !42, line: 1300, column: 9)
!1842 = !DILocation(line: 1306, column: 24, scope: !1843)
!1843 = distinct !DILexicalBlock(scope: !1841, file: !42, line: 1300, column: 13)
!1844 = !DILocation(line: 1306, column: 32, scope: !1843)
!1845 = !DILocation(line: 1307, column: 19, scope: !1843)
!1846 = !DILocation(line: 1310, column: 5, scope: !1843)
!1847 = !DILocation(line: 1312, column: 36, scope: !1848)
!1848 = distinct !DILexicalBlock(scope: !1841, file: !42, line: 1311, column: 10)
!1849 = !DILocation(line: 1314, column: 19, scope: !1848)
!1850 = !DILocation(line: 1314, column: 32, scope: !1848)
!1851 = !DILocation(line: 0, scope: !1461, inlinedAt: !1852)
!1852 = distinct !DILocation(line: 1314, column: 24, scope: !1848)
!1853 = !DILocation(line: 663, column: 13, scope: !1469, inlinedAt: !1852)
!1854 = !DILocation(line: 663, column: 9, scope: !1469, inlinedAt: !1852)
!1855 = !DILocation(line: 667, column: 13, scope: !1472, inlinedAt: !1852)
!1856 = !DILocation(line: 667, column: 9, scope: !1472, inlinedAt: !1852)
!1857 = !DILocation(line: 671, column: 13, scope: !1475, inlinedAt: !1852)
!1858 = !DILocation(line: 671, column: 9, scope: !1475, inlinedAt: !1852)
!1859 = !DILocation(line: 675, column: 13, scope: !1478, inlinedAt: !1852)
!1860 = !DILocation(line: 675, column: 9, scope: !1478, inlinedAt: !1852)
!1861 = !DILocation(line: 679, column: 9, scope: !1481, inlinedAt: !1852)
!1862 = !DILocation(line: 1314, column: 22, scope: !1848)
!1863 = !DILocation(line: 0, scope: !1841)
!1864 = !DILocation(line: 1320, column: 5, scope: !1718)
!1865 = !DILocation(line: 1321, column: 1, scope: !1718)
!1866 = !DILocation(line: 0, scope: !90)
!1867 = !DILocation(line: 863, column: 16, scope: !1868)
!1868 = distinct !DILexicalBlock(scope: !90, file: !42, line: 863, column: 9)
!1869 = !DILocation(line: 863, column: 21, scope: !1868)
!1870 = !DILocation(line: 864, column: 29, scope: !1871)
!1871 = distinct !DILexicalBlock(scope: !1868, file: !42, line: 863, column: 27)
!1872 = !DILocation(line: 864, column: 24, scope: !1871)
!1873 = !DILocation(line: 864, column: 13, scope: !1871)
!1874 = !DILocation(line: 865, column: 14, scope: !1875)
!1875 = distinct !DILexicalBlock(scope: !1871, file: !42, line: 865, column: 13)
!1876 = !DILocation(line: 865, column: 13, scope: !1875)
!1877 = !DILocation(line: 887, column: 13, scope: !1878)
!1878 = distinct !DILexicalBlock(scope: !90, file: !42, line: 887, column: 9)
!1879 = !DILocation(line: 887, column: 9, scope: !1878)
!1880 = !DILocalVariable(name: "ptr", arg: 1, scope: !1881, file: !1882, line: 1141, type: !55)
!1881 = distinct !DISubprogram(name: "rbimpl_atomic_ptr_load", scope: !1882, file: !1882, line: 1141, type: !1883, scopeLine: 1142, flags: DIFlagArtificial | DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !1885)
!1882 = !DIFile(filename: "../include/ruby/atomic.h", directory: ".", checksumkind: CSK_MD5, checksum: "acd1cb5fad92ea0fc2f387fec8d913be")
!1883 = !DISubroutineType(types: !1884)
!1884 = !{!32, !55, !31}
!1885 = !{!1880, !1886}
!1886 = !DILocalVariable(name: "memory_order", arg: 2, scope: !1881, file: !1882, line: 1141, type: !31)
!1887 = !DILocation(line: 0, scope: !1881, inlinedAt: !1888)
!1888 = distinct !DILocation(line: 890, column: 5, scope: !102)
!1889 = !DILocation(line: 1147, column: 12, scope: !1881, inlinedAt: !1888)
!1890 = !DILocation(line: 890, column: 5, scope: !102)
!1891 = !DILocation(line: 0, scope: !101)
!1892 = !DILocation(line: 0, scope: !1881, inlinedAt: !1893)
!1893 = distinct !DILocation(line: 890, column: 5, scope: !1894)
!1894 = distinct !DILexicalBlock(scope: !101, file: !42, line: 890, column: 5)
!1895 = !DILocation(line: 1147, column: 12, scope: !1881, inlinedAt: !1893)
!1896 = !DILocation(line: 890, column: 5, scope: !1894)
!1897 = !DILocation(line: 0, scope: !1199, inlinedAt: !1898)
!1898 = distinct !DILocation(line: 890, column: 5, scope: !1894)
!1899 = !DILocation(line: 0, scope: !1104, inlinedAt: !1900)
!1900 = distinct !DILocation(line: 735, column: 9, scope: !1199, inlinedAt: !1898)
!1901 = !DILocation(line: 544, column: 20, scope: !1104, inlinedAt: !1900)
!1902 = !DILocation(line: 545, column: 10, scope: !1119, inlinedAt: !1900)
!1903 = !DILocation(line: 545, column: 9, scope: !1119, inlinedAt: !1900)
!1904 = !DILocation(line: 546, column: 9, scope: !1104, inlinedAt: !1900)
!1905 = !DILocation(line: 737, column: 8, scope: !1199, inlinedAt: !1898)
!1906 = !DILocation(line: 737, column: 13, scope: !1199, inlinedAt: !1898)
!1907 = !DILocation(line: 546, column: 11, scope: !1104, inlinedAt: !1900)
!1908 = !DILocation(line: 890, column: 5, scope: !1909)
!1909 = distinct !DILexicalBlock(scope: !1894, file: !42, line: 890, column: 5)
!1910 = !{!1124, !1125, i64 0}
!1911 = !DILocalVariable(name: "ptr", arg: 1, scope: !1912, file: !1882, line: 1105, type: !55)
!1912 = distinct !DISubprogram(name: "rbimpl_atomic_ptr_cas", scope: !1882, file: !1882, line: 1105, type: !1913, scopeLine: 1106, flags: DIFlagArtificial | DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !1915)
!1913 = !DISubroutineType(types: !1914)
!1914 = !{!32, !55, !380, !380, !31, !31}
!1915 = !{!1911, !1916, !1917, !1918, !1919, !1920, !1921, !1922, !1924}
!1916 = !DILocalVariable(name: "oldval", arg: 2, scope: !1912, file: !1882, line: 1105, type: !380)
!1917 = !DILocalVariable(name: "newval", arg: 3, scope: !1912, file: !1882, line: 1105, type: !380)
!1918 = !DILocalVariable(name: "success_memorder", arg: 4, scope: !1912, file: !1882, line: 1105, type: !31)
!1919 = !DILocalVariable(name: "failure_memorder", arg: 5, scope: !1912, file: !1882, line: 1105, type: !31)
!1920 = !DILocalVariable(name: "snew", scope: !1912, file: !1882, line: 1128, type: !375)
!1921 = !DILocalVariable(name: "sold", scope: !1912, file: !1882, line: 1129, type: !375)
!1922 = !DILocalVariable(name: "sptr", scope: !1912, file: !1882, line: 1130, type: !1923)
!1923 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !59)
!1924 = !DILocalVariable(name: "sret", scope: !1912, file: !1882, line: 1131, type: !375)
!1925 = !DILocation(line: 0, scope: !1912, inlinedAt: !1926)
!1926 = distinct !DILocation(line: 890, column: 5, scope: !1909)
!1927 = !DILocation(line: 1128, column: 25, scope: !1912, inlinedAt: !1926)
!1928 = !DILocalVariable(name: "ptr", arg: 1, scope: !1929, file: !1882, line: 1045, type: !59)
!1929 = distinct !DISubprogram(name: "rbimpl_atomic_size_cas", scope: !1882, file: !1882, line: 1045, type: !1930, scopeLine: 1046, flags: DIFlagArtificial | DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !1932)
!1930 = !DISubroutineType(types: !1931)
!1931 = !{!56, !59, !56, !56, !31, !31}
!1932 = !{!1928, !1933, !1934, !1935, !1936}
!1933 = !DILocalVariable(name: "oldval", arg: 2, scope: !1929, file: !1882, line: 1045, type: !56)
!1934 = !DILocalVariable(name: "newval", arg: 3, scope: !1929, file: !1882, line: 1045, type: !56)
!1935 = !DILocalVariable(name: "success_memorder", arg: 4, scope: !1929, file: !1882, line: 1045, type: !31)
!1936 = !DILocalVariable(name: "failure_memorder", arg: 5, scope: !1929, file: !1882, line: 1045, type: !31)
!1937 = !DILocation(line: 0, scope: !1929, inlinedAt: !1938)
!1938 = distinct !DILocation(line: 1131, column: 25, scope: !1912, inlinedAt: !1926)
!1939 = !DILocation(line: 1052, column: 5, scope: !1929, inlinedAt: !1938)
!1940 = !DILocation(line: 890, column: 5, scope: !1941)
!1941 = distinct !DILexicalBlock(scope: !101, file: !42, line: 890, column: 5)
!1942 = !{!"branch_weights", !"expected", i32 2142904641, i32 4579007}
!1943 = !DILocation(line: 0, scope: !1239, inlinedAt: !1944)
!1944 = distinct !DILocation(line: 890, column: 5, scope: !1945)
!1945 = distinct !DILexicalBlock(scope: !1946, file: !42, line: 890, column: 5)
!1946 = distinct !DILexicalBlock(scope: !1941, file: !42, line: 890, column: 5)
!1947 = !DILocation(line: 557, column: 9, scope: !1248, inlinedAt: !1944)
!1948 = !DILocation(line: 1052, column: 5, scope: !1929, inlinedAt: !1949)
!1949 = !DILocation(line: 1131, column: 25, scope: !1912, inlinedAt: !1866)
!1950 = !DILocation(line: 1132, column: 12, scope: !1912, inlinedAt: !1866)
!1951 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !1866)
!1952 = !DILocation(line: 892, column: 15, scope: !1953)
!1953 = distinct !DILexicalBlock(scope: !106, file: !42, line: 892, column: 13)
!1954 = !DILocation(line: 893, column: 18, scope: !1955)
!1955 = distinct !DILexicalBlock(scope: !1953, file: !42, line: 892, column: 20)
!1956 = !DILocation(line: 0, scope: !1239, inlinedAt: !1957)
!1957 = distinct !DILocation(line: 894, column: 13, scope: !1955)
!1958 = !DILocation(line: 557, column: 9, scope: !1248, inlinedAt: !1957)
!1959 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !1957)
!1960 = !DILocation(line: 896, column: 18, scope: !1961)
!1961 = distinct !DILexicalBlock(scope: !1955, file: !42, line: 896, column: 17)
!1962 = !DILocation(line: 896, column: 17, scope: !1961)
!1963 = !DILocation(line: 898, column: 17, scope: !1964)
!1964 = distinct !DILexicalBlock(scope: !106, file: !42, line: 898, column: 13)
!1965 = !DILocation(line: 898, column: 13, scope: !1964)
!1966 = !DILocation(line: 0, scope: !1881, inlinedAt: !1967)
!1967 = distinct !DILocation(line: 900, column: 9, scope: !105)
!1968 = !DILocation(line: 1147, column: 12, scope: !1881, inlinedAt: !1967)
!1969 = !DILocation(line: 900, column: 9, scope: !105)
!1970 = !DILocation(line: 0, scope: !104)
!1971 = !DILocation(line: 0, scope: !1881, inlinedAt: !1972)
!1972 = distinct !DILocation(line: 900, column: 9, scope: !1973)
!1973 = distinct !DILexicalBlock(scope: !104, file: !42, line: 900, column: 9)
!1974 = !DILocation(line: 1147, column: 12, scope: !1881, inlinedAt: !1972)
!1975 = !DILocation(line: 900, column: 9, scope: !1973)
!1976 = !DILocation(line: 900, column: 9, scope: !1977)
!1977 = distinct !DILexicalBlock(scope: !1973, file: !42, line: 900, column: 9)
!1978 = !DILocation(line: 0, scope: !1912, inlinedAt: !1979)
!1979 = distinct !DILocation(line: 900, column: 9, scope: !1977)
!1980 = !DILocation(line: 1128, column: 25, scope: !1912, inlinedAt: !1979)
!1981 = !DILocation(line: 0, scope: !1929, inlinedAt: !1982)
!1982 = distinct !DILocation(line: 1131, column: 25, scope: !1912, inlinedAt: !1979)
!1983 = !DILocation(line: 1052, column: 5, scope: !1929, inlinedAt: !1982)
!1984 = !DILocation(line: 900, column: 9, scope: !1985)
!1985 = distinct !DILexicalBlock(scope: !104, file: !42, line: 900, column: 9)
!1986 = !DILocation(line: 0, scope: !1239, inlinedAt: !1987)
!1987 = distinct !DILocation(line: 900, column: 9, scope: !1988)
!1988 = distinct !DILexicalBlock(scope: !1989, file: !42, line: 900, column: 9)
!1989 = distinct !DILexicalBlock(scope: !1985, file: !42, line: 900, column: 9)
!1990 = !DILocation(line: 557, column: 9, scope: !1248, inlinedAt: !1987)
!1991 = !DILocation(line: 904, column: 1, scope: !90)
!1992 = distinct !DISubprogram(name: "mult", scope: !42, file: !42, line: 745, type: !1993, scopeLine: 746, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !1995)
!1993 = !DISubroutineType(types: !1994)
!1994 = !{!40, !40, !40}
!1995 = !{!1996, !1997, !1998, !1999, !2000, !2001, !2002, !2003, !2004, !2005, !2006, !2007, !2008, !2009, !2010, !2011, !2012}
!1996 = !DILocalVariable(name: "a", arg: 1, scope: !1992, file: !42, line: 745, type: !40)
!1997 = !DILocalVariable(name: "b", arg: 2, scope: !1992, file: !42, line: 745, type: !40)
!1998 = !DILocalVariable(name: "c", scope: !1992, file: !42, line: 747, type: !40)
!1999 = !DILocalVariable(name: "k", scope: !1992, file: !42, line: 748, type: !31)
!2000 = !DILocalVariable(name: "wa", scope: !1992, file: !42, line: 748, type: !31)
!2001 = !DILocalVariable(name: "wb", scope: !1992, file: !42, line: 748, type: !31)
!2002 = !DILocalVariable(name: "wc", scope: !1992, file: !42, line: 748, type: !31)
!2003 = !DILocalVariable(name: "x", scope: !1992, file: !42, line: 749, type: !1295)
!2004 = !DILocalVariable(name: "xa", scope: !1992, file: !42, line: 749, type: !1295)
!2005 = !DILocalVariable(name: "xae", scope: !1992, file: !42, line: 749, type: !1295)
!2006 = !DILocalVariable(name: "xb", scope: !1992, file: !42, line: 749, type: !1295)
!2007 = !DILocalVariable(name: "xbe", scope: !1992, file: !42, line: 749, type: !1295)
!2008 = !DILocalVariable(name: "xc", scope: !1992, file: !42, line: 749, type: !1295)
!2009 = !DILocalVariable(name: "xc0", scope: !1992, file: !42, line: 749, type: !1295)
!2010 = !DILocalVariable(name: "y", scope: !1992, file: !42, line: 750, type: !7)
!2011 = !DILocalVariable(name: "carry", scope: !1992, file: !42, line: 752, type: !61)
!2012 = !DILocalVariable(name: "z", scope: !1992, file: !42, line: 752, type: !61)
!2013 = !DILocation(line: 0, scope: !1992)
!2014 = !DILocation(line: 760, column: 9, scope: !2015)
!2015 = distinct !DILexicalBlock(scope: !1992, file: !42, line: 760, column: 9)
!2016 = !DILocation(line: 760, column: 20, scope: !2015)
!2017 = !DILocation(line: 760, column: 23, scope: !2015)
!2018 = !DILocation(line: 0, scope: !1104, inlinedAt: !2019)
!2019 = distinct !DILocation(line: 761, column: 13, scope: !2020)
!2020 = distinct !DILexicalBlock(scope: !2015, file: !42, line: 760, column: 35)
!2021 = !DILocation(line: 544, column: 20, scope: !1104, inlinedAt: !2019)
!2022 = !DILocation(line: 545, column: 10, scope: !1119, inlinedAt: !2019)
!2023 = !DILocation(line: 545, column: 9, scope: !1119, inlinedAt: !2019)
!2024 = !DILocation(line: 546, column: 9, scope: !1104, inlinedAt: !2019)
!2025 = !DILocation(line: 546, column: 11, scope: !1104, inlinedAt: !2019)
!2026 = !DILocation(line: 764, column: 12, scope: !2020)
!2027 = !DILocation(line: 764, column: 17, scope: !2020)
!2028 = !DILocation(line: 765, column: 9, scope: !2020)
!2029 = !DILocation(line: 768, column: 12, scope: !2030)
!2030 = distinct !DILexicalBlock(scope: !1992, file: !42, line: 768, column: 9)
!2031 = !DILocation(line: 768, column: 16, scope: !2030)
!2032 = !DILocation(line: 773, column: 12, scope: !1992)
!2033 = !DILocation(line: 774, column: 13, scope: !1992)
!2034 = !DILocation(line: 775, column: 13, scope: !1992)
!2035 = !DILocation(line: 776, column: 13, scope: !1992)
!2036 = !DILocation(line: 777, column: 17, scope: !2037)
!2037 = distinct !DILexicalBlock(scope: !1992, file: !42, line: 777, column: 9)
!2038 = !DILocation(line: 777, column: 12, scope: !2037)
!2039 = !DILocation(line: 0, scope: !1104, inlinedAt: !2040)
!2040 = distinct !DILocation(line: 779, column: 9, scope: !1992)
!2041 = !DILocation(line: 543, column: 11, scope: !1104, inlinedAt: !2040)
!2042 = !DILocation(line: 544, column: 46, scope: !1104, inlinedAt: !2040)
!2043 = !DILocation(line: 544, column: 44, scope: !1104, inlinedAt: !2040)
!2044 = !DILocation(line: 544, column: 49, scope: !1104, inlinedAt: !2040)
!2045 = !DILocation(line: 544, column: 42, scope: !1104, inlinedAt: !2040)
!2046 = !DILocation(line: 544, column: 20, scope: !1104, inlinedAt: !2040)
!2047 = !DILocation(line: 545, column: 10, scope: !1119, inlinedAt: !2040)
!2048 = !DILocation(line: 545, column: 9, scope: !1119, inlinedAt: !2040)
!2049 = !DILocation(line: 546, column: 9, scope: !1104, inlinedAt: !2040)
!2050 = !DILocation(line: 546, column: 11, scope: !1104, inlinedAt: !2040)
!2051 = !DILocation(line: 547, column: 9, scope: !1104, inlinedAt: !2040)
!2052 = !DILocation(line: 547, column: 16, scope: !1104, inlinedAt: !2040)
!2053 = !DILocation(line: 548, column: 20, scope: !1104, inlinedAt: !2040)
!2054 = !DILocation(line: 548, column: 9, scope: !1104, inlinedAt: !2040)
!2055 = !DILocation(line: 548, column: 14, scope: !1104, inlinedAt: !2040)
!2056 = !DILocation(line: 781, column: 17, scope: !2057)
!2057 = distinct !DILexicalBlock(scope: !1992, file: !42, line: 781, column: 5)
!2058 = !DILocation(line: 781, column: 27, scope: !2057)
!2059 = !DILocation(line: 781, column: 35, scope: !2060)
!2060 = distinct !DILexicalBlock(scope: !2057, file: !42, line: 781, column: 5)
!2061 = !DILocation(line: 781, column: 5, scope: !2057)
!2062 = !DILocation(line: 782, column: 12, scope: !2060)
!2063 = !DILocation(line: 783, column: 13, scope: !1992)
!2064 = !DILocation(line: 784, column: 14, scope: !1992)
!2065 = !DILocation(line: 785, column: 13, scope: !1992)
!2066 = !DILocation(line: 786, column: 14, scope: !1992)
!2067 = !DILocation(line: 789, column: 15, scope: !2068)
!2068 = distinct !DILexicalBlock(scope: !2069, file: !42, line: 789, column: 5)
!2069 = distinct !DILexicalBlock(scope: !1992, file: !42, line: 789, column: 5)
!2070 = !DILocation(line: 789, column: 5, scope: !2069)
!2071 = !DILocation(line: 849, column: 40, scope: !2072)
!2072 = distinct !DILexicalBlock(scope: !2073, file: !42, line: 849, column: 5)
!2073 = distinct !DILexicalBlock(scope: !1992, file: !42, line: 849, column: 5)
!2074 = !DILocation(line: 849, column: 44, scope: !2072)
!2075 = !DILocation(line: 790, column: 21, scope: !2076)
!2076 = distinct !DILexicalBlock(scope: !2077, file: !42, line: 790, column: 13)
!2077 = distinct !DILexicalBlock(scope: !2068, file: !42, line: 789, column: 29)
!2078 = !DILocation(line: 790, column: 18, scope: !2076)
!2079 = !DILocation(line: 790, column: 25, scope: !2076)
!2080 = !DILocation(line: 794, column: 13, scope: !2081)
!2081 = distinct !DILexicalBlock(scope: !2076, file: !42, line: 790, column: 31)
!2082 = !DILocation(line: 0, scope: !2081)
!2083 = !DILocation(line: 795, column: 23, scope: !2084)
!2084 = distinct !DILexicalBlock(scope: !2081, file: !42, line: 794, column: 16)
!2085 = !DILocation(line: 795, column: 21, scope: !2084)
!2086 = !DILocation(line: 795, column: 26, scope: !2084)
!2087 = !DILocation(line: 795, column: 40, scope: !2084)
!2088 = !DILocation(line: 795, column: 38, scope: !2084)
!2089 = !DILocation(line: 795, column: 44, scope: !2084)
!2090 = !DILocation(line: 796, column: 27, scope: !2084)
!2091 = !DILocation(line: 797, column: 25, scope: !2084)
!2092 = !DILocation(line: 797, column: 20, scope: !2084)
!2093 = !DILocation(line: 797, column: 23, scope: !2084)
!2094 = !DILocation(line: 798, column: 24, scope: !2081)
!2095 = !DILocation(line: 798, column: 13, scope: !2084)
!2096 = distinct !{!2096, !2080, !2097, !193}
!2097 = !DILocation(line: 798, column: 29, scope: !2081)
!2098 = !DILocation(line: 799, column: 19, scope: !2081)
!2099 = !DILocation(line: 799, column: 17, scope: !2081)
!2100 = !DILocation(line: 800, column: 9, scope: !2081)
!2101 = !DILocation(line: 789, column: 25, scope: !2068)
!2102 = distinct !{!2102, !2070, !2103, !193}
!2103 = !DILocation(line: 801, column: 5, scope: !2069)
!2104 = !DILocation(line: 849, column: 49, scope: !2072)
!2105 = !DILocation(line: 849, column: 48, scope: !2072)
!2106 = !DILocation(line: 849, column: 47, scope: !2072)
!2107 = !DILocation(line: 849, column: 5, scope: !2073)
!2108 = !DILocation(line: 849, column: 55, scope: !2072)
!2109 = distinct !{!2109, !2107, !2110, !193}
!2110 = !DILocation(line: 849, column: 61, scope: !2073)
!2111 = !DILocation(line: 850, column: 12, scope: !1992)
!2112 = !DILocation(line: 851, column: 5, scope: !1992)
!2113 = !DILocation(line: 852, column: 1, scope: !1992)
!2114 = distinct !DISubprogram(name: "lshift", scope: !42, file: !42, line: 907, type: !91, scopeLine: 908, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !2115)
!2115 = !{!2116, !2117, !2118, !2119, !2120, !2121, !2122, !2123, !2124, !2125, !2126}
!2116 = !DILocalVariable(name: "b", arg: 1, scope: !2114, file: !42, line: 907, type: !40)
!2117 = !DILocalVariable(name: "k", arg: 2, scope: !2114, file: !42, line: 907, type: !31)
!2118 = !DILocalVariable(name: "i", scope: !2114, file: !42, line: 909, type: !31)
!2119 = !DILocalVariable(name: "k1", scope: !2114, file: !42, line: 909, type: !31)
!2120 = !DILocalVariable(name: "n", scope: !2114, file: !42, line: 909, type: !31)
!2121 = !DILocalVariable(name: "n1", scope: !2114, file: !42, line: 909, type: !31)
!2122 = !DILocalVariable(name: "b1", scope: !2114, file: !42, line: 910, type: !40)
!2123 = !DILocalVariable(name: "x", scope: !2114, file: !42, line: 911, type: !1295)
!2124 = !DILocalVariable(name: "x1", scope: !2114, file: !42, line: 911, type: !1295)
!2125 = !DILocalVariable(name: "xe", scope: !2114, file: !42, line: 911, type: !1295)
!2126 = !DILocalVariable(name: "z", scope: !2114, file: !42, line: 911, type: !7)
!2127 = !DILocation(line: 0, scope: !2114)
!2128 = !DILocation(line: 913, column: 15, scope: !2129)
!2129 = distinct !DILexicalBlock(scope: !2114, file: !42, line: 913, column: 9)
!2130 = !DILocation(line: 916, column: 11, scope: !2114)
!2131 = !DILocation(line: 920, column: 13, scope: !2114)
!2132 = !DILocation(line: 921, column: 12, scope: !2114)
!2133 = !DILocation(line: 921, column: 21, scope: !2114)
!2134 = !DILocation(line: 922, column: 17, scope: !2135)
!2135 = distinct !DILexicalBlock(scope: !2114, file: !42, line: 922, column: 5)
!2136 = !DILocation(line: 922, column: 28, scope: !2137)
!2137 = distinct !DILexicalBlock(scope: !2135, file: !42, line: 922, column: 5)
!2138 = !DILocation(line: 922, column: 5, scope: !2135)
!2139 = !DILocation(line: 923, column: 11, scope: !2137)
!2140 = !DILocation(line: 922, column: 35, scope: !2137)
!2141 = distinct !{!2141, !2138, !2142, !193}
!2142 = !DILocation(line: 923, column: 11, scope: !2135)
!2143 = !DILocation(line: 0, scope: !1104, inlinedAt: !2144)
!2144 = distinct !DILocation(line: 924, column: 10, scope: !2114)
!2145 = !DILocation(line: 543, column: 11, scope: !1104, inlinedAt: !2144)
!2146 = !DILocation(line: 544, column: 46, scope: !1104, inlinedAt: !2144)
!2147 = !DILocation(line: 544, column: 44, scope: !1104, inlinedAt: !2144)
!2148 = !DILocation(line: 544, column: 49, scope: !1104, inlinedAt: !2144)
!2149 = !DILocation(line: 544, column: 42, scope: !1104, inlinedAt: !2144)
!2150 = !DILocation(line: 544, column: 20, scope: !1104, inlinedAt: !2144)
!2151 = !DILocation(line: 545, column: 10, scope: !1119, inlinedAt: !2144)
!2152 = !DILocation(line: 545, column: 9, scope: !1119, inlinedAt: !2144)
!2153 = !DILocation(line: 546, column: 9, scope: !1104, inlinedAt: !2144)
!2154 = !DILocation(line: 546, column: 11, scope: !1104, inlinedAt: !2144)
!2155 = !DILocation(line: 547, column: 9, scope: !1104, inlinedAt: !2144)
!2156 = !DILocation(line: 547, column: 16, scope: !1104, inlinedAt: !2144)
!2157 = !DILocation(line: 548, column: 20, scope: !1104, inlinedAt: !2144)
!2158 = !DILocation(line: 548, column: 9, scope: !1104, inlinedAt: !2144)
!2159 = !DILocation(line: 548, column: 14, scope: !1104, inlinedAt: !2144)
!2160 = !DILocation(line: 929, column: 14, scope: !2114)
!2161 = !DILocation(line: 930, column: 19, scope: !2162)
!2162 = distinct !DILexicalBlock(scope: !2163, file: !42, line: 930, column: 5)
!2163 = distinct !DILexicalBlock(scope: !2114, file: !42, line: 930, column: 5)
!2164 = !DILocation(line: 930, column: 5, scope: !2163)
!2165 = !DILocation(line: 931, column: 15, scope: !2162)
!2166 = !DILocation(line: 933, column: 12, scope: !2114)
!2167 = !DILocation(line: 935, column: 11, scope: !2168)
!2168 = distinct !DILexicalBlock(scope: !2114, file: !42, line: 935, column: 9)
!2169 = !DILocation(line: 958, column: 9, scope: !2168)
!2170 = !DILocation(line: 959, column: 19, scope: !2171)
!2171 = distinct !DILexicalBlock(scope: !2168, file: !42, line: 958, column: 12)
!2172 = !DILocation(line: 961, column: 9, scope: !2114)
!2173 = !DILocation(line: 936, column: 17, scope: !2174)
!2174 = distinct !DILexicalBlock(scope: !2168, file: !42, line: 935, column: 20)
!2175 = !DILocation(line: 938, column: 9, scope: !2174)
!2176 = !DILocation(line: 0, scope: !2174)
!2177 = !DILocation(line: 939, column: 21, scope: !2178)
!2178 = distinct !DILexicalBlock(scope: !2174, file: !42, line: 938, column: 12)
!2179 = !DILocation(line: 939, column: 24, scope: !2178)
!2180 = !DILocation(line: 939, column: 29, scope: !2178)
!2181 = !DILocation(line: 939, column: 16, scope: !2178)
!2182 = !DILocation(line: 939, column: 19, scope: !2178)
!2183 = !DILocation(line: 940, column: 19, scope: !2178)
!2184 = !DILocation(line: 940, column: 22, scope: !2178)
!2185 = !DILocation(line: 941, column: 20, scope: !2174)
!2186 = !DILocation(line: 941, column: 9, scope: !2178)
!2187 = distinct !{!2187, !2175, !2188, !193}
!2188 = !DILocation(line: 941, column: 24, scope: !2174)
!2189 = !DILocation(line: 942, column: 18, scope: !2190)
!2190 = distinct !DILexicalBlock(scope: !2174, file: !42, line: 942, column: 13)
!2191 = !DILocation(line: 942, column: 23, scope: !2190)
!2192 = !DILocation(line: 961, column: 13, scope: !2114)
!2193 = !DILocation(line: 0, scope: !1239, inlinedAt: !2194)
!2194 = distinct !DILocation(line: 962, column: 5, scope: !2114)
!2195 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !2194)
!2196 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !2127)
!2197 = !DILocation(line: 964, column: 1, scope: !2114)
!2198 = distinct !DISubprogram(name: "diff", scope: !42, file: !42, line: 997, type: !1993, scopeLine: 998, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !2199)
!2199 = !{!2200, !2201, !2202, !2203, !2204, !2205, !2206, !2207, !2208, !2209, !2210, !2211, !2212}
!2200 = !DILocalVariable(name: "a", arg: 1, scope: !2198, file: !42, line: 997, type: !40)
!2201 = !DILocalVariable(name: "b", arg: 2, scope: !2198, file: !42, line: 997, type: !40)
!2202 = !DILocalVariable(name: "c", scope: !2198, file: !42, line: 999, type: !40)
!2203 = !DILocalVariable(name: "i", scope: !2198, file: !42, line: 1000, type: !31)
!2204 = !DILocalVariable(name: "wa", scope: !2198, file: !42, line: 1000, type: !31)
!2205 = !DILocalVariable(name: "wb", scope: !2198, file: !42, line: 1000, type: !31)
!2206 = !DILocalVariable(name: "xa", scope: !2198, file: !42, line: 1001, type: !1295)
!2207 = !DILocalVariable(name: "xae", scope: !2198, file: !42, line: 1001, type: !1295)
!2208 = !DILocalVariable(name: "xb", scope: !2198, file: !42, line: 1001, type: !1295)
!2209 = !DILocalVariable(name: "xbe", scope: !2198, file: !42, line: 1001, type: !1295)
!2210 = !DILocalVariable(name: "xc", scope: !2198, file: !42, line: 1001, type: !1295)
!2211 = !DILocalVariable(name: "borrow", scope: !2198, file: !42, line: 1003, type: !61)
!2212 = !DILocalVariable(name: "y", scope: !2198, file: !42, line: 1003, type: !61)
!2213 = !DILocation(line: 0, scope: !2198)
!2214 = !DILocation(line: 0, scope: !1289, inlinedAt: !2215)
!2215 = distinct !DILocation(line: 1011, column: 9, scope: !2198)
!2216 = !DILocation(line: 972, column: 12, scope: !1289, inlinedAt: !2215)
!2217 = !DILocation(line: 973, column: 12, scope: !1289, inlinedAt: !2215)
!2218 = !DILocation(line: 980, column: 11, scope: !1306, inlinedAt: !2215)
!2219 = !DILocation(line: 982, column: 14, scope: !1289, inlinedAt: !2215)
!2220 = !DILocation(line: 983, column: 14, scope: !1289, inlinedAt: !2215)
!2221 = !DILocation(line: 984, column: 14, scope: !1289, inlinedAt: !2215)
!2222 = !DILocation(line: 985, column: 14, scope: !1289, inlinedAt: !2215)
!2223 = !DILocation(line: 986, column: 5, scope: !1289, inlinedAt: !2215)
!2224 = !DILocation(line: 987, column: 14, scope: !1313, inlinedAt: !2215)
!2225 = !DILocation(line: 987, column: 13, scope: !1313, inlinedAt: !2215)
!2226 = !DILocation(line: 987, column: 23, scope: !1313, inlinedAt: !2215)
!2227 = !DILocation(line: 987, column: 22, scope: !1313, inlinedAt: !2215)
!2228 = !DILocation(line: 987, column: 19, scope: !1313, inlinedAt: !2215)
!2229 = !DILocation(line: 988, column: 24, scope: !1313, inlinedAt: !2215)
!2230 = !DILocation(line: 988, column: 20, scope: !1313, inlinedAt: !2215)
!2231 = !DILocation(line: 988, column: 13, scope: !1313, inlinedAt: !2215)
!2232 = !DILocation(line: 989, column: 16, scope: !1324, inlinedAt: !2215)
!2233 = !DILocation(line: 0, scope: !1104, inlinedAt: !2234)
!2234 = distinct !DILocation(line: 1013, column: 13, scope: !2235)
!2235 = distinct !DILexicalBlock(scope: !2236, file: !42, line: 1012, column: 13)
!2236 = distinct !DILexicalBlock(scope: !2198, file: !42, line: 1012, column: 9)
!2237 = !DILocation(line: 544, column: 20, scope: !1104, inlinedAt: !2234)
!2238 = !DILocation(line: 545, column: 10, scope: !1119, inlinedAt: !2234)
!2239 = !DILocation(line: 545, column: 9, scope: !1119, inlinedAt: !2234)
!2240 = !DILocation(line: 546, column: 9, scope: !1104, inlinedAt: !2234)
!2241 = !DILocation(line: 546, column: 11, scope: !1104, inlinedAt: !2234)
!2242 = !DILocation(line: 1016, column: 12, scope: !2235)
!2243 = !DILocation(line: 1016, column: 17, scope: !2235)
!2244 = !DILocation(line: 1017, column: 9, scope: !2235)
!2245 = !DILocation(line: 1019, column: 11, scope: !2246)
!2246 = distinct !DILexicalBlock(scope: !2198, file: !42, line: 1019, column: 9)
!2247 = !DILocation(line: 1027, column: 19, scope: !2198)
!2248 = !DILocation(line: 0, scope: !1104, inlinedAt: !2249)
!2249 = distinct !DILocation(line: 1027, column: 9, scope: !2198)
!2250 = !DILocation(line: 543, column: 11, scope: !1104, inlinedAt: !2249)
!2251 = !DILocation(line: 544, column: 46, scope: !1104, inlinedAt: !2249)
!2252 = !DILocation(line: 544, column: 44, scope: !1104, inlinedAt: !2249)
!2253 = !DILocation(line: 544, column: 49, scope: !1104, inlinedAt: !2249)
!2254 = !DILocation(line: 544, column: 42, scope: !1104, inlinedAt: !2249)
!2255 = !DILocation(line: 544, column: 20, scope: !1104, inlinedAt: !2249)
!2256 = !DILocation(line: 545, column: 10, scope: !1119, inlinedAt: !2249)
!2257 = !DILocation(line: 545, column: 9, scope: !1119, inlinedAt: !2249)
!2258 = !DILocation(line: 546, column: 9, scope: !1104, inlinedAt: !2249)
!2259 = !DILocation(line: 546, column: 11, scope: !1104, inlinedAt: !2249)
!2260 = !DILocation(line: 547, column: 9, scope: !1104, inlinedAt: !2249)
!2261 = !DILocation(line: 547, column: 16, scope: !1104, inlinedAt: !2249)
!2262 = !DILocation(line: 548, column: 20, scope: !1104, inlinedAt: !2249)
!2263 = !DILocation(line: 548, column: 24, scope: !1104, inlinedAt: !2249)
!2264 = !DILocation(line: 1029, column: 8, scope: !2198)
!2265 = !DILocation(line: 1029, column: 13, scope: !2198)
!2266 = !DILocation(line: 1030, column: 13, scope: !2198)
!2267 = !DILocation(line: 1031, column: 13, scope: !2198)
!2268 = !DILocation(line: 1033, column: 13, scope: !2198)
!2269 = !DILocation(line: 1034, column: 13, scope: !2198)
!2270 = !DILocation(line: 1035, column: 14, scope: !2198)
!2271 = !DILocation(line: 1036, column: 13, scope: !2198)
!2272 = !DILocation(line: 1039, column: 5, scope: !2198)
!2273 = !DILocation(line: 1040, column: 24, scope: !2274)
!2274 = distinct !DILexicalBlock(scope: !2198, file: !42, line: 1039, column: 8)
!2275 = !DILocation(line: 1040, column: 21, scope: !2274)
!2276 = !DILocation(line: 1040, column: 13, scope: !2274)
!2277 = !DILocation(line: 1040, column: 32, scope: !2274)
!2278 = !DILocation(line: 1040, column: 29, scope: !2274)
!2279 = !DILocation(line: 1040, column: 35, scope: !2274)
!2280 = !DILocation(line: 1041, column: 20, scope: !2274)
!2281 = !DILocation(line: 1041, column: 26, scope: !2274)
!2282 = !DILocation(line: 1042, column: 17, scope: !2274)
!2283 = !DILocation(line: 1042, column: 12, scope: !2274)
!2284 = !DILocation(line: 1042, column: 15, scope: !2274)
!2285 = !DILocation(line: 1043, column: 17, scope: !2198)
!2286 = !DILocation(line: 1043, column: 5, scope: !2274)
!2287 = distinct !{!2287, !2272, !2288, !193}
!2288 = !DILocation(line: 1043, column: 22, scope: !2198)
!2289 = !DILocation(line: 1032, column: 14, scope: !2198)
!2290 = !DILocation(line: 1044, column: 15, scope: !2198)
!2291 = !DILocation(line: 1044, column: 5, scope: !2198)
!2292 = !DILocation(line: 1045, column: 16, scope: !2293)
!2293 = distinct !DILexicalBlock(scope: !2198, file: !42, line: 1044, column: 22)
!2294 = !DILocation(line: 1045, column: 13, scope: !2293)
!2295 = !DILocation(line: 1045, column: 19, scope: !2293)
!2296 = !DILocation(line: 1046, column: 20, scope: !2293)
!2297 = !DILocation(line: 1046, column: 26, scope: !2293)
!2298 = !DILocation(line: 1047, column: 17, scope: !2293)
!2299 = !DILocation(line: 1047, column: 12, scope: !2293)
!2300 = !DILocation(line: 1047, column: 15, scope: !2293)
!2301 = distinct !{!2301, !2291, !2302, !193}
!2302 = !DILocation(line: 1048, column: 5, scope: !2198)
!2303 = !DILocation(line: 1078, column: 5, scope: !2198)
!2304 = !DILocation(line: 1078, column: 14, scope: !2198)
!2305 = !DILocation(line: 1078, column: 13, scope: !2198)
!2306 = !DILocation(line: 1078, column: 12, scope: !2198)
!2307 = !DILocation(line: 1079, column: 11, scope: !2198)
!2308 = distinct !{!2308, !2303, !2307, !193}
!2309 = !DILocation(line: 1080, column: 12, scope: !2198)
!2310 = !DILocation(line: 1081, column: 5, scope: !2198)
!2311 = !DILocation(line: 1082, column: 1, scope: !2198)
!2312 = distinct !DISubprogram(name: "ruby_dtoa", scope: !42, file: !42, line: 2642, type: !2313, scopeLine: 2643, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !2315)
!2313 = !DISubroutineType(types: !2314)
!2314 = !{!27, !34, !31, !31, !157, !157, !262}
!2315 = !{!2316, !2317, !2318, !2319, !2320, !2321, !2322, !2323, !2324, !2325, !2326, !2327, !2328, !2329, !2330, !2331, !2332, !2333, !2334, !2335, !2336, !2337, !2338, !2339, !2340, !2341, !2342, !2343, !2344, !2345, !2346, !2347, !2348, !2349, !2350, !2351, !2352, !2353, !2354, !2355, !2356, !2357, !2358, !2359, !2360, !2363, !2373, !2378, !2379, !2387, !2392, !2395, !2396, !2397}
!2316 = !DILocalVariable(name: "d_", arg: 1, scope: !2312, file: !42, line: 2642, type: !34)
!2317 = !DILocalVariable(name: "mode", arg: 2, scope: !2312, file: !42, line: 2642, type: !31)
!2318 = !DILocalVariable(name: "ndigits", arg: 3, scope: !2312, file: !42, line: 2642, type: !31)
!2319 = !DILocalVariable(name: "decpt", arg: 4, scope: !2312, file: !42, line: 2642, type: !157)
!2320 = !DILocalVariable(name: "sign", arg: 5, scope: !2312, file: !42, line: 2642, type: !157)
!2321 = !DILocalVariable(name: "rve", arg: 6, scope: !2312, file: !42, line: 2642, type: !262)
!2322 = !DILocalVariable(name: "bbits", scope: !2312, file: !42, line: 2678, type: !31)
!2323 = !DILocalVariable(name: "b2", scope: !2312, file: !42, line: 2678, type: !31)
!2324 = !DILocalVariable(name: "b5", scope: !2312, file: !42, line: 2678, type: !31)
!2325 = !DILocalVariable(name: "be", scope: !2312, file: !42, line: 2678, type: !31)
!2326 = !DILocalVariable(name: "dig", scope: !2312, file: !42, line: 2678, type: !31)
!2327 = !DILocalVariable(name: "i", scope: !2312, file: !42, line: 2678, type: !31)
!2328 = !DILocalVariable(name: "ieps", scope: !2312, file: !42, line: 2678, type: !31)
!2329 = !DILocalVariable(name: "ilim", scope: !2312, file: !42, line: 2678, type: !31)
!2330 = !DILocalVariable(name: "ilim0", scope: !2312, file: !42, line: 2678, type: !31)
!2331 = !DILocalVariable(name: "ilim1", scope: !2312, file: !42, line: 2678, type: !31)
!2332 = !DILocalVariable(name: "j", scope: !2312, file: !42, line: 2679, type: !31)
!2333 = !DILocalVariable(name: "j1", scope: !2312, file: !42, line: 2679, type: !31)
!2334 = !DILocalVariable(name: "k", scope: !2312, file: !42, line: 2679, type: !31)
!2335 = !DILocalVariable(name: "k0", scope: !2312, file: !42, line: 2679, type: !31)
!2336 = !DILocalVariable(name: "k_check", scope: !2312, file: !42, line: 2679, type: !31)
!2337 = !DILocalVariable(name: "leftright", scope: !2312, file: !42, line: 2679, type: !31)
!2338 = !DILocalVariable(name: "m2", scope: !2312, file: !42, line: 2679, type: !31)
!2339 = !DILocalVariable(name: "m5", scope: !2312, file: !42, line: 2679, type: !31)
!2340 = !DILocalVariable(name: "s2", scope: !2312, file: !42, line: 2679, type: !31)
!2341 = !DILocalVariable(name: "s5", scope: !2312, file: !42, line: 2679, type: !31)
!2342 = !DILocalVariable(name: "spec_case", scope: !2312, file: !42, line: 2680, type: !31)
!2343 = !DILocalVariable(name: "try_quick", scope: !2312, file: !42, line: 2680, type: !31)
!2344 = !DILocalVariable(name: "half", scope: !2312, file: !42, line: 2680, type: !31)
!2345 = !DILocalVariable(name: "L", scope: !2312, file: !42, line: 2681, type: !31)
!2346 = !DILocalVariable(name: "denorm", scope: !2312, file: !42, line: 2683, type: !31)
!2347 = !DILocalVariable(name: "x", scope: !2312, file: !42, line: 2684, type: !7)
!2348 = !DILocalVariable(name: "b", scope: !2312, file: !42, line: 2686, type: !40)
!2349 = !DILocalVariable(name: "b1", scope: !2312, file: !42, line: 2686, type: !40)
!2350 = !DILocalVariable(name: "delta", scope: !2312, file: !42, line: 2686, type: !40)
!2351 = !DILocalVariable(name: "mlo", scope: !2312, file: !42, line: 2686, type: !40)
!2352 = !DILocalVariable(name: "mhi", scope: !2312, file: !42, line: 2686, type: !40)
!2353 = !DILocalVariable(name: "S", scope: !2312, file: !42, line: 2686, type: !40)
!2354 = !DILocalVariable(name: "ds", scope: !2312, file: !42, line: 2687, type: !34)
!2355 = !DILocalVariable(name: "d", scope: !2312, file: !42, line: 2688, type: !586)
!2356 = !DILocalVariable(name: "d2", scope: !2312, file: !42, line: 2688, type: !586)
!2357 = !DILocalVariable(name: "eps", scope: !2312, file: !42, line: 2688, type: !586)
!2358 = !DILocalVariable(name: "s", scope: !2312, file: !42, line: 2689, type: !27)
!2359 = !DILocalVariable(name: "s0", scope: !2312, file: !42, line: 2689, type: !27)
!2360 = !DILabel(scope: !2361, name: "fast_failed", file: !42, line: 2992, column: 1)
!2361 = distinct !DILexicalBlock(scope: !2362, file: !42, line: 2893, column: 54)
!2362 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 2893, column: 9)
!2363 = !DILabel(scope: !2364, name: "bump_up", file: !42, line: 3037, column: 1)
!2364 = distinct !DILexicalBlock(scope: !2365, file: !42, line: 3036, column: 65)
!2365 = distinct !DILexicalBlock(scope: !2366, file: !42, line: 3036, column: 21)
!2366 = distinct !DILexicalBlock(scope: !2367, file: !42, line: 3027, column: 28)
!2367 = distinct !DILexicalBlock(scope: !2368, file: !42, line: 3027, column: 17)
!2368 = distinct !DILexicalBlock(scope: !2369, file: !42, line: 3010, column: 43)
!2369 = distinct !DILexicalBlock(scope: !2370, file: !42, line: 3010, column: 9)
!2370 = distinct !DILexicalBlock(scope: !2371, file: !42, line: 3010, column: 9)
!2371 = distinct !DILexicalBlock(scope: !2372, file: !42, line: 3001, column: 34)
!2372 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 3001, column: 9)
!2373 = !DILabel(scope: !2374, name: "no_digits", file: !42, line: 3171, column: 1)
!2374 = distinct !DILexicalBlock(scope: !2375, file: !42, line: 3169, column: 57)
!2375 = distinct !DILexicalBlock(scope: !2376, file: !42, line: 3169, column: 13)
!2376 = distinct !DILexicalBlock(scope: !2377, file: !42, line: 3168, column: 48)
!2377 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 3168, column: 9)
!2378 = !DILabel(scope: !2376, name: "one_digit", file: !42, line: 3175, column: 1)
!2379 = !DILabel(scope: !2380, name: "accept_dig", file: !42, line: 3252, column: 1)
!2380 = distinct !DILexicalBlock(scope: !2381, file: !42, line: 3231, column: 16)
!2381 = distinct !DILexicalBlock(scope: !2382, file: !42, line: 3227, column: 17)
!2382 = distinct !DILexicalBlock(scope: !2383, file: !42, line: 3199, column: 26)
!2383 = distinct !DILexicalBlock(scope: !2384, file: !42, line: 3199, column: 9)
!2384 = distinct !DILexicalBlock(scope: !2385, file: !42, line: 3199, column: 9)
!2385 = distinct !DILexicalBlock(scope: !2386, file: !42, line: 3180, column: 20)
!2386 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 3180, column: 9)
!2387 = !DILabel(scope: !2388, name: "round_9_up", file: !42, line: 3262, column: 1)
!2388 = distinct !DILexicalBlock(scope: !2389, file: !42, line: 3261, column: 33)
!2389 = distinct !DILexicalBlock(scope: !2390, file: !42, line: 3261, column: 21)
!2390 = distinct !DILexicalBlock(scope: !2391, file: !42, line: 3256, column: 25)
!2391 = distinct !DILexicalBlock(scope: !2382, file: !42, line: 3256, column: 17)
!2392 = !DILabel(scope: !2393, name: "roundoff", file: !42, line: 3316, column: 2)
!2393 = distinct !DILexicalBlock(scope: !2394, file: !42, line: 3315, column: 41)
!2394 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 3315, column: 9)
!2395 = !DILabel(scope: !2312, name: "ret", file: !42, line: 3330, column: 1)
!2396 = !DILabel(scope: !2312, name: "ret1", file: !42, line: 3337, column: 1)
!2397 = !DILabel(scope: !2312, name: "nomem", file: !42, line: 3355, column: 3)
!2398 = distinct !DIAssignID()
!2399 = !DILocation(line: 0, scope: !2312)
!2400 = distinct !DIAssignID()
!2401 = !DILocation(line: 2678, column: 5, scope: !2312)
!2402 = !DILocation(line: 2706, column: 9, scope: !2403)
!2403 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 2706, column: 9)
!2404 = !DILocation(line: 2706, column: 18, scope: !2403)
!2405 = !DILocation(line: 0, scope: !2403)
!2406 = !DILocation(line: 2716, column: 10, scope: !2407)
!2407 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 2716, column: 9)
!2408 = !DILocation(line: 2716, column: 19, scope: !2407)
!2409 = !DILocation(line: 2716, column: 31, scope: !2407)
!2410 = !DILocation(line: 2722, column: 16, scope: !2411)
!2411 = distinct !DILexicalBlock(scope: !2407, file: !42, line: 2720, column: 5)
!2412 = !DILocation(line: 2724, column: 14, scope: !2413)
!2413 = distinct !DILexicalBlock(scope: !2411, file: !42, line: 2724, column: 13)
!2414 = !DILocation(line: 2724, column: 23, scope: !2413)
!2415 = !DILocalVariable(name: "s", arg: 1, scope: !2416, file: !42, line: 2575, type: !38)
!2416 = distinct !DISubprogram(name: "nrv_alloc", scope: !42, file: !42, line: 2575, type: !2417, scopeLine: 2576, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !2419)
!2417 = !DISubroutineType(types: !2418)
!2418 = !{!27, !38, !262, !56}
!2419 = !{!2415, !2420, !2421, !2422, !2423}
!2420 = !DILocalVariable(name: "rve", arg: 2, scope: !2416, file: !42, line: 2575, type: !262)
!2421 = !DILocalVariable(name: "n", arg: 3, scope: !2416, file: !42, line: 2575, type: !56)
!2422 = !DILocalVariable(name: "rv", scope: !2416, file: !42, line: 2577, type: !27)
!2423 = !DILocalVariable(name: "t", scope: !2416, file: !42, line: 2577, type: !27)
!2424 = !DILocation(line: 0, scope: !2416, inlinedAt: !2425)
!2425 = distinct !DILocation(line: 2725, column: 20, scope: !2413)
!2426 = !DILocation(line: 2579, column: 14, scope: !2416, inlinedAt: !2425)
!2427 = !DILocation(line: 2580, column: 10, scope: !2428, inlinedAt: !2425)
!2428 = distinct !DILexicalBlock(scope: !2416, file: !42, line: 2580, column: 9)
!2429 = !DILocation(line: 2580, column: 9, scope: !2428, inlinedAt: !2425)
!2430 = !DILocation(line: 2581, column: 16, scope: !2416, inlinedAt: !2425)
!2431 = !DILocation(line: 2581, column: 5, scope: !2416, inlinedAt: !2425)
!2432 = !DILocation(line: 2582, column: 9, scope: !2433, inlinedAt: !2425)
!2433 = distinct !DILexicalBlock(scope: !2416, file: !42, line: 2582, column: 9)
!2434 = !DILocation(line: 2583, column: 14, scope: !2433, inlinedAt: !2425)
!2435 = !DILocation(line: 2583, column: 9, scope: !2433, inlinedAt: !2425)
!2436 = !DILocation(line: 0, scope: !2416, inlinedAt: !2437)
!2437 = distinct !DILocation(line: 2727, column: 16, scope: !2411)
!2438 = !DILocation(line: 2579, column: 14, scope: !2416, inlinedAt: !2437)
!2439 = !DILocation(line: 2580, column: 10, scope: !2428, inlinedAt: !2437)
!2440 = !DILocation(line: 2580, column: 9, scope: !2428, inlinedAt: !2437)
!2441 = !DILocation(line: 2581, column: 16, scope: !2416, inlinedAt: !2437)
!2442 = !DILocation(line: 2581, column: 5, scope: !2416, inlinedAt: !2437)
!2443 = !DILocation(line: 2582, column: 9, scope: !2433, inlinedAt: !2437)
!2444 = !DILocation(line: 2583, column: 14, scope: !2433, inlinedAt: !2437)
!2445 = !DILocation(line: 2583, column: 9, scope: !2433, inlinedAt: !2437)
!2446 = !DILocation(line: 2733, column: 10, scope: !2447)
!2447 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 2733, column: 9)
!2448 = !DILocation(line: 2733, column: 9, scope: !2447)
!2449 = !DILocation(line: 2734, column: 16, scope: !2450)
!2450 = distinct !DILexicalBlock(scope: !2447, file: !42, line: 2733, column: 19)
!2451 = !DILocation(line: 0, scope: !2416, inlinedAt: !2452)
!2452 = distinct !DILocation(line: 2735, column: 16, scope: !2450)
!2453 = !DILocation(line: 2579, column: 14, scope: !2416, inlinedAt: !2452)
!2454 = !DILocation(line: 2580, column: 10, scope: !2428, inlinedAt: !2452)
!2455 = !DILocation(line: 2580, column: 9, scope: !2428, inlinedAt: !2452)
!2456 = !DILocation(line: 2581, column: 16, scope: !2416, inlinedAt: !2452)
!2457 = !DILocation(line: 2581, column: 31, scope: !2416, inlinedAt: !2452)
!2458 = !DILocation(line: 2582, column: 9, scope: !2433, inlinedAt: !2452)
!2459 = !DILocation(line: 2583, column: 14, scope: !2433, inlinedAt: !2452)
!2460 = !DILocation(line: 2583, column: 9, scope: !2433, inlinedAt: !2452)
!2461 = !DILocation(line: 2752, column: 9, scope: !2312)
!2462 = !DILocation(line: 2753, column: 10, scope: !2463)
!2463 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 2753, column: 9)
!2464 = !DILocation(line: 2753, column: 9, scope: !2463)
!2465 = !DILocation(line: 2757, column: 29, scope: !2466)
!2466 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 2757, column: 9)
!2467 = !DILocation(line: 2757, column: 43, scope: !2466)
!2468 = !DILocation(line: 2757, column: 70, scope: !2466)
!2469 = !DILocation(line: 2761, column: 19, scope: !2470)
!2470 = distinct !DILexicalBlock(scope: !2466, file: !42, line: 2757, column: 76)
!2471 = !DILocation(line: 2789, column: 11, scope: !2470)
!2472 = !DILocation(line: 2796, column: 5, scope: !2470)
!2473 = !DILocation(line: 2800, column: 13, scope: !2474)
!2474 = distinct !DILexicalBlock(scope: !2466, file: !42, line: 2797, column: 10)
!2475 = !DILocation(line: 2800, column: 21, scope: !2474)
!2476 = !DILocation(line: 2800, column: 19, scope: !2474)
!2477 = !DILocation(line: 2800, column: 24, scope: !2474)
!2478 = !DILocation(line: 2801, column: 15, scope: !2474)
!2479 = !DILocation(line: 2801, column: 13, scope: !2474)
!2480 = !DILocation(line: 2801, column: 39, scope: !2474)
!2481 = !DILocation(line: 2801, column: 32, scope: !2474)
!2482 = !DILocation(line: 2801, column: 46, scope: !2474)
!2483 = !DILocation(line: 2801, column: 61, scope: !2474)
!2484 = !DILocation(line: 2801, column: 55, scope: !2474)
!2485 = !DILocation(line: 2801, column: 44, scope: !2474)
!2486 = !DILocation(line: 2802, column: 8, scope: !2474)
!2487 = !DILocation(line: 2802, column: 24, scope: !2474)
!2488 = !DILocation(line: 2802, column: 17, scope: !2474)
!2489 = !DILocation(line: 2803, column: 20, scope: !2474)
!2490 = !DILocation(line: 2804, column: 19, scope: !2474)
!2491 = !DILocation(line: 2805, column: 11, scope: !2474)
!2492 = !DILocation(line: 0, scope: !2466)
!2493 = !DILocation(line: 2809, column: 19, scope: !2312)
!2494 = !DILocation(line: 2809, column: 43, scope: !2312)
!2495 = !DILocation(line: 2809, column: 63, scope: !2312)
!2496 = !DILocation(line: 2809, column: 61, scope: !2312)
!2497 = !DILocation(line: 2810, column: 9, scope: !2312)
!2498 = !DILocation(line: 2811, column: 12, scope: !2499)
!2499 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 2811, column: 9)
!2500 = !DILocation(line: 2811, column: 17, scope: !2499)
!2501 = !DILocation(line: 2814, column: 16, scope: !2502)
!2502 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 2814, column: 9)
!2503 = !DILocation(line: 2815, column: 23, scope: !2504)
!2504 = distinct !DILexicalBlock(scope: !2505, file: !42, line: 2815, column: 13)
!2505 = distinct !DILexicalBlock(scope: !2502, file: !42, line: 2814, column: 34)
!2506 = !DILocation(line: 2815, column: 21, scope: !2504)
!2507 = !DILocation(line: 0, scope: !2505)
!2508 = !DILocation(line: 2818, column: 5, scope: !2505)
!2509 = !DILocation(line: 2819, column: 9, scope: !2312)
!2510 = !DILocation(line: 2819, column: 19, scope: !2312)
!2511 = !DILocation(line: 2820, column: 11, scope: !2512)
!2512 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 2820, column: 9)
!2513 = !DILocation(line: 2828, column: 11, scope: !2514)
!2514 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 2828, column: 9)
!2515 = !DILocation(line: 2831, column: 12, scope: !2516)
!2516 = distinct !DILexicalBlock(scope: !2514, file: !42, line: 2828, column: 17)
!2517 = !DILocation(line: 2832, column: 5, scope: !2516)
!2518 = !DILocation(line: 2834, column: 12, scope: !2519)
!2519 = distinct !DILexicalBlock(scope: !2514, file: !42, line: 2833, column: 10)
!2520 = !DILocation(line: 2835, column: 14, scope: !2519)
!2521 = !DILocation(line: 0, scope: !2514)
!2522 = !DILocation(line: 2838, column: 18, scope: !2523)
!2523 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 2838, column: 9)
!2524 = !DILocation(line: 2849, column: 14, scope: !2525)
!2525 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 2849, column: 9)
!2526 = !DILocation(line: 2855, column: 5, scope: !2312)
!2527 = !DILocation(line: 2862, column: 9, scope: !2528)
!2528 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 2855, column: 19)
!2529 = !DILocation(line: 2865, column: 21, scope: !2530)
!2530 = distinct !DILexicalBlock(scope: !2528, file: !42, line: 2865, column: 13)
!2531 = !DILocation(line: 2868, column: 9, scope: !2528)
!2532 = !DILocation(line: 2870, column: 9, scope: !2528)
!2533 = !DILocation(line: 2873, column: 13, scope: !2534)
!2534 = distinct !DILexicalBlock(scope: !2528, file: !42, line: 2873, column: 13)
!2535 = !DILocation(line: 0, scope: !1239, inlinedAt: !2536)
!2536 = distinct !DILocation(line: 2874, column: 13, scope: !2537)
!2537 = distinct !DILexicalBlock(scope: !2534, file: !42, line: 2873, column: 42)
!2538 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !2536)
!2539 = !DILocation(line: 2875, column: 13, scope: !2537)
!2540 = !DILocation(line: 2878, column: 19, scope: !2528)
!2541 = !DILocation(line: 2879, column: 15, scope: !2542)
!2542 = distinct !DILexicalBlock(scope: !2528, file: !42, line: 2879, column: 13)
!2543 = !DILocation(line: 2881, column: 5, scope: !2528)
!2544 = !DILocation(line: 2882, column: 14, scope: !2312)
!2545 = !DILocation(line: 2883, column: 10, scope: !2546)
!2546 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 2883, column: 9)
!2547 = !DILocation(line: 2883, column: 9, scope: !2546)
!2548 = !DILocation(line: 0, scope: !1239, inlinedAt: !2549)
!2549 = distinct !DILocation(line: 2884, column: 9, scope: !2550)
!2550 = distinct !DILexicalBlock(scope: !2546, file: !42, line: 2883, column: 13)
!2551 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !2549)
!2552 = !DILocation(line: 2885, column: 9, scope: !2550)
!2553 = !DILocation(line: 2893, column: 19, scope: !2362)
!2554 = !DILocation(line: 2902, column: 15, scope: !2555)
!2555 = distinct !DILexicalBlock(scope: !2361, file: !42, line: 2902, column: 13)
!2556 = !DILocation(line: 2903, column: 24, scope: !2557)
!2557 = distinct !DILexicalBlock(scope: !2555, file: !42, line: 2902, column: 20)
!2558 = !DILocation(line: 2903, column: 18, scope: !2557)
!2559 = !DILocation(line: 2904, column: 19, scope: !2557)
!2560 = !DILocation(line: 2905, column: 19, scope: !2561)
!2561 = distinct !DILexicalBlock(scope: !2557, file: !42, line: 2905, column: 17)
!2562 = !DILocation(line: 2907, column: 19, scope: !2563)
!2563 = distinct !DILexicalBlock(scope: !2561, file: !42, line: 2905, column: 29)
!2564 = !DILocation(line: 2908, column: 25, scope: !2563)
!2565 = !DILocation(line: 2910, column: 13, scope: !2563)
!2566 = !DILocation(line: 0, scope: !2361)
!2567 = !DILocation(line: 0, scope: !2557)
!2568 = !DILocation(line: 2911, column: 13, scope: !2569)
!2569 = distinct !DILexicalBlock(scope: !2557, file: !42, line: 2911, column: 13)
!2570 = !DILocation(line: 2912, column: 23, scope: !2571)
!2571 = distinct !DILexicalBlock(scope: !2572, file: !42, line: 2912, column: 21)
!2572 = distinct !DILexicalBlock(scope: !2569, file: !42, line: 2911, column: 13)
!2573 = !DILocation(line: 2913, column: 25, scope: !2574)
!2574 = distinct !DILexicalBlock(scope: !2571, file: !42, line: 2912, column: 28)
!2575 = !DILocation(line: 2914, column: 27, scope: !2574)
!2576 = !DILocation(line: 2914, column: 24, scope: !2574)
!2577 = !DILocation(line: 2915, column: 17, scope: !2574)
!2578 = !DILocation(line: 2911, column: 25, scope: !2572)
!2579 = !DILocation(line: 2911, column: 33, scope: !2572)
!2580 = distinct !{!2580, !2568, !2581, !193}
!2581 = !DILocation(line: 2915, column: 17, scope: !2569)
!2582 = !DILocation(line: 2916, column: 21, scope: !2557)
!2583 = !DILocation(line: 2917, column: 9, scope: !2557)
!2584 = !DILocation(line: 2918, column: 28, scope: !2585)
!2585 = distinct !DILexicalBlock(scope: !2555, file: !42, line: 2918, column: 18)
!2586 = !DILocation(line: 2918, column: 24, scope: !2585)
!2587 = !DILocation(line: 2919, column: 32, scope: !2588)
!2588 = distinct !DILexicalBlock(scope: !2585, file: !42, line: 2918, column: 34)
!2589 = !DILocation(line: 2919, column: 24, scope: !2588)
!2590 = !DILocation(line: 2919, column: 21, scope: !2588)
!2591 = !DILocation(line: 2920, column: 13, scope: !2592)
!2592 = distinct !DILexicalBlock(scope: !2588, file: !42, line: 2920, column: 13)
!2593 = !DILocation(line: 2920, column: 25, scope: !2592)
!2594 = !DILocation(line: 2921, column: 23, scope: !2595)
!2595 = distinct !DILexicalBlock(scope: !2596, file: !42, line: 2921, column: 21)
!2596 = distinct !DILexicalBlock(scope: !2592, file: !42, line: 2920, column: 13)
!2597 = !DILocation(line: 2922, column: 25, scope: !2598)
!2598 = distinct !DILexicalBlock(scope: !2595, file: !42, line: 2921, column: 28)
!2599 = !DILocation(line: 2923, column: 32, scope: !2598)
!2600 = !DILocation(line: 2923, column: 29, scope: !2598)
!2601 = !DILocation(line: 2924, column: 17, scope: !2598)
!2602 = !DILocation(line: 0, scope: !2588)
!2603 = !DILocation(line: 2920, column: 36, scope: !2596)
!2604 = !DILocation(line: 2920, column: 44, scope: !2596)
!2605 = distinct !{!2605, !2591, !2606, !193}
!2606 = !DILocation(line: 2924, column: 17, scope: !2592)
!2607 = !DILocation(line: 2926, column: 21, scope: !2608)
!2608 = distinct !DILexicalBlock(scope: !2361, file: !42, line: 2926, column: 13)
!2609 = !DILocation(line: 2927, column: 23, scope: !2610)
!2610 = distinct !DILexicalBlock(scope: !2611, file: !42, line: 2927, column: 17)
!2611 = distinct !DILexicalBlock(scope: !2608, file: !42, line: 2926, column: 50)
!2612 = !DILocation(line: 2930, column: 14, scope: !2611)
!2613 = !DILocation(line: 2931, column: 21, scope: !2611)
!2614 = !DILocation(line: 2932, column: 17, scope: !2611)
!2615 = !DILocation(line: 2933, column: 9, scope: !2611)
!2616 = !DILocation(line: 2934, column: 21, scope: !2361)
!2617 = !DILocation(line: 2934, column: 34, scope: !2361)
!2618 = !DILocation(line: 2935, column: 20, scope: !2361)
!2619 = !DILocation(line: 2936, column: 18, scope: !2620)
!2620 = distinct !DILexicalBlock(scope: !2361, file: !42, line: 2936, column: 13)
!2621 = !DILocation(line: 2938, column: 21, scope: !2622)
!2622 = distinct !DILexicalBlock(scope: !2620, file: !42, line: 2936, column: 24)
!2623 = !DILocation(line: 2939, column: 25, scope: !2624)
!2624 = distinct !DILexicalBlock(scope: !2622, file: !42, line: 2939, column: 17)
!2625 = !DILocation(line: 2941, column: 27, scope: !2626)
!2626 = distinct !DILexicalBlock(scope: !2622, file: !42, line: 2941, column: 17)
!2627 = !DILocation(line: 2941, column: 25, scope: !2626)
!2628 = !DILocation(line: 2946, column: 13, scope: !2629)
!2629 = distinct !DILexicalBlock(scope: !2361, file: !42, line: 2946, column: 13)
!2630 = !DILocation(line: 0, scope: !2629)
!2631 = !DILocation(line: 2950, column: 28, scope: !2632)
!2632 = distinct !DILexicalBlock(scope: !2629, file: !42, line: 2946, column: 24)
!2633 = !DILocation(line: 2950, column: 42, scope: !2632)
!2634 = !DILocation(line: 2952, column: 21, scope: !2635)
!2635 = distinct !DILexicalBlock(scope: !2636, file: !42, line: 2951, column: 27)
!2636 = distinct !DILexicalBlock(scope: !2637, file: !42, line: 2951, column: 13)
!2637 = distinct !DILexicalBlock(scope: !2632, file: !42, line: 2951, column: 13)
!2638 = !DILocation(line: 2953, column: 28, scope: !2635)
!2639 = !DILocation(line: 2953, column: 25, scope: !2635)
!2640 = !DILocation(line: 2954, column: 24, scope: !2635)
!2641 = !DILocation(line: 2954, column: 22, scope: !2635)
!2642 = !DILocation(line: 2955, column: 29, scope: !2643)
!2643 = distinct !DILexicalBlock(scope: !2635, file: !42, line: 2955, column: 21)
!2644 = !DILocation(line: 2951, column: 13, scope: !2637)
!2645 = !DILocation(line: 2957, column: 24, scope: !2646)
!2646 = distinct !DILexicalBlock(scope: !2635, file: !42, line: 2957, column: 21)
!2647 = !DILocation(line: 2957, column: 34, scope: !2646)
!2648 = !DILocation(line: 2959, column: 25, scope: !2649)
!2649 = distinct !DILexicalBlock(scope: !2635, file: !42, line: 2959, column: 21)
!2650 = !DILocation(line: 2959, column: 21, scope: !2649)
!2651 = !DILocation(line: 2961, column: 27, scope: !2635)
!2652 = !DILocation(line: 2962, column: 25, scope: !2635)
!2653 = !DILocation(line: 2954, column: 19, scope: !2635)
!2654 = distinct !{!2654, !2644, !2655}
!2655 = !DILocation(line: 2963, column: 13, scope: !2637)
!2656 = !DILocation(line: 2968, column: 23, scope: !2657)
!2657 = distinct !DILexicalBlock(scope: !2629, file: !42, line: 2965, column: 14)
!2658 = !DILocation(line: 2970, column: 21, scope: !2659)
!2659 = distinct !DILexicalBlock(scope: !2660, file: !42, line: 2969, column: 47)
!2660 = distinct !DILexicalBlock(scope: !2661, file: !42, line: 2969, column: 13)
!2661 = distinct !DILexicalBlock(scope: !2657, file: !42, line: 2969, column: 13)
!2662 = !DILocation(line: 2971, column: 34, scope: !2663)
!2663 = distinct !DILexicalBlock(scope: !2659, file: !42, line: 2971, column: 21)
!2664 = !DILocation(line: 2971, column: 31, scope: !2663)
!2665 = !DILocation(line: 2973, column: 24, scope: !2659)
!2666 = !DILocation(line: 2973, column: 22, scope: !2659)
!2667 = !DILocation(line: 2974, column: 23, scope: !2668)
!2668 = distinct !DILexicalBlock(scope: !2659, file: !42, line: 2974, column: 21)
!2669 = !DILocation(line: 2973, column: 19, scope: !2659)
!2670 = !DILocation(line: 2975, column: 39, scope: !2671)
!2671 = distinct !DILexicalBlock(scope: !2672, file: !42, line: 2975, column: 25)
!2672 = distinct !DILexicalBlock(scope: !2668, file: !42, line: 2974, column: 32)
!2673 = !DILocation(line: 2975, column: 33, scope: !2671)
!2674 = !DILocation(line: 2977, column: 44, scope: !2675)
!2675 = distinct !DILexicalBlock(scope: !2671, file: !42, line: 2977, column: 30)
!2676 = !DILocation(line: 2977, column: 38, scope: !2675)
!2677 = !DILocation(line: 0, scope: !2659)
!2678 = !DILocation(line: 2978, column: 33, scope: !2679)
!2679 = distinct !DILexicalBlock(scope: !2675, file: !42, line: 2977, column: 57)
!2680 = !DILocation(line: 2978, column: 32, scope: !2679)
!2681 = !DILocation(line: 2978, column: 37, scope: !2679)
!2682 = !DILocation(line: 2978, column: 25, scope: !2679)
!2683 = distinct !{!2683, !2682, !2684, !193}
!2684 = !DILocation(line: 2978, column: 45, scope: !2679)
!2685 = !DILocation(line: 2983, column: 40, scope: !2686)
!2686 = distinct !DILexicalBlock(scope: !2672, file: !42, line: 2983, column: 25)
!2687 = !DILocation(line: 2969, column: 27, scope: !2660)
!2688 = !DILocation(line: 2969, column: 39, scope: !2660)
!2689 = !DILocation(line: 2971, column: 21, scope: !2663)
!2690 = distinct !{!2690, !2691, !2692}
!2691 = !DILocation(line: 2969, column: 13, scope: !2661)
!2692 = !DILocation(line: 2988, column: 13, scope: !2661)
!2693 = !DILocation(line: 3001, column: 9, scope: !2372)
!2694 = !DILocation(line: 3001, column: 12, scope: !2372)
!2695 = !DILocation(line: 3001, column: 17, scope: !2372)
!2696 = !DILocation(line: 3003, column: 14, scope: !2371)
!2697 = !DILocation(line: 3004, column: 21, scope: !2698)
!2698 = distinct !DILexicalBlock(scope: !2371, file: !42, line: 3004, column: 13)
!2699 = !DILocation(line: 3004, column: 25, scope: !2698)
!2700 = !DILocation(line: 3011, column: 32, scope: !2368)
!2701 = !DILocation(line: 3011, column: 17, scope: !2368)
!2702 = !DILocation(line: 3012, column: 24, scope: !2368)
!2703 = !DILocation(line: 3012, column: 21, scope: !2368)
!2704 = !DILocation(line: 3020, column: 20, scope: !2368)
!2705 = !DILocation(line: 3020, column: 15, scope: !2368)
!2706 = !DILocation(line: 3020, column: 18, scope: !2368)
!2707 = !DILocation(line: 3021, column: 18, scope: !2708)
!2708 = distinct !DILexicalBlock(scope: !2368, file: !42, line: 3021, column: 17)
!2709 = !DILocation(line: 3021, column: 17, scope: !2708)
!2710 = !DILocation(line: 3027, column: 19, scope: !2367)
!2711 = !DILocation(line: 3006, column: 22, scope: !2712)
!2712 = distinct !DILexicalBlock(scope: !2713, file: !42, line: 3006, column: 17)
!2713 = distinct !DILexicalBlock(scope: !2698, file: !42, line: 3004, column: 39)
!2714 = !DILocation(line: 3006, column: 26, scope: !2712)
!2715 = !DILocation(line: 3010, column: 23, scope: !2369)
!2716 = distinct !{!2716, !2717, !2718}
!2717 = !DILocation(line: 3010, column: 9, scope: !2370)
!2718 = !DILocation(line: 3048, column: 9, scope: !2370)
!2719 = !DILocation(line: 3035, column: 25, scope: !2366)
!2720 = !DILocation(line: 3036, column: 29, scope: !2365)
!2721 = !DILocation(line: 3036, column: 34, scope: !2365)
!2722 = !DILocation(line: 3036, column: 46, scope: !2365)
!2723 = !DILocation(line: 3036, column: 52, scope: !2365)
!2724 = !DILocation(line: 3037, column: 1, scope: !2364)
!2725 = !DILocation(line: 3038, column: 21, scope: !2364)
!2726 = !DILocation(line: 0, scope: !2368)
!2727 = !DILocation(line: 3038, column: 29, scope: !2364)
!2728 = !DILocation(line: 3038, column: 28, scope: !2364)
!2729 = !DILocation(line: 3038, column: 33, scope: !2364)
!2730 = !DILocation(line: 3039, column: 31, scope: !2731)
!2731 = distinct !DILexicalBlock(scope: !2364, file: !42, line: 3039, column: 29)
!2732 = distinct !{!2732, !2733}
!2733 = !{!"llvm.loop.unroll.disable"}
!2734 = distinct !{!2734, !2725, !2735, !193}
!2735 = !DILocation(line: 3043, column: 25, scope: !2364)
!2736 = !DILocation(line: 3040, column: 30, scope: !2737)
!2737 = distinct !DILexicalBlock(scope: !2731, file: !42, line: 3039, column: 38)
!2738 = !DILocation(line: 3041, column: 32, scope: !2737)
!2739 = !DILocation(line: 3042, column: 29, scope: !2737)
!2740 = !DILocation(line: 3044, column: 21, scope: !2364)
!2741 = !DILocation(line: 3045, column: 17, scope: !2364)
!2742 = !DILocation(line: 3010, column: 35, scope: !2369)
!2743 = !DILocation(line: 3054, column: 9, scope: !2744)
!2744 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 3054, column: 9)
!2745 = !DILocation(line: 0, scope: !1199, inlinedAt: !2746)
!2746 = distinct !DILocation(line: 3066, column: 15, scope: !2747)
!2747 = distinct !DILexicalBlock(scope: !2744, file: !42, line: 3054, column: 20)
!2748 = !DILocation(line: 0, scope: !1104, inlinedAt: !2749)
!2749 = distinct !DILocation(line: 735, column: 9, scope: !1199, inlinedAt: !2746)
!2750 = !DILocation(line: 544, column: 20, scope: !1104, inlinedAt: !2749)
!2751 = !DILocation(line: 545, column: 10, scope: !1119, inlinedAt: !2749)
!2752 = !DILocation(line: 545, column: 9, scope: !1119, inlinedAt: !2749)
!2753 = !DILocation(line: 3057, column: 13, scope: !2747)
!2754 = !DILocation(line: 3065, column: 12, scope: !2747)
!2755 = !DILocation(line: 3064, column: 12, scope: !2747)
!2756 = !DILocation(line: 546, column: 9, scope: !1104, inlinedAt: !2749)
!2757 = !DILocation(line: 737, column: 8, scope: !1199, inlinedAt: !2746)
!2758 = !DILocation(line: 737, column: 13, scope: !1199, inlinedAt: !2746)
!2759 = !DILocation(line: 546, column: 11, scope: !1104, inlinedAt: !2749)
!2760 = !DILocation(line: 3067, column: 13, scope: !2761)
!2761 = distinct !DILexicalBlock(scope: !2747, file: !42, line: 3067, column: 13)
!2762 = !DILocation(line: 3069, column: 12, scope: !2763)
!2763 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 3069, column: 9)
!2764 = !DILocation(line: 3069, column: 16, scope: !2763)
!2765 = !DILocation(line: 3070, column: 13, scope: !2766)
!2766 = distinct !DILexicalBlock(scope: !2763, file: !42, line: 3069, column: 27)
!2767 = !DILocation(line: 3071, column: 12, scope: !2766)
!2768 = !DILocation(line: 3072, column: 12, scope: !2766)
!2769 = !DILocation(line: 3073, column: 12, scope: !2766)
!2770 = !DILocation(line: 3074, column: 5, scope: !2766)
!2771 = !DILocation(line: 3075, column: 12, scope: !2772)
!2772 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 3075, column: 9)
!2773 = !DILocation(line: 3076, column: 13, scope: !2774)
!2774 = distinct !DILexicalBlock(scope: !2775, file: !42, line: 3076, column: 13)
!2775 = distinct !DILexicalBlock(scope: !2772, file: !42, line: 3075, column: 17)
!2776 = !DILocation(line: 3078, column: 23, scope: !2777)
!2777 = distinct !DILexicalBlock(scope: !2778, file: !42, line: 3077, column: 25)
!2778 = distinct !DILexicalBlock(scope: !2779, file: !42, line: 3077, column: 17)
!2779 = distinct !DILexicalBlock(scope: !2774, file: !42, line: 3076, column: 24)
!2780 = !DILocation(line: 3079, column: 22, scope: !2781)
!2781 = distinct !DILexicalBlock(scope: !2777, file: !42, line: 3079, column: 21)
!2782 = !DILocation(line: 3079, column: 21, scope: !2781)
!2783 = !DILocation(line: 3080, column: 22, scope: !2777)
!2784 = !DILocation(line: 0, scope: !1239, inlinedAt: !2785)
!2785 = distinct !DILocation(line: 3081, column: 17, scope: !2777)
!2786 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !2785)
!2787 = !DILocation(line: 3083, column: 22, scope: !2788)
!2788 = distinct !DILexicalBlock(scope: !2777, file: !42, line: 3083, column: 21)
!2789 = !DILocation(line: 3083, column: 21, scope: !2788)
!2790 = !DILocation(line: 3091, column: 17, scope: !2791)
!2791 = distinct !DILexicalBlock(scope: !2774, file: !42, line: 3090, column: 14)
!2792 = !DILocation(line: 3092, column: 18, scope: !2793)
!2793 = distinct !DILexicalBlock(scope: !2791, file: !42, line: 3092, column: 17)
!2794 = !DILocation(line: 3092, column: 17, scope: !2793)
!2795 = !DILocation(line: 0, scope: !1199, inlinedAt: !2796)
!2796 = distinct !DILocation(line: 3095, column: 9, scope: !2312)
!2797 = !DILocation(line: 0, scope: !1104, inlinedAt: !2798)
!2798 = distinct !DILocation(line: 735, column: 9, scope: !1199, inlinedAt: !2796)
!2799 = !DILocation(line: 544, column: 20, scope: !1104, inlinedAt: !2798)
!2800 = !DILocation(line: 545, column: 10, scope: !1119, inlinedAt: !2798)
!2801 = !DILocation(line: 545, column: 9, scope: !1119, inlinedAt: !2798)
!2802 = !DILocation(line: 546, column: 9, scope: !1104, inlinedAt: !2798)
!2803 = !DILocation(line: 737, column: 8, scope: !1199, inlinedAt: !2796)
!2804 = !DILocation(line: 737, column: 13, scope: !1199, inlinedAt: !2796)
!2805 = !DILocation(line: 546, column: 11, scope: !1104, inlinedAt: !2798)
!2806 = !DILocation(line: 3097, column: 12, scope: !2807)
!2807 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 3097, column: 9)
!2808 = !DILocation(line: 3098, column: 13, scope: !2809)
!2809 = distinct !DILexicalBlock(scope: !2807, file: !42, line: 3097, column: 17)
!2810 = !DILocation(line: 3099, column: 14, scope: !2811)
!2811 = distinct !DILexicalBlock(scope: !2809, file: !42, line: 3099, column: 13)
!2812 = !DILocation(line: 3099, column: 13, scope: !2811)
!2813 = !DILocation(line: 3105, column: 15, scope: !2814)
!2814 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 3105, column: 9)
!2815 = !DILocation(line: 3105, column: 19, scope: !2814)
!2816 = !DILocation(line: 3130, column: 16, scope: !2817)
!2817 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 3130, column: 9)
!2818 = !DILocation(line: 3130, column: 37, scope: !2817)
!2819 = !DILocation(line: 3130, column: 42, scope: !2817)
!2820 = !DILocation(line: 3130, column: 45, scope: !2817)
!2821 = !DILocation(line: 3130, column: 34, scope: !2817)
!2822 = !DILocation(line: 3130, column: 26, scope: !2817)
!2823 = !DILocation(line: 3130, column: 24, scope: !2817)
!2824 = !DILocation(line: 3130, column: 55, scope: !2817)
!2825 = !DILocation(line: 3130, column: 61, scope: !2817)
!2826 = !DILocation(line: 3130, column: 69, scope: !2817)
!2827 = !DILocation(line: 3136, column: 11, scope: !2828)
!2828 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 3136, column: 9)
!2829 = !DILocation(line: 3137, column: 11, scope: !2830)
!2830 = distinct !DILexicalBlock(scope: !2828, file: !42, line: 3136, column: 16)
!2831 = !DILocation(line: 3138, column: 12, scope: !2830)
!2832 = !DILocation(line: 3139, column: 12, scope: !2830)
!2833 = !DILocation(line: 3140, column: 12, scope: !2830)
!2834 = !DILocation(line: 3141, column: 5, scope: !2830)
!2835 = !DILocation(line: 3142, column: 16, scope: !2836)
!2836 = distinct !DILexicalBlock(scope: !2828, file: !42, line: 3142, column: 14)
!2837 = !DILocation(line: 3143, column: 11, scope: !2838)
!2838 = distinct !DILexicalBlock(scope: !2836, file: !42, line: 3142, column: 21)
!2839 = !DILocation(line: 3144, column: 12, scope: !2838)
!2840 = !DILocation(line: 3145, column: 12, scope: !2838)
!2841 = !DILocation(line: 3146, column: 12, scope: !2838)
!2842 = !DILocation(line: 3147, column: 5, scope: !2838)
!2843 = !DILocation(line: 3148, column: 12, scope: !2844)
!2844 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 3148, column: 9)
!2845 = !DILocation(line: 3149, column: 13, scope: !2846)
!2846 = distinct !DILexicalBlock(scope: !2844, file: !42, line: 3148, column: 17)
!2847 = !DILocation(line: 3150, column: 14, scope: !2848)
!2848 = distinct !DILexicalBlock(scope: !2846, file: !42, line: 3150, column: 13)
!2849 = !DILocation(line: 3150, column: 13, scope: !2848)
!2850 = !DILocation(line: 3152, column: 12, scope: !2851)
!2851 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 3152, column: 9)
!2852 = !DILocation(line: 3153, column: 13, scope: !2853)
!2853 = distinct !DILexicalBlock(scope: !2851, file: !42, line: 3152, column: 17)
!2854 = !DILocation(line: 3154, column: 14, scope: !2855)
!2855 = distinct !DILexicalBlock(scope: !2853, file: !42, line: 3154, column: 13)
!2856 = !DILocation(line: 3154, column: 13, scope: !2855)
!2857 = !DILocation(line: 3156, column: 9, scope: !2858)
!2858 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 3156, column: 9)
!2859 = !DILocation(line: 0, scope: !1289, inlinedAt: !2860)
!2860 = distinct !DILocation(line: 3157, column: 13, scope: !2861)
!2861 = distinct !DILexicalBlock(scope: !2862, file: !42, line: 3157, column: 13)
!2862 = distinct !DILexicalBlock(scope: !2858, file: !42, line: 3156, column: 18)
!2863 = !DILocation(line: 972, column: 12, scope: !1289, inlinedAt: !2860)
!2864 = !DILocation(line: 973, column: 12, scope: !1289, inlinedAt: !2860)
!2865 = !DILocation(line: 980, column: 11, scope: !1306, inlinedAt: !2860)
!2866 = !DILocation(line: 982, column: 14, scope: !1289, inlinedAt: !2860)
!2867 = !DILocation(line: 983, column: 14, scope: !1289, inlinedAt: !2860)
!2868 = !DILocation(line: 984, column: 14, scope: !1289, inlinedAt: !2860)
!2869 = !DILocation(line: 985, column: 14, scope: !1289, inlinedAt: !2860)
!2870 = !DILocation(line: 986, column: 5, scope: !1289, inlinedAt: !2860)
!2871 = !DILocation(line: 987, column: 14, scope: !1313, inlinedAt: !2860)
!2872 = !DILocation(line: 987, column: 13, scope: !1313, inlinedAt: !2860)
!2873 = !DILocation(line: 987, column: 23, scope: !1313, inlinedAt: !2860)
!2874 = !DILocation(line: 987, column: 22, scope: !1313, inlinedAt: !2860)
!2875 = !DILocation(line: 987, column: 19, scope: !1313, inlinedAt: !2860)
!2876 = !DILocation(line: 988, column: 24, scope: !1313, inlinedAt: !2860)
!2877 = !DILocation(line: 988, scope: !1313, inlinedAt: !2860)
!2878 = !DILocation(line: 989, column: 16, scope: !1324, inlinedAt: !2860)
!2879 = !DILocation(line: 3157, column: 22, scope: !2861)
!2880 = !DILocation(line: 3158, column: 14, scope: !2881)
!2881 = distinct !DILexicalBlock(scope: !2861, file: !42, line: 3157, column: 27)
!2882 = !DILocation(line: 3159, column: 17, scope: !2881)
!2883 = !DILocation(line: 3160, column: 18, scope: !2884)
!2884 = distinct !DILexicalBlock(scope: !2881, file: !42, line: 3160, column: 17)
!2885 = !DILocation(line: 3160, column: 17, scope: !2884)
!2886 = !DILocation(line: 3161, column: 17, scope: !2887)
!2887 = distinct !DILexicalBlock(scope: !2881, file: !42, line: 3161, column: 17)
!2888 = !DILocation(line: 3162, column: 23, scope: !2889)
!2889 = distinct !DILexicalBlock(scope: !2887, file: !42, line: 3161, column: 28)
!2890 = !DILocation(line: 3163, column: 22, scope: !2891)
!2891 = distinct !DILexicalBlock(scope: !2889, file: !42, line: 3163, column: 21)
!2892 = !DILocation(line: 3163, column: 21, scope: !2891)
!2893 = !DILocation(line: 3168, column: 14, scope: !2377)
!2894 = !DILocation(line: 3168, column: 19, scope: !2377)
!2895 = !DILocation(line: 3168, column: 33, scope: !2377)
!2896 = !DILocation(line: 3169, column: 18, scope: !2375)
!2897 = !DILocation(line: 3169, column: 22, scope: !2375)
!2898 = !DILocation(line: 3169, column: 35, scope: !2375)
!2899 = !DILocation(line: 0, scope: !1289, inlinedAt: !2900)
!2900 = distinct !DILocation(line: 3169, column: 25, scope: !2375)
!2901 = !DILocation(line: 972, column: 12, scope: !1289, inlinedAt: !2900)
!2902 = !DILocation(line: 973, column: 12, scope: !1289, inlinedAt: !2900)
!2903 = !DILocation(line: 980, column: 11, scope: !1306, inlinedAt: !2900)
!2904 = !DILocation(line: 982, column: 14, scope: !1289, inlinedAt: !2900)
!2905 = !DILocation(line: 983, column: 14, scope: !1289, inlinedAt: !2900)
!2906 = !DILocation(line: 984, column: 14, scope: !1289, inlinedAt: !2900)
!2907 = !DILocation(line: 985, column: 14, scope: !1289, inlinedAt: !2900)
!2908 = !DILocation(line: 986, column: 5, scope: !1289, inlinedAt: !2900)
!2909 = !DILocation(line: 987, column: 14, scope: !1313, inlinedAt: !2900)
!2910 = !DILocation(line: 987, column: 13, scope: !1313, inlinedAt: !2900)
!2911 = !DILocation(line: 987, column: 23, scope: !1313, inlinedAt: !2900)
!2912 = !DILocation(line: 987, column: 22, scope: !1313, inlinedAt: !2900)
!2913 = !DILocation(line: 987, column: 19, scope: !1313, inlinedAt: !2900)
!2914 = !DILocation(line: 988, column: 24, scope: !1313, inlinedAt: !2900)
!2915 = !DILocation(line: 988, scope: !1313, inlinedAt: !2900)
!2916 = !DILocation(line: 989, column: 16, scope: !1324, inlinedAt: !2900)
!2917 = !DILocation(line: 3169, column: 51, scope: !2375)
!2918 = !DILocation(line: 3171, column: 1, scope: !2374)
!2919 = !DILocation(line: 3172, column: 20, scope: !2374)
!2920 = !DILocation(line: 3173, column: 13, scope: !2374)
!2921 = !DILocation(line: 3175, column: 1, scope: !2376)
!2922 = !DILocation(line: 3176, column: 11, scope: !2376)
!2923 = !DILocation(line: 3176, column: 14, scope: !2376)
!2924 = !DILocation(line: 3177, column: 10, scope: !2376)
!2925 = !DILocation(line: 3178, column: 9, scope: !2376)
!2926 = !DILocation(line: 3180, column: 9, scope: !2386)
!2927 = !DILocation(line: 3290, column: 9, scope: !2928)
!2928 = distinct !DILexicalBlock(scope: !2386, file: !42, line: 3290, column: 9)
!2929 = !DILocation(line: 3181, column: 16, scope: !2930)
!2930 = distinct !DILexicalBlock(scope: !2385, file: !42, line: 3181, column: 13)
!2931 = !DILocation(line: 3182, column: 19, scope: !2932)
!2932 = distinct !DILexicalBlock(scope: !2930, file: !42, line: 3181, column: 21)
!2933 = !DILocation(line: 3183, column: 18, scope: !2934)
!2934 = distinct !DILexicalBlock(scope: !2932, file: !42, line: 3183, column: 17)
!2935 = !DILocation(line: 3183, column: 17, scope: !2934)
!2936 = !DILocation(line: 3191, column: 13, scope: !2937)
!2937 = distinct !DILexicalBlock(scope: !2385, file: !42, line: 3191, column: 13)
!2938 = !DILocation(line: 3192, column: 31, scope: !2939)
!2939 = distinct !DILexicalBlock(scope: !2937, file: !42, line: 3191, column: 24)
!2940 = !DILocation(line: 3192, column: 19, scope: !2939)
!2941 = !DILocation(line: 3193, column: 18, scope: !2942)
!2942 = distinct !DILexicalBlock(scope: !2939, file: !42, line: 3193, column: 17)
!2943 = !DILocation(line: 3193, column: 17, scope: !2942)
!2944 = !DILocation(line: 3194, column: 13, scope: !2939)
!2945 = !DILocation(line: 0, scope: !438, inlinedAt: !2946)
!2946 = distinct !DILocation(line: 3194, column: 13, scope: !2939)
!2947 = !DILocation(line: 713, column: 9, scope: !448, inlinedAt: !2946)
!2948 = !DILocation(line: 714, column: 16, scope: !450, inlinedAt: !2946)
!2949 = !DILocation(line: 714, column: 9, scope: !450, inlinedAt: !2946)
!2950 = !DILocation(line: 3195, column: 19, scope: !2939)
!2951 = !DILocation(line: 3196, column: 18, scope: !2952)
!2952 = distinct !DILexicalBlock(scope: !2939, file: !42, line: 3196, column: 17)
!2953 = !DILocation(line: 3196, column: 17, scope: !2952)
!2954 = !DILocation(line: 0, scope: !2385)
!2955 = !DILocation(line: 3199, column: 14, scope: !2384)
!2956 = !DILocation(line: 3199, scope: !2384)
!2957 = !DILocation(line: 3200, column: 19, scope: !2382)
!2958 = !DILocation(line: 3200, column: 31, scope: !2382)
!2959 = !DILocation(line: 0, scope: !1289, inlinedAt: !2960)
!2960 = distinct !DILocation(line: 3204, column: 17, scope: !2382)
!2961 = !DILocation(line: 972, column: 12, scope: !1289, inlinedAt: !2960)
!2962 = !DILocation(line: 973, column: 12, scope: !1289, inlinedAt: !2960)
!2963 = !DILocation(line: 980, column: 11, scope: !1306, inlinedAt: !2960)
!2964 = !DILocation(line: 982, column: 14, scope: !1289, inlinedAt: !2960)
!2965 = !DILocation(line: 983, column: 14, scope: !1289, inlinedAt: !2960)
!2966 = !DILocation(line: 984, column: 14, scope: !1289, inlinedAt: !2960)
!2967 = !DILocation(line: 985, column: 14, scope: !1289, inlinedAt: !2960)
!2968 = !DILocation(line: 986, column: 5, scope: !1289, inlinedAt: !2960)
!2969 = !DILocation(line: 987, column: 14, scope: !1313, inlinedAt: !2960)
!2970 = !DILocation(line: 987, column: 13, scope: !1313, inlinedAt: !2960)
!2971 = !DILocation(line: 987, column: 23, scope: !1313, inlinedAt: !2960)
!2972 = !DILocation(line: 987, column: 22, scope: !1313, inlinedAt: !2960)
!2973 = !DILocation(line: 987, column: 19, scope: !1313, inlinedAt: !2960)
!2974 = !DILocation(line: 988, column: 24, scope: !1313, inlinedAt: !2960)
!2975 = !DILocation(line: 988, column: 20, scope: !1313, inlinedAt: !2960)
!2976 = !DILocation(line: 988, column: 13, scope: !1313, inlinedAt: !2960)
!2977 = !DILocation(line: 989, column: 16, scope: !1324, inlinedAt: !2960)
!2978 = !DILocation(line: 3205, column: 21, scope: !2382)
!2979 = !DILocation(line: 3206, column: 18, scope: !2980)
!2980 = distinct !DILexicalBlock(scope: !2382, file: !42, line: 3206, column: 17)
!2981 = !DILocation(line: 3206, column: 17, scope: !2980)
!2982 = !DILocation(line: 3207, column: 25, scope: !2382)
!2983 = !DILocation(line: 3207, column: 18, scope: !2382)
!2984 = !DILocation(line: 0, scope: !1289, inlinedAt: !2985)
!2985 = distinct !DILocation(line: 3207, column: 36, scope: !2382)
!2986 = !DILocation(line: 972, column: 12, scope: !1289, inlinedAt: !2985)
!2987 = !DILocation(line: 973, column: 12, scope: !1289, inlinedAt: !2985)
!2988 = !DILocation(line: 980, column: 11, scope: !1306, inlinedAt: !2985)
!2989 = !DILocation(line: 982, column: 14, scope: !1289, inlinedAt: !2985)
!2990 = !DILocation(line: 983, column: 14, scope: !1289, inlinedAt: !2985)
!2991 = !DILocation(line: 984, column: 14, scope: !1289, inlinedAt: !2985)
!2992 = !DILocation(line: 985, column: 14, scope: !1289, inlinedAt: !2985)
!2993 = !DILocation(line: 986, column: 5, scope: !1289, inlinedAt: !2985)
!2994 = !DILocation(line: 987, column: 14, scope: !1313, inlinedAt: !2985)
!2995 = !DILocation(line: 987, column: 13, scope: !1313, inlinedAt: !2985)
!2996 = !DILocation(line: 987, column: 23, scope: !1313, inlinedAt: !2985)
!2997 = !DILocation(line: 987, column: 22, scope: !1313, inlinedAt: !2985)
!2998 = !DILocation(line: 987, column: 19, scope: !1313, inlinedAt: !2985)
!2999 = !DILocation(line: 988, column: 24, scope: !1313, inlinedAt: !2985)
!3000 = !DILocation(line: 988, column: 20, scope: !1313, inlinedAt: !2985)
!3001 = !DILocation(line: 988, column: 13, scope: !1313, inlinedAt: !2985)
!3002 = !DILocation(line: 989, column: 16, scope: !1324, inlinedAt: !2985)
!3003 = !DILocation(line: 0, scope: !1239, inlinedAt: !3004)
!3004 = distinct !DILocation(line: 3208, column: 13, scope: !2382)
!3005 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !3004)
!3006 = !DILocation(line: 3210, column: 25, scope: !3007)
!3007 = distinct !DILexicalBlock(scope: !2382, file: !42, line: 3210, column: 17)
!3008 = !DILocation(line: 3215, column: 25, scope: !3009)
!3009 = distinct !DILexicalBlock(scope: !3010, file: !42, line: 3215, column: 21)
!3010 = distinct !DILexicalBlock(scope: !3007, file: !42, line: 3214, column: 15)
!3011 = !DILocation(line: 3217, column: 23, scope: !3012)
!3012 = distinct !DILexicalBlock(scope: !3010, file: !42, line: 3217, column: 21)
!3013 = !DILocation(line: 3223, column: 24, scope: !3010)
!3014 = !DILocation(line: 3223, column: 19, scope: !3010)
!3015 = !DILocation(line: 3223, column: 22, scope: !3010)
!3016 = !DILocation(line: 3224, column: 17, scope: !3010)
!3017 = !DILocation(line: 3227, column: 19, scope: !2381)
!3018 = !DILocation(line: 3227, column: 23, scope: !2381)
!3019 = !DILocation(line: 3227, column: 34, scope: !2381)
!3020 = !DILocation(line: 3232, column: 25, scope: !3021)
!3021 = distinct !DILexicalBlock(scope: !2380, file: !42, line: 3232, column: 21)
!3022 = !DILocation(line: 3232, column: 22, scope: !3021)
!3023 = !DILocation(line: 3232, column: 30, scope: !3021)
!3024 = !DILocation(line: 3232, column: 36, scope: !3021)
!3025 = !DILocation(line: 3232, column: 40, scope: !3021)
!3026 = !DILocation(line: 3245, column: 24, scope: !3027)
!3027 = distinct !DILexicalBlock(scope: !2380, file: !42, line: 3245, column: 21)
!3028 = !DILocation(line: 3246, column: 25, scope: !3029)
!3029 = distinct !DILexicalBlock(scope: !3027, file: !42, line: 3245, column: 29)
!3030 = !DILocation(line: 3247, column: 26, scope: !3031)
!3031 = distinct !DILexicalBlock(scope: !3029, file: !42, line: 3247, column: 25)
!3032 = !DILocation(line: 3247, column: 25, scope: !3031)
!3033 = !DILocation(line: 0, scope: !1289, inlinedAt: !3034)
!3034 = distinct !DILocation(line: 3248, column: 26, scope: !3029)
!3035 = !DILocation(line: 972, column: 12, scope: !1289, inlinedAt: !3034)
!3036 = !DILocation(line: 973, column: 12, scope: !1289, inlinedAt: !3034)
!3037 = !DILocation(line: 980, column: 11, scope: !1306, inlinedAt: !3034)
!3038 = !DILocation(line: 982, column: 14, scope: !1289, inlinedAt: !3034)
!3039 = !DILocation(line: 983, column: 14, scope: !1289, inlinedAt: !3034)
!3040 = !DILocation(line: 984, column: 14, scope: !1289, inlinedAt: !3034)
!3041 = !DILocation(line: 985, column: 14, scope: !1289, inlinedAt: !3034)
!3042 = !DILocation(line: 986, column: 5, scope: !1289, inlinedAt: !3034)
!3043 = !DILocation(line: 987, column: 14, scope: !1313, inlinedAt: !3034)
!3044 = !DILocation(line: 987, column: 13, scope: !1313, inlinedAt: !3034)
!3045 = !DILocation(line: 987, column: 23, scope: !1313, inlinedAt: !3034)
!3046 = !DILocation(line: 987, column: 22, scope: !1313, inlinedAt: !3034)
!3047 = !DILocation(line: 987, column: 19, scope: !1313, inlinedAt: !3034)
!3048 = !DILocation(line: 988, column: 24, scope: !1313, inlinedAt: !3034)
!3049 = !DILocation(line: 988, scope: !1313, inlinedAt: !3034)
!3050 = !DILocation(line: 989, column: 16, scope: !1324, inlinedAt: !3034)
!3051 = !DILocation(line: 3249, column: 29, scope: !3052)
!3052 = distinct !DILexicalBlock(scope: !3029, file: !42, line: 3249, column: 25)
!3053 = !DILocation(line: 3249, column: 33, scope: !3052)
!3054 = !DILocation(line: 3249, column: 45, scope: !3052)
!3055 = !DILocation(line: 3249, column: 66, scope: !3052)
!3056 = !DILocation(line: 3249, column: 69, scope: !3052)
!3057 = !DILocation(line: 3249, column: 60, scope: !3052)
!3058 = !DILocation(line: 0, scope: !2382)
!3059 = !DILocation(line: 3252, column: 1, scope: !2380)
!3060 = !DILocation(line: 3253, column: 24, scope: !2380)
!3061 = !DILocation(line: 3253, column: 19, scope: !2380)
!3062 = !DILocation(line: 3253, column: 22, scope: !2380)
!3063 = !DILocation(line: 3254, column: 17, scope: !2380)
!3064 = !DILocation(line: 3256, column: 20, scope: !2391)
!3065 = !DILocation(line: 3261, column: 25, scope: !2389)
!3066 = !DILocation(line: 3262, column: 1, scope: !2388)
!3067 = !DILocation(line: 3263, column: 23, scope: !2388)
!3068 = !DILocation(line: 3263, column: 26, scope: !2388)
!3069 = !DILocation(line: 3264, column: 21, scope: !2388)
!3070 = !DILocation(line: 3266, column: 24, scope: !2390)
!3071 = !DILocation(line: 3266, column: 19, scope: !2390)
!3072 = !DILocation(line: 3266, column: 22, scope: !2390)
!3073 = !DILocation(line: 3267, column: 17, scope: !2390)
!3074 = !DILocation(line: 3272, column: 20, scope: !2382)
!3075 = !DILocation(line: 3272, column: 15, scope: !2382)
!3076 = !DILocation(line: 3272, column: 18, scope: !2382)
!3077 = !DILocation(line: 3273, column: 19, scope: !3078)
!3078 = distinct !DILexicalBlock(scope: !2382, file: !42, line: 3273, column: 17)
!3079 = !DILocation(line: 3275, column: 17, scope: !2382)
!3080 = !DILocation(line: 3276, column: 18, scope: !3081)
!3081 = distinct !DILexicalBlock(scope: !2382, file: !42, line: 3276, column: 17)
!3082 = !DILocation(line: 3276, column: 17, scope: !3081)
!3083 = !DILocation(line: 3277, column: 21, scope: !3084)
!3084 = distinct !DILexicalBlock(scope: !2382, file: !42, line: 3277, column: 17)
!3085 = !DILocation(line: 3278, column: 29, scope: !3086)
!3086 = distinct !DILexicalBlock(scope: !3084, file: !42, line: 3277, column: 29)
!3087 = !DILocation(line: 3279, column: 22, scope: !3088)
!3088 = distinct !DILexicalBlock(scope: !3086, file: !42, line: 3279, column: 21)
!3089 = !DILocation(line: 3279, column: 21, scope: !3088)
!3090 = !DILocation(line: 3282, column: 23, scope: !3091)
!3091 = distinct !DILexicalBlock(scope: !3084, file: !42, line: 3281, column: 18)
!3092 = !DILocation(line: 3283, column: 22, scope: !3093)
!3093 = distinct !DILexicalBlock(scope: !3091, file: !42, line: 3283, column: 21)
!3094 = !DILocation(line: 3283, column: 21, scope: !3093)
!3095 = !DILocation(line: 3284, column: 23, scope: !3091)
!3096 = !DILocation(line: 3285, column: 22, scope: !3097)
!3097 = distinct !DILexicalBlock(scope: !3091, file: !42, line: 3285, column: 21)
!3098 = !DILocation(line: 3285, column: 21, scope: !3097)
!3099 = !DILocation(line: 0, scope: !3084)
!3100 = !DILocation(line: 3199, column: 22, scope: !2383)
!3101 = !DILocation(line: 3199, column: 9, scope: !2383)
!3102 = distinct !{!3102, !3103, !3104}
!3103 = !DILocation(line: 3199, column: 9, scope: !2384)
!3104 = !DILocation(line: 3287, column: 9, scope: !2384)
!3105 = !DILocation(line: 3290, scope: !2928)
!3106 = !DILocation(line: 3291, column: 26, scope: !3107)
!3107 = distinct !DILexicalBlock(scope: !3108, file: !42, line: 3290, column: 27)
!3108 = distinct !DILexicalBlock(scope: !2928, file: !42, line: 3290, column: 9)
!3109 = !DILocation(line: 3291, column: 38, scope: !3107)
!3110 = !DILocation(line: 3291, column: 20, scope: !3107)
!3111 = !DILocation(line: 3291, column: 15, scope: !3107)
!3112 = !DILocation(line: 3291, column: 18, scope: !3107)
!3113 = !DILocation(line: 3292, column: 21, scope: !3114)
!3114 = distinct !DILexicalBlock(scope: !3107, file: !42, line: 3292, column: 17)
!3115 = !DILocation(line: 3292, column: 18, scope: !3114)
!3116 = !DILocation(line: 3292, column: 26, scope: !3114)
!3117 = !DILocation(line: 3292, column: 32, scope: !3114)
!3118 = !DILocation(line: 3292, column: 36, scope: !3114)
!3119 = !DILocation(line: 3298, column: 19, scope: !3120)
!3120 = distinct !DILexicalBlock(scope: !3107, file: !42, line: 3298, column: 17)
!3121 = !DILocation(line: 3300, column: 17, scope: !3107)
!3122 = !DILocation(line: 3301, column: 18, scope: !3123)
!3123 = distinct !DILexicalBlock(scope: !3107, file: !42, line: 3301, column: 17)
!3124 = !DILocation(line: 3290, column: 23, scope: !3108)
!3125 = !DILocation(line: 3301, column: 17, scope: !3123)
!3126 = distinct !{!3126, !2927, !3127}
!3127 = !DILocation(line: 3302, column: 9, scope: !2928)
!3128 = !DILocation(line: 3159, column: 15, scope: !2881)
!3129 = !DILocation(line: 0, scope: !2386)
!3130 = !DILocation(line: 3312, column: 9, scope: !2312)
!3131 = !DILocation(line: 3313, column: 10, scope: !3132)
!3132 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 3313, column: 9)
!3133 = !DILocation(line: 3313, column: 9, scope: !3132)
!3134 = !DILocation(line: 0, scope: !1289, inlinedAt: !3135)
!3135 = distinct !DILocation(line: 3314, column: 9, scope: !2312)
!3136 = !DILocation(line: 972, column: 12, scope: !1289, inlinedAt: !3135)
!3137 = !DILocation(line: 973, column: 12, scope: !1289, inlinedAt: !3135)
!3138 = !DILocation(line: 980, column: 11, scope: !1306, inlinedAt: !3135)
!3139 = !DILocation(line: 982, column: 14, scope: !1289, inlinedAt: !3135)
!3140 = !DILocation(line: 983, column: 14, scope: !1289, inlinedAt: !3135)
!3141 = !DILocation(line: 984, column: 14, scope: !1289, inlinedAt: !3135)
!3142 = !DILocation(line: 985, column: 14, scope: !1289, inlinedAt: !3135)
!3143 = !DILocation(line: 986, column: 5, scope: !1289, inlinedAt: !3135)
!3144 = !DILocation(line: 987, column: 14, scope: !1313, inlinedAt: !3135)
!3145 = !DILocation(line: 987, column: 13, scope: !1313, inlinedAt: !3135)
!3146 = !DILocation(line: 987, column: 23, scope: !1313, inlinedAt: !3135)
!3147 = !DILocation(line: 987, column: 22, scope: !1313, inlinedAt: !3135)
!3148 = !DILocation(line: 987, column: 19, scope: !1313, inlinedAt: !3135)
!3149 = !DILocation(line: 988, column: 24, scope: !1313, inlinedAt: !3135)
!3150 = !DILocation(line: 988, scope: !1313, inlinedAt: !3135)
!3151 = !DILocation(line: 989, column: 16, scope: !1324, inlinedAt: !3135)
!3152 = !DILocation(line: 3315, column: 11, scope: !2394)
!3153 = !DILocation(line: 3315, column: 15, scope: !2394)
!3154 = !DILocation(line: 3315, column: 26, scope: !2394)
!3155 = !DILocation(line: 3327, column: 9, scope: !3156)
!3156 = distinct !DILexicalBlock(scope: !2394, file: !42, line: 3326, column: 10)
!3157 = !DILocation(line: 3316, column: 2, scope: !2393)
!3158 = !DILocation(line: 3317, column: 9, scope: !2393)
!3159 = !DILocation(line: 3317, column: 17, scope: !2393)
!3160 = !DILocation(line: 3317, column: 16, scope: !2393)
!3161 = !DILocation(line: 3317, column: 21, scope: !2393)
!3162 = !DILocation(line: 3318, column: 19, scope: !3163)
!3163 = distinct !DILexicalBlock(scope: !2393, file: !42, line: 3318, column: 17)
!3164 = distinct !{!3164, !2733}
!3165 = distinct !{!3165, !3158, !3166, !193}
!3166 = !DILocation(line: 3322, column: 13, scope: !2393)
!3167 = !DILocation(line: 3319, column: 18, scope: !3168)
!3168 = distinct !DILexicalBlock(scope: !3163, file: !42, line: 3318, column: 26)
!3169 = !DILocation(line: 3320, column: 22, scope: !3168)
!3170 = !DILocation(line: 3321, column: 17, scope: !3168)
!3171 = !DILocation(line: 3323, column: 19, scope: !3172)
!3172 = distinct !DILexicalBlock(scope: !2393, file: !42, line: 3323, column: 13)
!3173 = !DILocation(line: 3324, column: 13, scope: !3172)
!3174 = !DILocation(line: 3327, column: 17, scope: !3156)
!3175 = !DILocation(line: 3327, column: 16, scope: !3156)
!3176 = !DILocation(line: 3327, column: 21, scope: !3156)
!3177 = distinct !{!3177, !3155, !3178, !193}
!3178 = !DILocation(line: 3327, column: 29, scope: !3156)
!3179 = !DILocation(line: 3330, column: 1, scope: !2312)
!3180 = !DILocation(line: 0, scope: !1239, inlinedAt: !3181)
!3181 = distinct !DILocation(line: 3331, column: 5, scope: !2312)
!3182 = !DILocation(line: 557, column: 9, scope: !1248, inlinedAt: !3181)
!3183 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !3181)
!3184 = !DILocation(line: 3332, column: 9, scope: !3185)
!3185 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 3332, column: 9)
!3186 = !DILocation(line: 3333, column: 13, scope: !3187)
!3187 = distinct !DILexicalBlock(scope: !3188, file: !42, line: 3333, column: 13)
!3188 = distinct !DILexicalBlock(scope: !3185, file: !42, line: 3332, column: 14)
!3189 = !DILocation(line: 3333, column: 17, scope: !3187)
!3190 = !DILocation(line: 0, scope: !1239, inlinedAt: !3191)
!3191 = distinct !DILocation(line: 3334, column: 13, scope: !3187)
!3192 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !3191)
!3193 = !DILocation(line: 3334, column: 13, scope: !3187)
!3194 = !DILocation(line: 0, scope: !1239, inlinedAt: !3195)
!3195 = distinct !DILocation(line: 3335, column: 9, scope: !3188)
!3196 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !3195)
!3197 = !DILocation(line: 3336, column: 5, scope: !3188)
!3198 = !DILocation(line: 2752, column: 7, scope: !2312)
!3199 = !DILocation(line: 3337, column: 1, scope: !2312)
!3200 = !DILocation(line: 0, scope: !1239, inlinedAt: !3201)
!3201 = distinct !DILocation(line: 3349, column: 5, scope: !2312)
!3202 = !DILocation(line: 557, column: 9, scope: !1248, inlinedAt: !3201)
!3203 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !3201)
!3204 = !DILocation(line: 3350, column: 8, scope: !2312)
!3205 = !DILocation(line: 3351, column: 16, scope: !2312)
!3206 = !DILocation(line: 3351, column: 12, scope: !2312)
!3207 = !DILocation(line: 3352, column: 9, scope: !3208)
!3208 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 3352, column: 9)
!3209 = !DILocation(line: 3353, column: 14, scope: !3208)
!3210 = !DILocation(line: 3353, column: 9, scope: !3208)
!3211 = !DILocation(line: 3355, column: 3, scope: !2312)
!3212 = !DILocation(line: 3356, column: 9, scope: !3213)
!3213 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 3356, column: 9)
!3214 = !DILocation(line: 0, scope: !1239, inlinedAt: !3215)
!3215 = distinct !DILocation(line: 3356, column: 12, scope: !3213)
!3216 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !3215)
!3217 = !DILocation(line: 3356, column: 12, scope: !3213)
!3218 = !DILocation(line: 3357, column: 9, scope: !3219)
!3219 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 3357, column: 9)
!3220 = !DILocation(line: 3358, column: 13, scope: !3221)
!3221 = distinct !DILexicalBlock(scope: !3222, file: !42, line: 3358, column: 13)
!3222 = distinct !DILexicalBlock(scope: !3219, file: !42, line: 3357, column: 14)
!3223 = !DILocation(line: 3358, column: 17, scope: !3221)
!3224 = !DILocation(line: 0, scope: !1239, inlinedAt: !3225)
!3225 = distinct !DILocation(line: 3359, column: 13, scope: !3221)
!3226 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !3225)
!3227 = !DILocation(line: 3359, column: 13, scope: !3221)
!3228 = !DILocation(line: 0, scope: !1239, inlinedAt: !3229)
!3229 = distinct !DILocation(line: 3360, column: 9, scope: !3222)
!3230 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !3229)
!3231 = !DILocation(line: 3361, column: 5, scope: !3222)
!3232 = !DILocation(line: 3362, column: 9, scope: !3233)
!3233 = distinct !DILexicalBlock(scope: !2312, file: !42, line: 3362, column: 9)
!3234 = !DILocation(line: 0, scope: !1239, inlinedAt: !3235)
!3235 = distinct !DILocation(line: 3362, column: 12, scope: !3233)
!3236 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !3235)
!3237 = !DILocation(line: 3362, column: 12, scope: !3233)
!3238 = !DILocation(line: 3363, column: 5, scope: !2312)
!3239 = !DILocation(line: 3364, column: 5, scope: !2312)
!3240 = !DILocation(line: 3365, column: 1, scope: !2312)
!3241 = !DISubprogram(name: "malloc", scope: !3242, file: !3242, line: 56, type: !459, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!3242 = !DIFile(filename: "/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/usr/include/malloc/_malloc.h", directory: "", checksumkind: CSK_MD5, checksum: "1aca7e652195324aea5e6fff9624ab06")
!3243 = !DILocation(line: 0, scope: !1461)
!3244 = !DILocation(line: 663, column: 13, scope: !1469)
!3245 = !DILocation(line: 663, column: 9, scope: !1469)
!3246 = !DILocation(line: 667, column: 13, scope: !1472)
!3247 = !DILocation(line: 667, column: 9, scope: !1472)
!3248 = !DILocation(line: 671, column: 13, scope: !1475)
!3249 = !DILocation(line: 671, column: 9, scope: !1475)
!3250 = !DILocation(line: 675, column: 13, scope: !1478)
!3251 = !DILocation(line: 675, column: 9, scope: !1478)
!3252 = !DILocation(line: 679, column: 9, scope: !1481)
!3253 = !DILocation(line: 685, column: 1, scope: !1461)
!3254 = distinct !DISubprogram(name: "multadd", scope: !42, file: !42, line: 565, type: !3255, scopeLine: 566, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !3257)
!3255 = !DISubroutineType(types: !3256)
!3256 = !{!40, !40, !31, !31}
!3257 = !{!3258, !3259, !3260, !3261, !3262, !3263, !3264, !3265, !3266}
!3258 = !DILocalVariable(name: "b", arg: 1, scope: !3254, file: !42, line: 565, type: !40)
!3259 = !DILocalVariable(name: "m", arg: 2, scope: !3254, file: !42, line: 565, type: !31)
!3260 = !DILocalVariable(name: "a", arg: 3, scope: !3254, file: !42, line: 565, type: !31)
!3261 = !DILocalVariable(name: "i", scope: !3254, file: !42, line: 567, type: !31)
!3262 = !DILocalVariable(name: "wds", scope: !3254, file: !42, line: 567, type: !31)
!3263 = !DILocalVariable(name: "x", scope: !3254, file: !42, line: 568, type: !1295)
!3264 = !DILocalVariable(name: "carry", scope: !3254, file: !42, line: 570, type: !61)
!3265 = !DILocalVariable(name: "y", scope: !3254, file: !42, line: 570, type: !61)
!3266 = !DILocalVariable(name: "b1", scope: !3254, file: !42, line: 577, type: !40)
!3267 = !DILocation(line: 0, scope: !3254)
!3268 = !DILocation(line: 579, column: 14, scope: !3254)
!3269 = !DILocation(line: 580, column: 12, scope: !3254)
!3270 = !DILocation(line: 582, column: 13, scope: !3254)
!3271 = !DILocation(line: 583, column: 5, scope: !3254)
!3272 = !DILocation(line: 585, column: 13, scope: !3273)
!3273 = distinct !DILexicalBlock(scope: !3254, file: !42, line: 583, column: 8)
!3274 = !DILocation(line: 585, column: 16, scope: !3273)
!3275 = !DILocation(line: 585, column: 28, scope: !3273)
!3276 = !DILocation(line: 586, column: 19, scope: !3273)
!3277 = !DILocation(line: 587, column: 16, scope: !3273)
!3278 = !DILocation(line: 587, column: 11, scope: !3273)
!3279 = !DILocation(line: 587, column: 14, scope: !3273)
!3280 = !DILocation(line: 601, column: 14, scope: !3254)
!3281 = !DILocation(line: 601, column: 18, scope: !3254)
!3282 = !DILocation(line: 601, column: 5, scope: !3273)
!3283 = distinct !{!3283, !3271, !3284, !193}
!3284 = !DILocation(line: 601, column: 23, scope: !3254)
!3285 = !DILocation(line: 602, column: 9, scope: !3286)
!3286 = distinct !DILexicalBlock(scope: !3254, file: !42, line: 602, column: 9)
!3287 = !DILocation(line: 603, column: 23, scope: !3288)
!3288 = distinct !DILexicalBlock(scope: !3289, file: !42, line: 603, column: 13)
!3289 = distinct !DILexicalBlock(scope: !3286, file: !42, line: 602, column: 16)
!3290 = !DILocation(line: 603, column: 17, scope: !3288)
!3291 = !DILocation(line: 604, column: 28, scope: !3292)
!3292 = distinct !DILexicalBlock(scope: !3288, file: !42, line: 603, column: 31)
!3293 = !DILocation(line: 604, column: 29, scope: !3292)
!3294 = !DILocation(line: 0, scope: !1104, inlinedAt: !3295)
!3295 = distinct !DILocation(line: 604, column: 18, scope: !3292)
!3296 = !DILocation(line: 543, column: 11, scope: !1104, inlinedAt: !3295)
!3297 = !DILocation(line: 544, column: 46, scope: !1104, inlinedAt: !3295)
!3298 = !DILocation(line: 544, column: 44, scope: !1104, inlinedAt: !3295)
!3299 = !DILocation(line: 544, column: 49, scope: !1104, inlinedAt: !3295)
!3300 = !DILocation(line: 544, column: 42, scope: !1104, inlinedAt: !3295)
!3301 = !DILocation(line: 544, column: 20, scope: !1104, inlinedAt: !3295)
!3302 = !DILocation(line: 545, column: 10, scope: !1119, inlinedAt: !3295)
!3303 = !DILocation(line: 545, column: 9, scope: !1119, inlinedAt: !3295)
!3304 = !DILocation(line: 0, scope: !1239, inlinedAt: !3305)
!3305 = distinct !DILocation(line: 606, column: 17, scope: !3306)
!3306 = distinct !DILexicalBlock(scope: !3307, file: !42, line: 605, column: 22)
!3307 = distinct !DILexicalBlock(scope: !3292, file: !42, line: 605, column: 17)
!3308 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !3305)
!3309 = !DILocation(line: 607, column: 17, scope: !3306)
!3310 = !DILocation(line: 546, column: 9, scope: !1104, inlinedAt: !3295)
!3311 = !DILocation(line: 546, column: 11, scope: !1104, inlinedAt: !3295)
!3312 = !DILocation(line: 547, column: 9, scope: !1104, inlinedAt: !3295)
!3313 = !DILocation(line: 547, column: 16, scope: !1104, inlinedAt: !3295)
!3314 = !DILocation(line: 548, column: 9, scope: !1104, inlinedAt: !3295)
!3315 = !DILocation(line: 548, column: 14, scope: !1104, inlinedAt: !3295)
!3316 = !DILocation(line: 609, column: 13, scope: !3292)
!3317 = !DILocation(line: 0, scope: !438, inlinedAt: !3318)
!3318 = distinct !DILocation(line: 609, column: 13, scope: !3292)
!3319 = !DILocation(line: 713, column: 9, scope: !448, inlinedAt: !3318)
!3320 = !DILocation(line: 714, column: 16, scope: !450, inlinedAt: !3318)
!3321 = !DILocation(line: 714, column: 9, scope: !450, inlinedAt: !3318)
!3322 = !DILocation(line: 0, scope: !1239, inlinedAt: !3323)
!3323 = distinct !DILocation(line: 610, column: 13, scope: !3292)
!3324 = !DILocation(line: 557, column: 12, scope: !1248, inlinedAt: !3323)
!3325 = !DILocation(line: 612, column: 9, scope: !3292)
!3326 = !DILocation(line: 613, column: 23, scope: !3289)
!3327 = !DILocation(line: 613, column: 12, scope: !3289)
!3328 = !DILocation(line: 613, column: 17, scope: !3289)
!3329 = !DILocation(line: 613, column: 9, scope: !3289)
!3330 = !DILocation(line: 613, column: 21, scope: !3289)
!3331 = !DILocation(line: 614, column: 12, scope: !3289)
!3332 = !DILocation(line: 614, column: 16, scope: !3289)
!3333 = !DILocation(line: 615, column: 5, scope: !3289)
!3334 = !DILocation(line: 617, column: 1, scope: !3254)
!3335 = distinct !DISubprogram(name: "quorem", scope: !42, file: !42, line: 2450, type: !1290, scopeLine: 2451, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !3336)
!3336 = !{!3337, !3338, !3339, !3340, !3341, !3342, !3343, !3344, !3345, !3346, !3347, !3348}
!3337 = !DILocalVariable(name: "b", arg: 1, scope: !3335, file: !42, line: 2450, type: !40)
!3338 = !DILocalVariable(name: "S", arg: 2, scope: !3335, file: !42, line: 2450, type: !40)
!3339 = !DILocalVariable(name: "n", scope: !3335, file: !42, line: 2452, type: !31)
!3340 = !DILocalVariable(name: "bx", scope: !3335, file: !42, line: 2453, type: !1295)
!3341 = !DILocalVariable(name: "bxe", scope: !3335, file: !42, line: 2453, type: !1295)
!3342 = !DILocalVariable(name: "q", scope: !3335, file: !42, line: 2453, type: !7)
!3343 = !DILocalVariable(name: "sx", scope: !3335, file: !42, line: 2453, type: !1295)
!3344 = !DILocalVariable(name: "sxe", scope: !3335, file: !42, line: 2453, type: !1295)
!3345 = !DILocalVariable(name: "borrow", scope: !3335, file: !42, line: 2455, type: !61)
!3346 = !DILocalVariable(name: "carry", scope: !3335, file: !42, line: 2455, type: !61)
!3347 = !DILocalVariable(name: "y", scope: !3335, file: !42, line: 2455, type: !61)
!3348 = !DILocalVariable(name: "ys", scope: !3335, file: !42, line: 2455, type: !61)
!3349 = !DILocation(line: 0, scope: !3335)
!3350 = !DILocation(line: 2463, column: 12, scope: !3335)
!3351 = !DILocation(line: 2468, column: 12, scope: !3352)
!3352 = distinct !DILexicalBlock(scope: !3335, file: !42, line: 2468, column: 9)
!3353 = !DILocation(line: 2468, column: 16, scope: !3352)
!3354 = !DILocation(line: 2470, column: 13, scope: !3335)
!3355 = !DILocation(line: 2471, column: 16, scope: !3335)
!3356 = !DILocation(line: 2471, column: 14, scope: !3335)
!3357 = !DILocation(line: 2472, column: 13, scope: !3335)
!3358 = !DILocation(line: 2473, column: 14, scope: !3335)
!3359 = !DILocation(line: 2474, column: 9, scope: !3335)
!3360 = !DILocation(line: 2474, column: 17, scope: !3335)
!3361 = !DILocation(line: 2474, column: 22, scope: !3335)
!3362 = !DILocation(line: 2474, column: 14, scope: !3335)
!3363 = !DILocation(line: 2479, column: 9, scope: !3364)
!3364 = distinct !DILexicalBlock(scope: !3335, file: !42, line: 2479, column: 9)
!3365 = !DILocation(line: 2482, column: 9, scope: !3366)
!3366 = distinct !DILexicalBlock(scope: !3364, file: !42, line: 2479, column: 12)
!3367 = !DILocation(line: 0, scope: !3366)
!3368 = !DILocation(line: 2484, column: 21, scope: !3369)
!3369 = distinct !DILexicalBlock(scope: !3366, file: !42, line: 2482, column: 12)
!3370 = !DILocation(line: 2484, column: 18, scope: !3369)
!3371 = !DILocation(line: 2484, column: 24, scope: !3369)
!3372 = !DILocation(line: 2484, column: 36, scope: !3369)
!3373 = !DILocation(line: 2485, column: 24, scope: !3369)
!3374 = !DILocation(line: 2486, column: 17, scope: !3369)
!3375 = !DILocation(line: 2486, column: 27, scope: !3369)
!3376 = !DILocation(line: 2486, column: 39, scope: !3369)
!3377 = !DILocation(line: 2487, column: 24, scope: !3369)
!3378 = !DILocation(line: 2487, column: 30, scope: !3369)
!3379 = !DILocation(line: 2488, column: 21, scope: !3369)
!3380 = !DILocation(line: 2488, column: 16, scope: !3369)
!3381 = !DILocation(line: 2488, column: 19, scope: !3369)
!3382 = !DILocation(line: 2508, column: 21, scope: !3366)
!3383 = !DILocation(line: 2508, column: 9, scope: !3369)
!3384 = distinct !{!3384, !3365, !3385, !193}
!3385 = !DILocation(line: 2508, column: 27, scope: !3366)
!3386 = !DILocation(line: 2509, column: 14, scope: !3387)
!3387 = distinct !DILexicalBlock(scope: !3366, file: !42, line: 2509, column: 13)
!3388 = !DILocation(line: 2509, column: 13, scope: !3387)
!3389 = !DILocation(line: 972, column: 12, scope: !1289, inlinedAt: !3390)
!3390 = distinct !DILocation(line: 2516, column: 9, scope: !3391)
!3391 = distinct !DILexicalBlock(scope: !3335, file: !42, line: 2516, column: 9)
!3392 = !DILocation(line: 2511, column: 20, scope: !3393)
!3393 = distinct !DILexicalBlock(scope: !3387, file: !42, line: 2509, column: 20)
!3394 = !DILocation(line: 2511, column: 26, scope: !3393)
!3395 = !DILocation(line: 2511, column: 31, scope: !3393)
!3396 = !DILocation(line: 2511, column: 35, scope: !3393)
!3397 = !DILocation(line: 2511, column: 34, scope: !3393)
!3398 = !DILocation(line: 2511, column: 13, scope: !3393)
!3399 = !DILocation(line: 2512, column: 17, scope: !3393)
!3400 = distinct !{!3400, !3398, !3401, !193}
!3401 = !DILocation(line: 2512, column: 19, scope: !3393)
!3402 = !DILocation(line: 2513, column: 20, scope: !3393)
!3403 = !DILocation(line: 2514, column: 9, scope: !3393)
!3404 = !DILocation(line: 0, scope: !1289, inlinedAt: !3390)
!3405 = !DILocation(line: 973, column: 12, scope: !1289, inlinedAt: !3390)
!3406 = !DILocation(line: 980, column: 11, scope: !1306, inlinedAt: !3390)
!3407 = !DILocation(line: 983, column: 14, scope: !1289, inlinedAt: !3390)
!3408 = !DILocation(line: 985, column: 14, scope: !1289, inlinedAt: !3390)
!3409 = !DILocation(line: 986, column: 5, scope: !1289, inlinedAt: !3390)
!3410 = !DILocation(line: 987, column: 14, scope: !1313, inlinedAt: !3390)
!3411 = !DILocation(line: 987, column: 13, scope: !1313, inlinedAt: !3390)
!3412 = !DILocation(line: 987, column: 23, scope: !1313, inlinedAt: !3390)
!3413 = !DILocation(line: 987, column: 22, scope: !1313, inlinedAt: !3390)
!3414 = !DILocation(line: 987, column: 19, scope: !1313, inlinedAt: !3390)
!3415 = !DILocation(line: 988, column: 24, scope: !1313, inlinedAt: !3390)
!3416 = !DILocation(line: 988, scope: !1313, inlinedAt: !3390)
!3417 = !DILocation(line: 989, column: 16, scope: !1324, inlinedAt: !3390)
!3418 = !DILocation(line: 2516, column: 19, scope: !3391)
!3419 = !DILocation(line: 2522, column: 9, scope: !3420)
!3420 = distinct !DILexicalBlock(scope: !3391, file: !42, line: 2516, column: 25)
!3421 = !DILocation(line: 0, scope: !3420)
!3422 = !DILocation(line: 2524, column: 21, scope: !3423)
!3423 = distinct !DILexicalBlock(scope: !3420, file: !42, line: 2522, column: 12)
!3424 = !DILocation(line: 2524, column: 18, scope: !3423)
!3425 = !DILocation(line: 2526, column: 17, scope: !3423)
!3426 = !DILocation(line: 2526, column: 39, scope: !3423)
!3427 = !DILocation(line: 2527, column: 24, scope: !3423)
!3428 = !DILocation(line: 2527, column: 30, scope: !3423)
!3429 = !DILocation(line: 2528, column: 21, scope: !3423)
!3430 = !DILocation(line: 2528, column: 16, scope: !3423)
!3431 = !DILocation(line: 2528, column: 19, scope: !3423)
!3432 = !DILocation(line: 2548, column: 21, scope: !3420)
!3433 = !DILocation(line: 2548, column: 9, scope: !3423)
!3434 = distinct !{!3434, !3419, !3435, !193}
!3435 = !DILocation(line: 2548, column: 27, scope: !3420)
!3436 = !DILocation(line: 2517, column: 10, scope: !3420)
!3437 = !DILocation(line: 2550, column: 18, scope: !3420)
!3438 = !DILocation(line: 2551, column: 14, scope: !3439)
!3439 = distinct !DILexicalBlock(scope: !3420, file: !42, line: 2551, column: 13)
!3440 = !DILocation(line: 2551, column: 13, scope: !3439)
!3441 = !DILocation(line: 2552, column: 20, scope: !3442)
!3442 = distinct !DILexicalBlock(scope: !3439, file: !42, line: 2551, column: 20)
!3443 = !DILocation(line: 2552, column: 26, scope: !3442)
!3444 = !DILocation(line: 2552, column: 31, scope: !3442)
!3445 = !DILocation(line: 2552, column: 35, scope: !3442)
!3446 = !DILocation(line: 2552, column: 34, scope: !3442)
!3447 = !DILocation(line: 2552, column: 13, scope: !3442)
!3448 = !DILocation(line: 2553, column: 17, scope: !3442)
!3449 = distinct !{!3449, !3447, !3450, !193}
!3450 = !DILocation(line: 2553, column: 19, scope: !3442)
!3451 = !DILocation(line: 2554, column: 20, scope: !3442)
!3452 = !DILocation(line: 2555, column: 9, scope: !3442)
!3453 = !DILocation(line: 2558, column: 1, scope: !3335)
!3454 = !DISubprogram(name: "free", scope: !3242, file: !3242, line: 58, type: !3455, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!3455 = !DISubroutineType(types: !3456)
!3456 = !{null, !32}
!3457 = distinct !DISubprogram(name: "ruby_hdtoa", scope: !42, file: !42, line: 3428, type: !3458, scopeLine: 3429, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !3460)
!3458 = !DISubroutineType(types: !3459)
!3459 = !{!27, !34, !38, !31, !157, !157, !262}
!3460 = !{!3461, !3462, !3463, !3464, !3465, !3466, !3467, !3468, !3469, !3470, !3471, !3472, !3473, !3476}
!3461 = !DILocalVariable(name: "d", arg: 1, scope: !3457, file: !42, line: 3428, type: !34)
!3462 = !DILocalVariable(name: "xdigs", arg: 2, scope: !3457, file: !42, line: 3428, type: !38)
!3463 = !DILocalVariable(name: "ndigits", arg: 3, scope: !3457, file: !42, line: 3428, type: !31)
!3464 = !DILocalVariable(name: "decpt", arg: 4, scope: !3457, file: !42, line: 3428, type: !157)
!3465 = !DILocalVariable(name: "sign", arg: 5, scope: !3457, file: !42, line: 3428, type: !157)
!3466 = !DILocalVariable(name: "rve", arg: 6, scope: !3457, file: !42, line: 3428, type: !262)
!3467 = !DILocalVariable(name: "u", scope: !3457, file: !42, line: 3430, type: !587)
!3468 = !DILocalVariable(name: "s", scope: !3457, file: !42, line: 3431, type: !27)
!3469 = !DILocalVariable(name: "s0", scope: !3457, file: !42, line: 3431, type: !27)
!3470 = !DILocalVariable(name: "bufsize", scope: !3457, file: !42, line: 3432, type: !31)
!3471 = !DILocalVariable(name: "manh", scope: !3457, file: !42, line: 3433, type: !36)
!3472 = !DILocalVariable(name: "manl", scope: !3457, file: !42, line: 3433, type: !36)
!3473 = !DILocalVariable(name: "redux", scope: !3474, file: !42, line: 3477, type: !33)
!3474 = distinct !DILexicalBlock(scope: !3475, file: !42, line: 3476, column: 40)
!3475 = distinct !DILexicalBlock(scope: !3457, file: !42, line: 3476, column: 6)
!3476 = !DILocalVariable(name: "offset", scope: !3474, file: !42, line: 3478, type: !31)
!3477 = !DILocation(line: 0, scope: !3457)
!3478 = !DILocation(line: 3436, column: 6, scope: !3479)
!3479 = distinct !DILexicalBlock(scope: !3457, file: !42, line: 3436, column: 6)
!3480 = !DILocation(line: 3436, column: 15, scope: !3479)
!3481 = !DILocation(line: 0, scope: !3479)
!3482 = !DILocalVariable(name: "__x", arg: 1, scope: !3483, file: !1698, line: 228, type: !34)
!3483 = distinct !DISubprogram(name: "__inline_isinfd", scope: !1698, file: !1698, line: 228, type: !3484, scopeLine: 228, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !3486)
!3484 = !DISubroutineType(types: !3485)
!3485 = !{!31, !34}
!3486 = !{!3482}
!3487 = !DILocation(line: 0, scope: !3483, inlinedAt: !3488)
!3488 = distinct !DILocation(line: 3444, column: 6, scope: !3489)
!3489 = distinct !DILexicalBlock(scope: !3457, file: !42, line: 3444, column: 6)
!3490 = !DILocation(line: 229, column: 32, scope: !3483, inlinedAt: !3488)
!3491 = !DILocation(line: 3444, column: 6, scope: !3489)
!3492 = !DILocation(line: 3445, column: 13, scope: !3493)
!3493 = distinct !DILexicalBlock(scope: !3489, file: !42, line: 3444, column: 16)
!3494 = !DILocation(line: 0, scope: !2416, inlinedAt: !3495)
!3495 = distinct !DILocation(line: 3446, column: 13, scope: !3493)
!3496 = !DILocation(line: 2579, column: 14, scope: !2416, inlinedAt: !3495)
!3497 = !DILocation(line: 2580, column: 10, scope: !2428, inlinedAt: !3495)
!3498 = !DILocation(line: 2580, column: 9, scope: !2428, inlinedAt: !3495)
!3499 = !DILocation(line: 2581, column: 16, scope: !2416, inlinedAt: !3495)
!3500 = !DILocation(line: 2581, column: 5, scope: !2416, inlinedAt: !3495)
!3501 = !DILocation(line: 2582, column: 9, scope: !2433, inlinedAt: !3495)
!3502 = !DILocation(line: 2583, column: 9, scope: !2433, inlinedAt: !3495)
!3503 = !DILocalVariable(name: "__x", arg: 1, scope: !3504, file: !1698, line: 237, type: !34)
!3504 = distinct !DISubprogram(name: "__inline_isnand", scope: !1698, file: !1698, line: 237, type: !3484, scopeLine: 237, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !3505)
!3505 = !{!3503}
!3506 = !DILocation(line: 0, scope: !3504, inlinedAt: !3507)
!3507 = distinct !DILocation(line: 3448, column: 11, scope: !3508)
!3508 = distinct !DILexicalBlock(scope: !3489, file: !42, line: 3448, column: 11)
!3509 = !DILocation(line: 238, column: 16, scope: !3504, inlinedAt: !3507)
!3510 = !DILocation(line: 3448, column: 11, scope: !3508)
!3511 = !DILocation(line: 3449, column: 13, scope: !3512)
!3512 = distinct !DILexicalBlock(scope: !3508, file: !42, line: 3448, column: 21)
!3513 = !DILocation(line: 0, scope: !2416, inlinedAt: !3514)
!3514 = distinct !DILocation(line: 3450, column: 13, scope: !3512)
!3515 = !DILocation(line: 2579, column: 14, scope: !2416, inlinedAt: !3514)
!3516 = !DILocation(line: 2580, column: 10, scope: !2428, inlinedAt: !3514)
!3517 = !DILocation(line: 2580, column: 9, scope: !2428, inlinedAt: !3514)
!3518 = !DILocation(line: 2581, column: 16, scope: !2416, inlinedAt: !3514)
!3519 = !DILocation(line: 2581, column: 5, scope: !2416, inlinedAt: !3514)
!3520 = !DILocation(line: 2582, column: 9, scope: !2433, inlinedAt: !3514)
!3521 = !DILocation(line: 2583, column: 9, scope: !2433, inlinedAt: !3514)
!3522 = !DILocation(line: 3452, column: 13, scope: !3523)
!3523 = distinct !DILexicalBlock(scope: !3508, file: !42, line: 3452, column: 11)
!3524 = !DILocation(line: 3453, column: 13, scope: !3525)
!3525 = distinct !DILexicalBlock(scope: !3523, file: !42, line: 3452, column: 21)
!3526 = !DILocation(line: 0, scope: !2416, inlinedAt: !3527)
!3527 = distinct !DILocation(line: 3454, column: 13, scope: !3525)
!3528 = !DILocation(line: 2579, column: 14, scope: !2416, inlinedAt: !3527)
!3529 = !DILocation(line: 2580, column: 10, scope: !2428, inlinedAt: !3527)
!3530 = !DILocation(line: 2580, column: 9, scope: !2428, inlinedAt: !3527)
!3531 = !DILocation(line: 2581, column: 16, scope: !2416, inlinedAt: !3527)
!3532 = !DILocation(line: 2581, column: 31, scope: !2416, inlinedAt: !3527)
!3533 = !DILocation(line: 2582, column: 9, scope: !2433, inlinedAt: !3527)
!3534 = !DILocation(line: 3456, column: 11, scope: !3535)
!3535 = distinct !DILexicalBlock(scope: !3523, file: !42, line: 3456, column: 11)
!3536 = !DILocation(line: 0, scope: !3535)
!3537 = !DILocation(line: 3464, column: 14, scope: !3538)
!3538 = distinct !DILexicalBlock(scope: !3457, file: !42, line: 3464, column: 6)
!3539 = !DILocation(line: 3471, column: 21, scope: !3457)
!3540 = !DILocation(line: 3471, column: 12, scope: !3457)
!3541 = !DILocation(line: 3472, column: 7, scope: !3457)
!3542 = !DILocation(line: 3473, column: 14, scope: !3543)
!3543 = distinct !DILexicalBlock(scope: !3457, file: !42, line: 3473, column: 13)
!3544 = !DILocation(line: 3473, column: 13, scope: !3543)
!3545 = !DILocation(line: 3476, column: 24, scope: !3475)
!3546 = !DILocation(line: 3485, column: 9, scope: !3457)
!3547 = !DILocation(line: 0, scope: !3474)
!3548 = !DILocation(line: 3478, column: 18, scope: !3474)
!3549 = !DILocation(line: 3479, column: 3, scope: !3474)
!3550 = !DILocation(line: 3480, column: 7, scope: !3474)
!3551 = !DILocation(line: 3481, column: 7, scope: !3474)
!3552 = !DILocation(line: 3482, column: 13, scope: !3474)
!3553 = !DILocation(line: 3482, column: 25, scope: !3474)
!3554 = !DILocation(line: 3482, column: 10, scope: !3474)
!3555 = !DILocation(line: 3483, column: 2, scope: !3474)
!3556 = !DILocation(line: 3487, column: 6, scope: !3457)
!3557 = !DILocation(line: 3488, scope: !3558)
!3558 = distinct !DILexicalBlock(scope: !3457, file: !42, line: 3488, column: 2)
!3559 = !DILocation(line: 3488, column: 21, scope: !3560)
!3560 = distinct !DILexicalBlock(scope: !3558, file: !42, line: 3488, column: 2)
!3561 = !DILocation(line: 3488, column: 2, scope: !3558)
!3562 = !DILocation(line: 3486, column: 9, scope: !3457)
!3563 = !DILocation(line: 3489, column: 20, scope: !3564)
!3564 = distinct !DILexicalBlock(scope: !3560, file: !42, line: 3488, column: 42)
!3565 = !DILocation(line: 3489, column: 44, scope: !3564)
!3566 = !DILocation(line: 3489, column: 8, scope: !3564)
!3567 = !DILocation(line: 3489, column: 6, scope: !3564)
!3568 = !DILocation(line: 3490, column: 22, scope: !3564)
!3569 = !DILocation(line: 3491, column: 8, scope: !3564)
!3570 = distinct !{!3570, !2733}
!3571 = distinct !{!3571, !3561, !3572, !193}
!3572 = !DILocation(line: 3492, column: 2, scope: !3558)
!3573 = !DILocation(line: 3495, column: 14, scope: !3574)
!3574 = distinct !DILexicalBlock(scope: !3457, file: !42, line: 3495, column: 6)
!3575 = !DILocation(line: 3496, scope: !3576)
!3576 = distinct !DILexicalBlock(scope: !3577, file: !42, line: 3496, column: 3)
!3577 = distinct !DILexicalBlock(scope: !3574, file: !42, line: 3495, column: 19)
!3578 = !DILocation(line: 3496, column: 38, scope: !3579)
!3579 = distinct !DILexicalBlock(scope: !3576, file: !42, line: 3496, column: 3)
!3580 = !DILocation(line: 3496, column: 27, scope: !3579)
!3581 = !DILocation(line: 3496, column: 43, scope: !3579)
!3582 = !DILocation(line: 3496, column: 3, scope: !3576)
!3583 = distinct !{!3583, !3582, !3584, !193}
!3584 = !DILocation(line: 3497, column: 4, scope: !3576)
!3585 = !DILocation(line: 3500, column: 9, scope: !3457)
!3586 = !DILocation(line: 3501, column: 5, scope: !3457)
!3587 = !DILocation(line: 3502, column: 10, scope: !3588)
!3588 = distinct !DILexicalBlock(scope: !3457, file: !42, line: 3502, column: 6)
!3589 = !DILocation(line: 3505, column: 1, scope: !3457)
