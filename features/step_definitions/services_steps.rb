# frozen_string_literal: true

Given('I configure the system programmatically with services') do
  configure_with_defaults do |config|
    add_service(
      config,
      name: 'service_1',
      host: '127.0.0.1',
      port: 20_006,
      proxy: { kind: 'fault_injection', host: '127.0.0.1', port: 30_000, log: 'test/reports/proxy_service_1.log', wait: 0.1, options: { delay: 0.1 } }
    )
  end
end

Given('I configure the system programmatically with services with jitter') do
  configure_with_defaults do |config|
    add_service(
      config,
      name: 'service_1',
      host: '127.0.0.1',
      port: 20_006,
      proxy: { kind: 'fault_injection', host: '127.0.0.1', port: 30_000, log: 'test/reports/proxy_service_1.log', wait: 0.1,
               options: { delay: 0.2, jitter: 0.1 } }
    )
  end
end

Given('I configure the system programmatically with services with a negative delay') do
  configure_with_defaults do |config|
    add_service(
      config,
      name: 'service_1',
      host: '127.0.0.1',
      port: 20_006,
      proxy: { kind: 'fault_injection', host: '127.0.0.1', port: 30_000, log: 'test/reports/proxy_service_1.log', wait: 0.1, options: { delay: -1 } }
    )
  end
end

Given('I configure the system programmatically with services with a bandwidth limit') do
  configure_with_defaults do |config|
    add_service(
      config,
      name: 'service_1',
      host: '127.0.0.1',
      port: 20_006,
      proxy: { kind: 'fault_injection', host: '127.0.0.1', port: 30_000, log: 'test/reports/proxy_service_1.log', wait: 0.1,
               options: { rate: 8 } }
    )
  end
end

Given('I configure the system programmatically with services with a response byte limit') do
  configure_with_defaults do |config|
    add_service(
      config,
      name: 'service_1',
      host: '127.0.0.1',
      port: 20_006,
      proxy: { kind: 'fault_injection', host: '127.0.0.1', port: 30_000, log: 'test/reports/proxy_service_1.log', wait: 0.1,
               options: { bytes: 128 } }
    )
  end
end

Given('I configure the system programmatically with services with a zero response byte limit') do
  configure_with_defaults do |config|
    add_service(
      config,
      name: 'service_1',
      host: '127.0.0.1',
      port: 20_006,
      proxy: { kind: 'fault_injection', host: '127.0.0.1', port: 30_000, log: 'test/reports/proxy_service_1.log', wait: 0.1,
               options: { bytes: 0 } }
    )
  end
end

Given('I configure a service with a {float} second delay between {int}-byte response slices') do |delay, size|
  configure_with_defaults do |config|
    add_service(
      config,
      name: 'service_1',
      host: '127.0.0.1',
      port: 20_006,
      proxy: { kind: 'fault_injection', host: '127.0.0.1', port: 30_000, log: 'test/reports/proxy_service_1.log', wait: 0.1,
               options: { slice_size: size, slice_delay: delay } }
    )
  end
end

Given('I configure the system programmatically with services with a zero slice size') do
  configure_with_defaults do |config|
    add_service(
      config,
      name: 'service_1',
      host: '127.0.0.1',
      port: 20_006,
      proxy: { kind: 'fault_injection', host: '127.0.0.1', port: 30_000, log: 'test/reports/proxy_service_1.log', wait: 0.1,
               options: { slice_size: 0 } }
    )
  end
end

Given('I configure the system programmatically with services with a flaky proxy') do
  configure_with_defaults do |config|
    add_service(
      config,
      name: 'service_1',
      host: '127.0.0.1',
      port: 20_006,
      proxy: { kind: 'fault_injection', host: '127.0.0.1', port: 30_000, log: 'test/reports/proxy_service_1.log', wait: 0.1,
               options: { probability: 0.5 } }
    )
  end
end

Given('I configure the system programmatically with services with a zero flaky probability') do
  configure_with_defaults do |config|
    add_service(
      config,
      name: 'service_1',
      host: '127.0.0.1',
      port: 20_006,
      proxy: { kind: 'fault_injection', host: '127.0.0.1', port: 30_000, log: 'test/reports/proxy_service_1.log', wait: 0.1,
               options: { probability: 0 } }
    )
  end
end

Given('I configure the system programmatically with services without proxies') do
  configure_with_defaults do |config|
    add_service(config, name: 'service_1', host: '127.0.0.1', port: 30_000)
  end
end

Given('I configure the system programmatically with services and missing upstreams') do
  FileUtils.rm_f('test/reports/proxy_service_1.log')

  configure_with_defaults do |config|
    add_service(
      config,
      name: 'service_1',
      host: '127.0.0.1',
      port: 20_006,
      proxy: { kind: 'fault_injection', host: '127.0.0.1', port: 30_001, log: 'test/reports/proxy_service_1.log', wait: 0.1, options: { delay: 0.1 } }
    )
  end
end

Given('I configure the system programmatically with service TCP readiness') do
  configure_with_defaults do |config|
    add_service(
      config,
      name: 'service_1',
      host: '127.0.0.1',
      port: 20_006,
      readiness: [{ kind: 'tcp', host: '127.0.0.1', port: 30_000 }],
      proxy: { kind: 'fault_injection', host: '127.0.0.1', port: 30_000, log: 'test/reports/proxy_service_1.log', wait: 0.1, options: { delay: 0.1 } }
    )
  end
end

Given('I configure the system programmatically with missing service TCP readiness') do
  configure_with_defaults do |config|
    add_service(
      config,
      name: 'service_1',
      host: '127.0.0.1',
      port: 20_006,
      timeout: 0.1,
      readiness: [{ kind: 'tcp', host: '127.0.0.1', port: 30_001 }],
      proxy: { kind: 'fault_injection', host: '127.0.0.1', port: 30_000, log: 'test/reports/proxy_service_1.log', wait: 0.1, options: { delay: 0.1 } }
    )
  end
end

Given('I configure the system programmatically with a process and missing service TCP readiness') do
  @service_readiness_process_output = 'test/reports/service_readiness_process_output'
  FileUtils.rm_f(@service_readiness_process_output)

  configure_with_defaults do |config|
    add_service(
      config,
      name: 'service_1',
      host: '127.0.0.1',
      port: 20_006,
      timeout: 0.1,
      readiness: [{ kind: 'tcp', host: '127.0.0.1', port: 30_001 }],
      proxy: { kind: 'fault_injection', host: '127.0.0.1', port: 30_000, log: 'test/reports/proxy_service_1.log', wait: 0.1, options: { delay: 0.1 } }
    )
    add_process(
      config,
      name: 'service_readiness_process',
      command: -> { [RbConfig.ruby, 'features/support/bin/start', '12418', @service_readiness_process_output] },
      timeout: 2,
      wait: 0.1,
      host: '127.0.0.1',
      ports: [12_418],
      log: 'test/reports/12_418.log',
      signal: 'INT'
    )
  end
end

Given('I configure the system programmatically with unresolvable service TCP readiness') do
  configure_with_defaults do |config|
    add_service(
      config,
      name: 'service_1',
      host: '127.0.0.1',
      port: 20_006,
      timeout: 0.1,
      readiness: [{ kind: 'tcp', host: 'nonnative.invalid', port: 30_001 }],
      proxy: { kind: 'fault_injection', host: '127.0.0.1', port: 30_000, log: 'test/reports/proxy_service_1.log', wait: 0.1, options: { delay: 0.1 } }
    )
  end
end

Given('I configure the system through configuration with services') do
  load_configuration('features/configs/services.yml')
end

Given('the stopped service has released its proxy log descriptor') do
  expect(open_file_descriptor_count).to eq(@running_proxy_descriptor_count - 2)
end

When('I reset the proxy for service {string} after the first response slice') do |name|
  service = configured_service(name)
  @slice_delay = service.proxy.options[:slice_delay]
  TCPSocket.open(service.host, service.port) do |socket|
    socket.puts('ab')
    expect(Timeout.timeout(2) { socket.read(1) }).to eq('a')
    Nonnative.reset
    expect(Timeout.timeout(2) { socket.read(1) }).to be_nil
  end
end

When('I connect to the service') do
  @service = Nonnative::Features::TCPClient.new('localhost', configured_service('service_1').port).connect
end

When('I send {string} to the service') do |message|
  @service.write(message)
end

When('I send {string} to the service and close the write side') do |message|
  @service.write(message)
  @service.close_write
end

When('I stop the service runner {string}') do |name|
  Nonnative.pool.service_by_name(name).stop
end

When('I stop the retained service runner {string}') do |name|
  @retained_service_runner = Nonnative.pool.service_by_name(name)
  @running_proxy_descriptor_count = open_file_descriptor_count
  @retained_service_runner.stop
  @retained_proxy_log = configured_service(name).proxy.log
  File.truncate(@retained_proxy_log, 0)
end

When('I restart the retained service runner') do
  @retained_service_runner.start
end

When('I stop the service runner {string} while clients connect') do |name|
  service = configured_service(name)
  runner = Nonnative.pool.service_by_name(name)

  20.times do |iteration|
    runner.start if iteration.positive?
    stop_service_runner_while_clients_connect(runner, service)

    break if @stop_error
  end
end

When('I receive data from the service') do
  @service_response = @service.receive
end

When('I send {string} to the service and receive it in fragments') do |message|
  @payload = message
  @service.write(@payload)
  @fragments = @service.receive_fragments
end

When('I send {string} to the service and receive the response') do |message|
  started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  @service.write(message)
  @service_response = @service.receive
  @elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - started
end

When('I send a {int} byte payload to the service and receive the response') do |size|
  @payload = 'a' * size
  started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  @service.write(@payload)
  @service_response = @service.receive
  @elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - started
end

When('I receive data from the service with a {float} second timeout') do |duration|
  @service_response = Timeout.timeout(duration) { @service.receive }
rescue Timeout::Error => e
  @service_response = e
end

When('I connect to the service {int} times and send {string}') do |count, message|
  service = configured_service('service_1')
  @service_outcomes = service_round_trip_outcomes(service, message, count)
end

When('I try to find the proxy for service {string}') do |name|
  capture_result(:@service_runner, :@error) { Nonnative.pool.service_by_name(name) }
end

Then('I should receive a connection error from the service') do
  expect(@service_response).not_to be_a(String)
  expect(connection_error?(@service_response)).to be(true)
end

Then('I should receive a connection reset from the service') do
  expect(@service_response).to be_a(Errno::ECONNRESET)
end

Then('I should receive {string} from the service') do |response|
  expect(@service_response).to eq(response)
end

Then('the round trip should take between {float} and {float} seconds') do |low, high|
  expect(@elapsed).to be_between(low, high)
end

Then('I should receive the payload back') do
  expect(@service_response).to eq(@payload)
end

Then('I should receive the first {int} bytes of the payload') do |size|
  expect(@service_response).to eq(@payload.byteslice(0, size))
end

Then('I should receive the payload in more than one fragment') do
  expect(@fragments.length).to be > 1
end

Then('the reassembled fragments should equal the payload') do
  expect(@fragments.join).to eq("#{@payload}\n")
end

Then('I should see both successful and failed connections') do
  expect(@service_outcomes).to include(:success)
  expect(@service_outcomes).to include(:failure)
end

Then('the transfer should take at least {float} seconds') do |minimum|
  expect(@elapsed).to be >= minimum
end

Then('I should receive an invalid service response that is not {string}') do |message|
  expect(@service_response).to be_a(String)
  expect(@service_response).not_to be_empty
  expect(@service_response).not_to eq(message)
end

Then('I should receive a timeout from the service') do
  expect(@service_response).to be_a(Timeout::Error)
end

Then('I should get a proxy not found error') do
  expect(@error).to be_a(Nonnative::NotFoundError)
end

Then('stopping the service runner should succeed') do
  expect(@stop_error).to be_nil
end

Then('the proxy log should stay closed and unchanged past the next slice') do
  expect(open_file_descriptor_count).to eq(@running_proxy_descriptor_count - 2)
  sleep @slice_delay
  expect(File.size(@retained_proxy_log)).to eq(0)
  expect(open_file_descriptor_count).to eq(@running_proxy_descriptor_count - 2)
end

Then('the service readiness process side effect should not happen') do
  expect(File.exist?(@service_readiness_process_output)).to eq(false)
end

Then('the proxy for service {string} should use host {string} and port {int}') do |name, host, port|
  proxy = Nonnative.pool.service_by_name(name).proxy

  expect(proxy.host).to eq(host)
  expect(proxy.port).to eq(port)
end

Then('I should have a successful connection') do
  expect(@service).not_to be_closed
end

Then('the restarted service proxy should log the handled connection') do
  wait_for { Nonnative.log_lines(@retained_proxy_log, ->(line) { line.include?('handled connection') }) }.not_to be_empty
end
