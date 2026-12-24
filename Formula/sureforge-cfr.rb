class SureforgeCfr < Formula
  desc "Self-hosted Code of Federal Regulations index with an MCP server and HTTP API"
  homepage "https://github.com/SureForgeTech/sureforge-cfr"
  url "https://github.com/SureForgeTech/sureforge-cfr/releases/download/v0.2.6/cfr-free-0.2.6.tgz"
  sha256 "27e4bc89661516da7b36c526c4f524b02a2fe60465dd4af0cf9738639c662b47"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  def caveats
    <<~EOS
      This version covers every active CFR title by default. If you upgrade from
      0.2.1, which covered Title 38 only, the next use downloads the other titles
      and needs about 2 GB of disk space.

      To keep Title 38 only, set this before you start cfr-free:
        export CFR_TITLES=38
      If an AI app starts cfr-free for you, set it in that app's settings too.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cfr-free version")
  end
end
