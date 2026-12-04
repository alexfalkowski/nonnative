# frozen_string_literal: true

require 'simplecov'
require 'simplecov-cobertura'
require 'rbconfig'
require 'fileutils'
require 'tempfile'
require 'tmpdir'
require 'net/http'
require 'stringio'

formatters = [SimpleCov::Formatter::HTMLFormatter, SimpleCov::Formatter::CoberturaFormatter]
SimpleCov.formatter = SimpleCov::Formatter::MultiFormatter.new(formatters)
SimpleCov.command_name(ENV.fetch('COVERAGE_NAME', 'Features'))
SimpleCov.start do
  skip '/features/'
  skip '/test/'
  skip 'lib/nonnative/cucumber.rb'
  coverage_dir 'test/reports'
end

require 'nonnative'
