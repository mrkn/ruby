# frozen_string_literal: true

module DtoaApiBenchmark
  def self.values(name)
    File.binread(File.join(ENV.fetch('RUBY_DTOA_API_DATA'), "#{name}.bin")).unpack('d*')
  end

  def self.payload
    File.binread(File.join(ENV.fetch('RUBY_DTOA_API_DATA'), 'marshal.dump'))
  end
end
