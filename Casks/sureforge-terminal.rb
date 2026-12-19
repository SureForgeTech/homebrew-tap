cask "sureforge-terminal" do
  version "0.5.3"
  sha256 "9bfa429dda0b73901974b474776449c00c8d41f079110dcff917878fd6355ae7"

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
