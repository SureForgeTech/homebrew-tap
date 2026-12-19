cask "sureforge-terminal" do
  version "0.5.2"
  sha256 "20ce798ffa2548a8fb7706ee5d0e9f8b6173294d8f0195fcac53d81088b80f0f"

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
