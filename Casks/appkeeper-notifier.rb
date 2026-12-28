cask "appkeeper-notifier" do
  version "0.24.0"
  sha256 "8986c7084351a762748e9e60db37be32296678afb68d173c11e5fa1c8e4332b4"

  url "https://github.com/Duracell1989/appkeeper/releases/download/v#{version}/AppKeeperNotify.zip"
  name "AppKeeper Notify"
  desc "Resident notification agent for appkeep - real icon, name, and click target"
  homepage "https://github.com/Duracell1989/appkeeper"

  depends_on macos: :sonoma

  app "AppKeeperNotify.app"
  # appkeeper (the formula) picks this up automatically once installed - see
  # NotifierSelection in the formula's own source. No plist ships in the
  # release zip; install-agent.sh writes it, and is the only thing here that
  # can load it. Homebrew's declarative install steps run inside a sandbox and
  # launchd refuses job submission from any sandboxed process, so
  # `launchctl bootstrap` fails there with EIO however it is invoked - even
  # under a fully permissive `sandbox-exec` profile (Homebrew/brew#23891).
  # An installer script runs outside that sandbox, so it works here.
  #
  # Installer artifacts run before the app is moved, so the agent is submitted
  # against an executable that is not in place yet: it exits 78 and KeepAlive
  # picks it up about a throttle interval later, once the move lands.
  installer script: {
    executable: "install-agent.sh",
    args:       ["#{appdir}/AppKeeperNotify.app/Contents/MacOS/AppKeeperNotify"],
    sudo:       false,
  }

  uninstall launchctl: "dev.b89.appkeeper.notifier"

  zap trash: "~/Library/LaunchAgents/dev.b89.appkeeper.notifier.plist"

  caveats do
    <<~EOS
      AppKeeper Notify is installed and its agent is loaded; launchd keeps it
      running and relaunches it at login. The first notification it shows will
      trigger a macOS permission prompt - approve it, or check
      System Settings > Notifications for "AppKeeper Notify" if none appears.

      appkeep picks it up automatically - no config change needed.
    EOS
  end
end
