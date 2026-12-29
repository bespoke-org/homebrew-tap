# Teleport for macOS

Install [Teleport](https://github.com/bespoke-org/TeleportRewrite) on an Apple Silicon Mac running macOS 26 or later. Use an up-to-date Homebrew 7. We tested with 7.0.22.

## Install

```sh
brew install --cask bespoke-org/tap/teleport-app
```

If Homebrew asks you to trust the cask, review [its source](Casks/teleport-app.rb). To trust only Teleport, run `brew trust --cask bespoke-org/tap/teleport-app` and retry the install.

Homebrew checks the SHA-256 of the official release DMG, installs `/Applications/Teleport.app` and links `tp` into its `bin` directory. The cask expects both paths to be free. If you already have Teleport, use its in-app updater. If you have an older `TeleportRewrite.app` development build, follow the [developer instructions](https://github.com/bespoke-org/TeleportRewrite/blob/main/docs/macos.md) to remove it first. Don't force an install over it. If `tp` is taken, check `type -a tp` before changing anything.

### First launch

Open Teleport from Applications **before running `tp`**. This build is ad-hoc signed, not notarized. If macOS blocks Teleport, click **Done**. If you trust the release, go to **System Settings → Privacy & Security → Open Anyway** and approve Teleport. Allow background activity if prompted.

```sh
command -v tp
tp --version
tp status
```

With the default Homebrew setup, `tp` is `/opt/homebrew/bin/tp`. You don't need the separate **Install** button in Teleport 0.10.0. It manages a different link in `/usr/local/bin`. Homebrew's `--no-binaries` option skips the CLI link.

## Update

Disconnect, then use **Teleport → Settings → About → Check for Updates**. The Homebrew link follows the CLI inside the updated app. The cask blocks `brew upgrade` and `brew reinstall` while the app is installed because Homebrew can't coordinate a running tunnel with Teleport's background services. To keep it out of bulk Homebrew upgrades, run `brew pin --cask teleport-app`. Pinning does not disable in-app updates.

## Remove

1. Disconnect in Teleport. Wait for **Disconnected** and finish any network recovery. If Teleport can't confirm that it is disconnected, don't remove it.
2. Turn off Launch at Login if enabled. Quit Teleport on all accounts and move `/Applications/Teleport.app` to the Trash in Finder.
3. Run `brew uninstall --cask teleport-app` to remove the Homebrew link and receipt. If you pinned it, run `brew unpin --cask teleport-app` first. If Homebrew requests trust again after a blocked uninstall, repeat the cask trust step above.

The cask does not stop or unregister background services, or delete settings, portals or subscriptions. For development builds, use the uninstaller from the original checkout instead.
