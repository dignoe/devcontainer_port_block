#!/usr/bin/env ruby
# frozen_string_literal: true

# Deterministic port block allocator for the dynamic/private range (49152–65535).
# Block size = 2^bitlength, where bitlength ∈ [3, 7] (8 .. 128 ports).
#
# Usage:
#   ruby port_block.rb <project_id> [-l <bitlength>] [-ns <namespace>]
#
# Examples:
#   ruby port_block.rb my-drupal-app
#   ruby port_block.rb api-service -l 7 -ns company-foo
#
# Output: list of ports (and a summary to STDERR)

require 'digest'

MIN_PORT = 49_152
MAX_PORT = 65_535

def parse_args!(argv)
  bitlength = 3 # default
  namespace = nil

  project_id = argv.shift
  abort "Usage: ruby #{File.basename($0)} <project_id> [-l <bitlength>] [-ns <namespace>]" if project_id.nil?

  # collect flags first
  while argv.any? && argv.first.start_with?('-')
    opt = argv.shift
    warn "Processing flag: #{opt}" # Debug output
    case opt
    when '-l'
      val = argv.shift or abort '-l requires a value'
      bitlength = begin
        Integer(val)
      rescue StandardError
        abort('-l value must be an integer')
      end
      abort 'bitlength must be between 3 and 7' unless (3..7).include?(bitlength)
    when '-ns'
      namespace = argv.shift or abort '-ns requires a value'
      warn "Setting namespace to: #{namespace}" # Debug output
    else
      abort "Unknown flag: #{opt}"
    end
  end

  warn "Final values: bitlength=#{bitlength}, project_id=#{project_id}, namespace=#{namespace}" # Debug output
  [bitlength, project_id, namespace]
end

def port_block(bitlength, project_id, namespace = nil)
  block_size  = 1 << bitlength
  total_ports = MAX_PORT - MIN_PORT + 1
  num_blocks  = total_ports / block_size

  # Deterministic hash → block index
  key = [namespace, project_id].compact.join('::')
  h   = Digest::SHA256.hexdigest(key).to_i(16)
  block_index = h % num_blocks

  start_port = MIN_PORT + (block_index * block_size)
  end_port   = start_port + block_size - 1

  (start_port..end_port).to_a
end

if __FILE__ == $0
  bitlength, project_id, namespace = parse_args!(ARGV)
  ports = port_block(bitlength, project_id, namespace)

  warn "bitlength=#{bitlength} (block size=#{ports.size})"
  warn "project_id=#{project_id}  namespace=#{namespace || '(none)'}"
  warn "range=#{ports.first}-#{ports.last}"

  puts ports.join(', ')
end
