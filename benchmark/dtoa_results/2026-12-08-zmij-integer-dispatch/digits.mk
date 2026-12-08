.PHONY: compared-digits
compared-digits:
	$(CC) $(CFLAGS) $(XCFLAGS) $(CPPFLAGS) -URUBY_EXPORT -c $(DIGIT_SRC) -o $(DIGIT_OUT)/digits.o
	$(CC) -bundle -undefined dynamic_lookup $(DIGIT_OUT)/digits.o suite_dtoa.o suite_zmij.o suite_fpconv.o suite_fpfmt.o suite_schubfach.o float_conv.o -o $(DIGIT_OUT)/digits.bundle
