cask "sureforge-capture" do
  version "1.2.1"
  sha256 "11f6c34291b8d058defbb310a8baaec5ee40ddc8c0fb7bd86747fe76109d7e6c"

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
