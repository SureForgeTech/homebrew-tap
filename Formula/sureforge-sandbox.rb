class SureforgeSandbox < Formula
  desc "Sealed local workspace for AI agents, with limited GitHub access"
  homepage "https://github.com/SureForgeTech/homebrew-tap"
  url "https://github.com/SureForgeTech/homebrew-tap/releases/download/sureforge-sandbox-v0.4.0/sureforge-sandbox-0.4.0-macos-arm64.tar.gz"
  version "0.4.0"
  sha256 "2a9907c5c18e2ee2681eb2f621d724a9966f5e523f448a9e5c72738a9591f7ed"
  license all_of: ["Apache-2.0", "Python-2.0"]

  depends_on arch: :arm64
  depends_on "gh"
  depends_on "lima"
  depends_on :macos
  depends_on "uv"

  # Setup checks these files against the package's own manifest.
  skip_clean "libexec"

  def install
    libexec.install Dir["*"]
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
  end
end
