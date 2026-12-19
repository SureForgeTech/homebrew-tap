cask "sureforge-terminal" do
  version "0.5.1"
  sha256 "31e980581e542eec0851e30bb7729b505cf2fb9df40db7ee04f0ad213152eb98"

  url "https://github.com/SureForgeTech/sureforge-terminal/releases/download/v#{version}/terminal-workspace-macos-v#{version}.app.dmg"
  name "SureForge Terminal"
  name "Terminal Workspace"
  desc "Local-first SSH client with sessions, SFTP, snippets and port forwards"
  homepage "https://github.com/SureForgeTech/sureforge-terminal"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :ventura

  app "Terminal Workspace.app"
end
