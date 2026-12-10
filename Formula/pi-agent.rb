class PiAgent < Formula
  desc "Self-hosted local AI workspace"
  homepage "https://github.com/qschen86/pi-agent"
  url "https://github.com/qschen86/pi-agent/releases/download/v0.1.16/pi-agent-0.1.16-macos-arm64.tar.gz"
  version "0.1.16"
  sha256 "c2967f2635150d4f9792a8aeedce99ce58a733aff6808ac546caac245062b247"
  license "MIT"

  depends_on arch: :arm64
  depends_on macos: :sequoia
  depends_on "node@24"

  def install
    libexec.install Dir["*"]
    inreplace libexec/"bin/node", "@HOMEBREW_NODE@", Formula["node@24"].opt_bin/"node"
    (bin/"pi-agent").write <<~SH
      #!/bin/sh
      exec "#{Formula["node@24"].opt_bin}/node" "#{opt_libexec}/main.mjs" "$@"
    SH
    chmod 0755, bin/"pi-agent"
  end

  service do
    run [opt_bin/"pi-agent", "serve"]
    keep_alive true
    process_type :background
    working_dir Dir.home
    log_path var/"log/pi-agent.log"
    error_log_path var/"log/pi-agent.log"
  end

  def caveats
    <<~EOS
      Start: brew services start pi-agent
      Open:  pi-agent open
      Data:  ~/Library/Application Support/pi-agent/instance/
      Uninstall preserves your private instance. Do not run the service with sudo.
    EOS
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/pi-agent --version").strip
    assert_match '"state":"stopped"', shell_output("#{bin}/pi-agent status --json --data-parent '#{testpath}/empty'")
  end
end
