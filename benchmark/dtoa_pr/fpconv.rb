# Install the receiver before the suite prepares inputs or starts timing.
# ext/-test-/float/fpconv_to_s.c formats json.gem's Grisu2 digits in Ruby notation.
require '-test-/float'
Bug::Float.use_float_to_s(:fpconv)
