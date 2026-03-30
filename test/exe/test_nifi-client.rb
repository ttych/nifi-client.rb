# frozen_string_literal: true

require 'test_helper'
require_relative '../../exe/nifi-client'

class TestNiFiClient < Minitest::Test
  def test_global_options_parsing
    cmd = NiFiClient.new(
      '--url', 'https://test.com',
      '--user', 'admin',
      '--password', 'secret',
      '--ca-cert', '/path/to/cert',
      'process-group', 'list'
    )

    assert_equal 'https://test.com', cmd.url
    assert_equal 'admin', cmd.user
    assert_equal 'secret', cmd.password
    assert_equal '/path/to/cert', cmd.ca_cert
  end

  def test_processor_command_structure
    cmd = NiFiClient::Processor::Start.new('processor-123')

    assert_equal 'processor-123', cmd.id
  end
end
