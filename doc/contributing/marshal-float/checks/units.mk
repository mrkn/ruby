.PHONY: proof-ir
proof-ir:
	$(CC) $(CFLAGS) $(XCFLAGS) $(CPPFLAGS) $(PROOF_FLAGS) -g0 -S -emit-llvm $(PROOF_SOURCE) -o $(PROOF_OUTPUT)

.PHONY: proof-edge-reader
proof-edge-reader:
	$(CC) $(CFLAGS) $(XCFLAGS) $(CPPFLAGS) -c $(PROOF_SOURCE) -o $(PROOF_OUTPUT).o
	$(CC) $(EXE_LDFLAGS) $(XLDFLAGS) $(PROOF_OUTPUT).o $(MINIOBJS) $(COMMONOBJS) $(MAINLIBS) -o $(PROOF_OUTPUT)
