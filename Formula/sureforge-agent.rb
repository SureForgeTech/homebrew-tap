class SureforgeAgent < Formula
  desc "Supervised, contract-bound coding agent runs with checks and independent review"
  homepage "https://github.com/SureForgeTech/homebrew-tap"
  url "https://github.com/SureForgeTech/homebrew-tap/releases/download/sureforge-agent-v0.1.0-preview.3/sureforge-agent-0.1.0-preview.3-darwin-arm64.tar.gz"
  version "0.1.0-preview.3"
  sha256 "7ac603d7793d1c0e45c61beabffbfc658372c6bece04134807d72e4bd1058741"
  license "Apache-2.0"

  depends_on arch: :arm64
  depends_on macos: :ventura

  def install
    prefix.install "THIRD-PARTY-NOTICES.txt", "LICENSE-nodejs.txt", "manifest.json"
    libexec.install "bin", "libexec"
    bin.install_symlink libexec/"bin/sureforge"
  end

  def caveats
    <<~EOS
      This package holds the sureforge command and its own copy of Node.js.
      It needs macOS 13.5 or later. It does not include coder and reviewer
      commands; a work contract must name your own. Setup guide:
        https://github.com/SureForgeTech/homebrew-tap/blob/main/docs/sureforge-agent.md
    EOS
  end

  test do
    assert_match "sureforge", shell_output("#{bin}/sureforge help")
    assert_match "reference_files", shell_output("#{bin}/sureforge doctor")
    output = shell_output("#{bin}/sureforge run --contract #{testpath}/missing.json --dry-run 2>/dev/null", 2)
    assert_match '"ok": false', output
    system "/usr/bin/codesign", "--verify", "--strict", libexec/"libexec/node"
  end
end
