# Accepted design for lifecycle

Part of the [accepted-design index](../accepted-design.md).

## Startup order

The pool handles externally managed services first, then in-process servers, then managed processes. Multiple managed processes are supported. Typical suites manage one system process and model its dependencies as services or in-process servers, which are started or checked first. Revisit process-to-process `depends_on`, dependency graphs, or topological startup when downstream usage evidence supports them or the task explicitly changes the lifecycle model.

[Pool startup](../../../lib/nonnative/pool.rb)

## Service and process readiness

Externally managed services support optional TCP readiness against an explicit dependency endpoint. HTTP and gRPC readiness belong to managed processes, where the caller configures the application's health endpoints. Revisit HTTP or gRPC service readiness only when the task explicitly changes the service readiness model.

Managed processes wait for TCP ports and can then poll optional `http` and `grpc` health probes. These probes match how the containerized systems normally tested with Nonnative expose readiness. Revisit log-message readiness (`kind: 'log'`) only when the task explicitly changes process readiness.

[Service readiness](../../../lib/nonnative/configuration_service_readiness.rb) · [Process readiness](../../../lib/nonnative/configuration_readiness.rb)

Before spawning a managed process, reject existing local listeners on its TCP and health endpoints, including IPv4 addresses mapped into IPv6. A single TCP connection avoids sending a health request to an existing listener and allows recently closed ports to be reused. Skip port `0` and skip the check for zero or `nil` timeouts. Leave unresolved hostnames to readiness because the child can register its own name during startup. Rollback skips shutdown checks for processes that never spawned. Dedicated ports remain necessary because another process can bind after this check.

## Public lifecycle state

`Nonnative.started?` tracks successful startup of the current pool. Shutdown, failed startup and pool replacement reset it. Keep liveness separate so suite helpers can avoid redundant starts without hiding unexpected exits. A retained pool or a process memory reader alone cannot represent this state across all runner types.

[Public lifecycle](../../../lib/nonnative.rb) · [Lifecycle scenarios](../../../features/lifecycle.feature)

## Lifecycle waits

Start readiness checks immediately and check port closure after child exit or server thread cleanup. Fixed delays accumulate across scenarios. Honor explicit runner waits and retain the 100 ms fallback for runners with no ports or probes. Keep gRPC server state polling bounded.

Thread termination can leave a server worker running cleanup after a shutdown timeout. On restart, give that worker up to the server timeout to exit. If it is still alive, fail startup so two workers cannot own the same server resources.

The pool overlaps port checks within a tier. Keep lifecycle calls ordered until callers can establish that their hooks are independent and safe to run concurrently.

[Runner defaults](../../../lib/nonnative/configuration_runner.rb) · [Lifecycle benchmarks](../../../features/benchmark.feature)

## Process working directory

Managed processes inherit the parent working directory. Nonnative normally runs from the test folder that owns `test/nonnative.yml`, relative configuration paths, logs, and reports. Revisit per-process `cwd` or `chdir` support only when the task explicitly changes working-directory behavior.

[Process runner](../../../lib/nonnative/process.rb)
