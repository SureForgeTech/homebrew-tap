cask "sureforge-capture" do
  version "1.2.2"
  sha256 "c1d6bcb93048d7cdc9c44f871c453b7bcf667b33772a1107fd928ad289ca852f"

  url "https://github.com/SureForgeTech/sureforge-capture/releases/download/v#{version}/BugNarrator-v#{version}-macOS.dmg"
  name "SureForge Capture"
  name "BugNarrator"
  desc "Narrate testing sessions and turn them into bug reports"
  homepage "https://github.com/SureForgeTech/sureforge-capture"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "BugNarrator.app"
end
