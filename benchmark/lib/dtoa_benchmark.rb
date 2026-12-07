# frozen_string_literal: true

module DtoaBenchmark
  BACKENDS = [:dtoa, :zmij, :fpconv, :schubfach].freeze
  DATA_DIR = ENV.fetch('RUBY_DTOA_DATA') {
    File.expand_path('../../build-benchmark/dtoa-data', __dir__)
  }

  # Select a zero-argument C method once, before preparing inputs and timing.
  def self.use_float_to_s(backend)
    if backend == :fpfmt
      require '-test-/pr20557'
      Bug::PR20557.use_float_to_s
    else
      require '-test-/float'
      Bug::Float.use_float_to_s(backend)
    end
  end

  def self.check_json_version
    require 'json'
    return if %w[3.1.0 3.2.0].include?(JSON::VERSION)

    raise "untested json.gem #{JSON::VERSION} for the fpconv comparison"
  end

  def self.packed(name)
    File.binread(File.join(DATA_DIR, "#{name}.bin"))
  end

  def self.values(name)
    packed(name).unpack('d*')
  end

  def self.generate(per_digit: 100_000)
    require 'fileutils'
    require 'json'
    require 'digest'
    FileUtils.mkdir_p(DATA_DIR)
    all = Bug::Float.dtoa_generate(per_digit)
    pools = {}
    1.upto(17) do |digit|
      pools["d%02d" % digit] = all.byteslice((digit - 1) * per_digit * 8, per_digit * 8)
    end
    mixed = all.unpack('d*').shuffle(random: Random.new(0))
    pools['mixed'] = mixed.pack('d*')
    edges = [0.0, -0.0, Float::MIN, Float::MAX, 0.0.next_float,
             Float::MIN.prev_float, 0.1, 2.675, 5.015, 5.025, 1e23]
    pools['precision'] = (edges + mixed.take(1_000 - edges.length)).pack('d*')
    metadata = {
      'ruby' => RUBY_DESCRIPTION,
      'per_digit' => per_digit,
      'lcg_seed' => 0,
      'shuffle_seed' => 0,
      'packing' => 'native double (d*)',
      'rounding' => 'libc snprintf %.*g followed by libc strtod; retry nonfinite results',
      'source' => 'fmtlib/dtoa-benchmark@5c3e325f9b100d4207fbee105fbd704588dcd87e',
      'pools' => {},
    }
    pools.each do |name, bytes|
      File.binwrite(File.join(DATA_DIR, "#{name}.bin"), bytes)
      metadata['pools'][name] = {
        'count' => bytes.bytesize / 8,
        'sha256' => Digest::SHA256.hexdigest(bytes),
      }
    end
    File.write(File.join(DATA_DIR, 'metadata.json'), JSON.pretty_generate(metadata) + "\n")
    metadata
  end
end

if $0 == __FILE__
  require '-test-/float'
  puts DtoaBenchmark.generate.fetch('pools').transform_values {|pool| pool.fetch('count')}
end
