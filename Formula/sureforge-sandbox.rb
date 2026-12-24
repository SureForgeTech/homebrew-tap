class SureforgeSandbox < Formula
  desc "Workspace for AI agents, sealed off from your Mac"
  homepage "https://github.com/SureForgeTech/homebrew-tap"
  url "https://github.com/SureForgeTech/homebrew-tap/releases/download/sureforge-sandbox-v0.5.0/sureforge-sandbox-0.5.0-macos-arm64.tar.gz"
  version "0.5.0"
  sha256 "7ff2c2a999b120ff2da42163cb86279bde071267e2da10686d9b5e6ddebc99f4"
  license all_of: ["Apache-2.0", "MIT", "Python-2.0"]

  # This repository releases more than one tool, so match only this tool's tags.
  livecheck do
    url "https://github.com/SureForgeTech/homebrew-tap.git"
    regex(/^sureforge-sandbox-v(\d+(?:\.\d+)+(?:-[a-z]+\.\d+)?)$/i)
  end

  depends_on arch: :arm64
  depends_on "gh"
  depends_on "lima"
  depends_on :macos
  depends_on "uv"

  # Setup checks these files against the package's own manifest.
  skip_clean "libexec", "opencode-chat"

  resource "opencode-chat" do
    url "https://github.com/anomalyco/opencode/releases/download/v2.5.1/opencode-darwin-arm64.zip"
    sha256 "f24bb17c7176a9064827b5098d953583aed4df89b01432ae99abfe3e6068e5ca"
  end

  resource "opencode-chat-license" do
    url "https://raw.githubusercontent.com/anomalyco/opencode/v2.5.1/LICENSE"
    sha256 "625f0f619133f89bbbb2abe37369613dfa1885eba1e50d02170deb62bb42cb6b"
  end

  def install
    libexec.install Dir["*"]
    resource("opencode-chat").stage { (prefix/"opencode-chat").install "opencode" }
    resource("opencode-chat-license").stage { (prefix/"opencode-chat").install "LICENSE" }
    (bin/"oss-lane").write <<~SH
      #!/bin/sh
      exec "#{opt_libexec}/bin/oss-lane" "$@"
    SH
    chmod 0755, bin/"oss-lane"
  end

  def caveats
    <<~EOS
      Homebrew has only unpacked the files. To set up Sandbox, or to move an existing
      private install to this package, run:
        #{opt_bin}/oss-lane setup

      It shows its plan first, then asks for your password once. It adds background
      services, firewall rules, a sudo rule and two hidden accounts, and makes your home
      folder private to you. It keeps an existing VM, its workspaces and your GitHub
      settings, and leaves one update job.

      Setup guide and known limits:
        https://github.com/SureForgeTech/homebrew-tap/blob/main/docs/sureforge-sandbox.md

      After each `brew upgrade`, including upgrades of lima, uv or gh, run:
        #{opt_bin}/oss-lane upgrade

      To go back to the earlier release:
        #{opt_bin}/oss-lane rollback

      Before `brew uninstall`, remove the services with:
        #{opt_bin}/oss-lane remove
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/oss-lane --version")
    assert_match "not set up", shell_output("#{bin}/oss-lane status", 1)
    refute_path_exists testpath/".local"
    # The OpenCode client makes its own folders on first run, so it comes last.
    assert_match "opencode v2.5.1", shell_output("#{prefix}/opencode-chat/opencode --version")
  end
end
