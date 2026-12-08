# Only the json.gem library comparison uses a test extension. Its writer
# produces the digits and the host formats a US-ASCII Ruby String.
require '-test-/float'
Bug::Float.use_float_to_s(:fpconv)
