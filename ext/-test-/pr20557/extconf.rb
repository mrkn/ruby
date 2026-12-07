# frozen_string_literal: true
$INCFLAGS << " -I$(topdir) -I$(top_srcdir)"
create_makefile("-test-/pr20557")
