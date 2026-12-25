class McpPacemaker < Formula
  desc "Local MCP process supervisor and transport bridge"
  homepage "https://github.com/girishkvs/mcp-pacemaker"
  url "https://registry.npmjs.org/mcp-pacemaker/-/mcp-pacemaker-2.1.3.tgz"
  sha256 "340f1e9efcef1a93f2a69e9dfa6243e562afba5d92ac6f87bc3e1fc8d3dc7558"
  license "MIT"

  livecheck do
    url :stable
    strategy :npm
  end

  depends_on "node@24"

  def install
    libexec.install Dir["*"]
    cd libexec do
      cp "bin/dependency-lock.json", "package-lock.json"
      args = std_npm_args(prefix: false)
      ENV.prepend_path "PATH", formula_opt_bin("node@24")
      system "npm", "--version"
      system "npm", "ci", "--omit=dev", *args
    end
    [["mcp-pacemaker", "cli.mjs"], ["mcp-bridge", "mcp-bridge.mjs"]].each do |command, script|
      target = libexec/"bin"/script
      target.chmod 0555
      (bin/command).write_env_script target, PATH: "#{formula_opt_bin("node@24")}:$PATH"
    end
  end

  def caveats
    <<~EOS
      This package installs mcp-pacemaker and mcp-bridge only.
      Run mcp-pacemaker init explicitly when you want host configuration and
      auto-start changed. This formula does not create a brew services job.

      Before permanent removal, review and run mcp-pacemaker uninstall while
      the command is available. It stops the product's bridge, removes its
      auto-start registration and restores managed host configuration.
      Do not use that teardown step for a routine package upgrade.
      User configuration under ~/.mcp-pacemaker is not package payload.
    EOS
  end

  test do
    require "json"

    state_dir = testpath/".mcp-pacemaker"
    state_dir.mkpath
    (state_dir/"servers.json").write JSON.generate(
      "packaging-test" => {
        "command" => (formula_opt_bin("node@24")/"node").to_s,
        "args"    => ["-e", "process.stdin.resume()"],
      },
    )

    client_dir = if OS.mac?
      testpath/"Library/Application Support/Code/User"
    else
      testpath/".config/Code/User"
    end
    client_dir.mkpath
    client_config = client_dir/"mcp.json"
    original = JSON.generate("servers" => {}, "packagingMarker" => "unchanged")
    client_config.write original

    output = shell_output("#{bin}/mcp-pacemaker plan --client vscode --port 18791")
    assert_match "packaging-test", output
    assert_match "http://127.0.0.1:18791/packaging-test/mcp", output
    assert_equal original, client_config.read
    assert_equal false, (client_dir/"mcp.json.bak").exist?
    assert_equal false, (state_dir/"state.json").exist?
  end
end
