///|
test "WaitStrategy Show keeps constructor format" {
  inspect(TcpPort(8080), content="TcpPort(8080)")
  inspect(Seconds(3), content="Seconds(3)")
  inspect(HttpGet("/health", 200), content="HttpGet(\"/health\", 200)")
  inspect(LogMessage("ready"), content="LogMessage(\"ready\")")
}

///|
test "TestContainerError Show uses message" {
  inspect(DockerCommandFailed("boom"), content="Docker command failed: boom")
}

///|
test "parse_port_mapping" {
  assert_eq(parse_port_mapping("0.0.0.0:32768"), Some(32768))
  assert_eq(parse_port_mapping("[::]:8080"), Some(8080))
  assert_eq(parse_port_mapping("no-port"), None)
  assert_eq(parse_port_mapping("host:abc"), None)
}
