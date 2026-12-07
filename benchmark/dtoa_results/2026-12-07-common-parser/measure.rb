# frozen_string_literal: true
require 'json'
require 'digest'
require 'digest/sha2'
bundle, pools, output, action = ARGV
require File.join(bundle, 'shortest_kernel.bundle')
def magnitudes(path)
  File.binread(path).unpack('d*').map!(&:abs).pack('d*').freeze
end

if %w[verify verify-grouped].include?(action)
  require '-test-/pr20557'
  checks = {}
  %w[mixed edges].each do |name|
    data = magnitudes(File.join(name == 'mixed' ? pools : output, name + '.bin'))
    oracle = File.binread(File.join(output, name + '.oracle'))
    checks[name] = {values: data.bytesize / 8, fpconv_different: ShortestKernel.verify(data, oracle),
                    oracle_sha256: Digest::SHA256.hexdigest(oracle)}
  end
  parse_dir, api_dir = ARGV[4, 2]
  checks[:parse] = %w[decimal17 halfway hex].to_h do |name|
    values = File.readlines(File.join(parse_dir, name + '.txt'), chomp: true)
    expected = File.binread(File.join(parse_dir, name + '.bits'))
    actual = values.map {|s| name == 'hex' ? Float(s) : s.to_f}.pack('G*')
    extension = values.map {|s| Bug::PR20557.parse(s)}.pack('G*')
    raise name unless actual == expected && extension == expected
    [name, values.length]
  end
  packed = Marshal.load(File.binread(File.join(api_dir, 'marshal.dump'))).pack('d*')
  raise 'Marshal.load' unless packed == File.binread(File.join(api_dir, 'marshal.bin'))
  checks[:marshal_values] = packed.bytesize / 8
  checks[:ruby] = RUBY_DESCRIPTION
  filename = action == 'verify' ? 'verification.json' : 'grouped-verification.json'
  File.write(File.join(output, filename), JSON.pretty_generate(checks) + "\n")
  exit
end

modes = case action
        when 'measure' then [0, 1, 2]
        when 'measure-digits' then [2]
        else raise 'expected measure or measure-digits'
        end
names = %w[zmij pr20557 schubfach gay fpconv]
stages = %w[native canonical digits]
pool_names = ['mixed'] + (1..17).map {|n| 'd%02d' % n}
inputs = pool_names.to_h {|s| [s, magnitudes(File.join(pools, s + '.bin'))]}
clock = Process::CLOCK_PROCESS_CPUTIME_ID
File.open(File.join(output, 'samples.jsonl'), 'wx') do |file|
  7.times do |round|
    ordered = pool_names.rotate(round)
    ordered.reverse! if round.odd?
    ordered.each do |pool|
      data = inputs.fetch(pool)
      target = pool == 'mixed' ? 1.0 : 0.10
      modes.rotate(round % modes.length).each do |mode|
        variants = (mode == 2 ? (0...5).to_a : (0...3).to_a).rotate(round)
        variants.reverse! if round.odd?
        variants.each do |i|
          2.times {ShortestKernel.run(data, mode, i)}
          GC.start
          passes = 0
          start = Process.clock_gettime(clock)
          wall_start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
          loop do
            ShortestKernel.run(data, mode, i)
            passes += 1
            break if Process.clock_gettime(clock) - start >= target
          end
          cpu = Process.clock_gettime(clock) - start
          wall = Process.clock_gettime(Process::CLOCK_MONOTONIC) - wall_start
          row = {round: round+1, pool: pool, stage: stages[mode], algorithm: names[i], passes: passes,
                 values: passes*(data.bytesize/8), cpu_seconds: cpu, wall_seconds: wall}
          file.puts(JSON.generate(row))
          file.flush
        end
      end
    end
    puts "round #{round+1}/7"
    STDOUT.flush
  end
end
