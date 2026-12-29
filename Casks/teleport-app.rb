cask "teleport-app" do
  version "0.10.0"
  sha256 "d7837e8d98bee582a8d06fad4646f6c86f4ca599cea3e437dd546f8e2f557475"

  url "https://github.com/bespoke-org/TeleportRewrite/releases/download/v#{version}/Teleport-v#{version}-arm64.dmg"
  name "Teleport"
  desc "Menu bar client for Xray with a command-line interface"
  homepage "https://github.com/bespoke-org/TeleportRewrite"

  livecheck do
    url "https://bespoke-org.github.io/TeleportRewrite/appcast.xml"
    strategy :sparkle
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :tahoe

  # Sparkle and the bundled services require this exact installation path.
  preflight_steps do
    run "/bin/bash", args: ["-c", <<~'SH', "teleport-app", "{{appdir}}", "{{HOMEBREW_PREFIX}}/bin/tp"]
      set -eu
      fail() { echo "$1" >&2; exit 1; }
      [[ $1 == /Applications ]] || fail 'Install Teleport in /Applications.'
      for app in "$1/Teleport.app" "$1/TeleportRewrite.app"; do
        [[ ! -e $app && ! -L $app ]] || fail "Found $app. Check the existing installation before continuing."
      done
      [[ ! -e $2 && ! -L $2 ]] || fail "Check the existing $2 before installing Teleport."
    SH
  end

  app "Teleport.app"
  binary "#{appdir}/Teleport.app/Contents/MacOS/tp"

  # Homebrew also runs this before upgrades and reinstalls. Only Teleport can
  # hold its session lock while replacing the app and restoring the services.
  uninstall_preflight_steps do
    run "/bin/bash", args: ["-c", <<~'SH', "teleport-app", "{{appdir}}/Teleport.app", "{{HOMEBREW_PREFIX}}/bin/tp"]
      set -eu
      if [[ -e $1 || -L $1 ]]; then
        echo 'Update in Teleport > Settings > About. To remove: disconnect, quit, move Teleport to Trash, then run brew uninstall --cask teleport-app.' >&2
        exit 1
      fi
      if [[ -L $2 && $(/usr/bin/readlink "$2") != "$1/Contents/MacOS/tp" ]]; then
        echo "Another tool owns $2. Check the link before removing this cask." >&2
        exit 1
      fi
    SH
  end

  caveats <<~EOS
    Open Teleport from Applications before using tp. This build is not notarized.
    If macOS blocks first launch, review it in System Settings > Privacy & Security.
    Update in Teleport > Settings > About, not with brew upgrade.
    To remove, disconnect, quit and move Teleport to Trash before brew uninstall.
  EOS
end
