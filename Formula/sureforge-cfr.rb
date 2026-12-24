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

  test do
    assert_match version.to_s, shell_output("#{bin}/cfr-free version")
  end
end
