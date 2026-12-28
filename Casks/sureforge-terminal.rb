cask "sureforge-terminal" do
  version "0.6.2"
  sha256 "51607b9badc7296f53d208839640061eab9a1e7a76a94b3e2d2b1e4db65f7158"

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
