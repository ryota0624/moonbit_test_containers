// Regression tests for exposing ports on images without EXPOSE declarations
// Note: The integration test requires Docker to be installed and running

///|
test "build_run_args exposes each port before -P" {
  let args = ContainerImage::new("alpine", "3.19")
    .with_exposed_port(8080)
    .with_exposed_port(8085)
    .with_cmd(["sleep", "10"])
    .build_run_args()
  assert_eq(args, [
    "run", "-d", "--expose", "8080", "--expose", "8085", "-P", "alpine:3.19", "sleep",
    "10",
  ])
}

///|
test "build_run_args without exposed ports omits --expose and -P" {
  let args = ContainerImage::new("alpine", "3.19").build_run_args()
  assert_eq(args, ["run", "-d", "alpine:3.19"])
}

///|
/// alpine has no EXPOSE declaration, so the port is only published via --expose
async test "port mapping for image without EXPOSE" {
  let container = ContainerImage::new("alpine", "3.19")
    .with_exposed_port(8080)
    .with_cmd(["sh", "-c", "while true; do echo ok | nc -l -p 8080; done"])
    .with_wait_for(WaitStrategy::TcpPort(8080))
    .with_wait_timeout(30)
    .start()
  match container {
    Ok(c) => {
      let host_port = c.get_host_port(8080)
      let _ = c.cleanup()
      guard host_port is Some(_) else { abort("Port 8080 not mapped") }
    }
    Err(e) =>
      abort("Failed to start container without EXPOSE: \{e.to_string()}")
  }
}
