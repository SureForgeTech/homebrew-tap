class SureforgeAgent < Formula
  desc "Plain-language change to a checked and reviewed pull request"
  homepage "https://github.com/SureForgeTech/homebrew-tap"
  url "https://github.com/SureForgeTech/homebrew-tap/releases/download/sureforge-agent-v0.1.0-preview.4/sureforge-agent-0.1.0-preview.4-darwin-arm64.tar.gz"
  version "0.1.0-preview.4"
  sha256 "fda1db2a3f682286fa9af7e893a30b40f1f51c2a8bf0f8c3c963542b41e471a4"
  license "Apache-2.0"

  # This repository releases more than one tool, so match only this tool's tags.
  livecheck do
    url "https://github.com/SureForgeTech/homebrew-tap.git"
    regex(/^sureforge-agent-v(\d+(?:\.\d+)+(?:-[a-z]+\.\d+)?)$/i)
  end

  depends_on arch: :arm64
  depends_on macos: :ventura

  def install
    prefix.install "THIRD-PARTY-NOTICES.txt", "LICENSE-nodejs.txt", "manifest.json"
    libexec.install "bin", "libexec"
    bin.install_symlink libexec/"bin/sureforge"
  end

  def caveats
    <<~EOS
      It uses the Claude Code or Codex you already have, signed in.
      In your project's folder:
        sureforge start "WHAT YOU WANT"
      It needs macOS 13.5 or later. The package is unsigned, and there is no
      sandbox: the AI tools run as you. Setup guide:
        https://github.com/SureForgeTech/homebrew-tap/blob/main/docs/sureforge-agent.md
    EOS
  end

  test do
    assert_match "sureforge", shell_output("#{bin}/sureforge help")
    assert_equal version.to_s, shell_output("#{bin}/sureforge --version").strip
    assert_match "reference_files", shell_output("#{bin}/sureforge doctor")
    assert_match "start_not_a_repository", shell_output("#{bin}/sureforge start hello", 2)
    output = shell_output("#{bin}/sureforge run --contract #{testpath}/missing.json --dry-run 2>/dev/null", 2)
    assert_match '"ok": false', output
    system "/usr/bin/codesign", "--verify", "--strict", libexec/"libexec/node"
  end
end
