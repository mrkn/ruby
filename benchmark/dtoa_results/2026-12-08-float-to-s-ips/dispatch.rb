# frozen_string_literal: true
require 'json'
require '-test-/float'
require '-test-/pr20557'

out, worker, *ruby = ARGV
document = JSON.parse(File.read(File.join(out, 'jobs.json')))
original = RubyVM::InstructionSequence.compile_option
observations = []
mixed = document.fetch('benchmark').select { |job| job.fetch('pool') == 'mixed' }
mixed.each do |job|
  public_receiver = job.fetch('path') == 'receiver'
  settings = public_receiver ? [true, false] : [true]
  Bug::Float.use_schubfach_to_s if public_receiver && job.fetch('algo') == 'schubfach'
  settings.each do |specialized|
    RubyVM::InstructionSequence.compile_option = original.merge(specialized_instruction: specialized)
    scope = Object.new.instance_eval { binding }
    scope.eval('values = Array.new(128) {|n| n / 17.0}')
    block = scope.eval("-> { #{job.fetch('script')} }")
    disasm = RubyVM::InstructionSequence.of(block).disasm
    method_id = job.fetch('script')[/\.(\w+)(?:\(value\))?\}/, 1].to_sym
    instructions = disasm.lines.select { |l| l.include?("mid:#{method_id},") }
    expected = specialized ? 'opt_send_without_block' : 'send'
    raise "unexpected dispatch" unless instructions.size == 1 && instructions.first.split[1] == expected
    calls = 0
    TracePoint.new(:c_call) { |tp| calls += 1 if tp.method_id == method_id }.enable { block.call }
    raise "elided call: #{job.fetch('name')}" unless calls == 128
    observations << {job: job.fetch('name'), specialized: specialized, native_calls: calls,
                     instruction: instructions.first.strip}
  end
end
RubyVM::InstructionSequence.compile_option = original
File.write(File.join(out, 'bytecode.json'), JSON.pretty_generate(observations) + "\n")

# The prelude runs before the worker compiles the job's warmup and timed lambda.
# The timer itself stays compiled with exactly the same options in both cases.
doc = {'prelude' => document.fetch('prelude') + "\n" + <<~'RUBY', 'benchmark' => mixed.select { |job| job.fetch('path') == 'receiver' }}
  RubyVM::InstructionSequence.compile_option = RubyVM::InstructionSequence.compile_option.merge(
    specialized_instruction: ENV.fetch('DTOA_SPECIALIZED') == '1')
RUBY
path = File.join(out, 'dispatch-jobs.json')
File.write(path, JSON.generate(doc))
File.open(File.join(out, 'dispatch-samples.jsonl'), 'wx') do |f|
  7.times do |r|
    # Alternate both the backend order and which version runs first in each pair.
    indices = r.even? ? [0, 1] : [1, 0]
    indices.each do |i|
      variants = (r + i).even? ? [true, false] : [false, true]
      variants.each do |enabled|
        setting = {'DTOA_SPECIALIZED' => (enabled ? '1' : '0')}
        line = IO.popen(setting, [*ruby, worker, path, i.to_s, '1.5'], &:read)
        raise 'worker failed' unless $?.success?
        row = JSON.parse(line)
        job = doc.fetch('benchmark').fetch(i)
        raise 'incomplete control' unless row['job'] == job['name'] && row['cpu_seconds'] >= 1.5 &&
          row['values'] == row['operations'] && row['values'] == row['passes'] * 1_700_000
        row.merge!('specialized' => enabled, 'round' => r+1, 'algo' => job.fetch('algo'))
        f.puts(JSON.generate(row))
        f.flush
      end
    end
  end
end
