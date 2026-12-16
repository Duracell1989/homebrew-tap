cask "upkeepinator-notifier" do
  version "0.23.0"
  sha256 "496b33699c07558fffc412695cea963f0c599c7fd3bff244d5acb5c8a02a781a"

  url "https://github.com/Duracell1989/upkeepinator/releases/download/v#{version}/UpkeepinatorNotify.zip"
  name "Upkeepinator Notify"
  desc "Resident notification agent for upkeep - real icon, name, and click target"
  homepage "https://github.com/Duracell1989/upkeepinator"

  depends_on macos: :sonoma

  app "UpkeepinatorNotify.app"
  # upkeepinator (the formula) picks this up automatically once installed - see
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
    args:       ["#{appdir}/UpkeepinatorNotify.app/Contents/MacOS/UpkeepinatorNotify"],
    sudo:       false,
  }

  uninstall launchctl: "dev.b89.upkeepinator.notifier"

  zap trash: "~/Library/LaunchAgents/dev.b89.upkeepinator.notifier.plist"

  caveats do
    <<~EOS
      Upkeepinator Notify is installed and its agent is loaded; launchd keeps it
      running and relaunches it at login. The first notification it shows will
      trigger a macOS permission prompt - approve it, or check
      System Settings > Notifications for "Upkeepinator Notify" if none appears.

      upkeep picks it up automatically - no config change needed.
    EOS
  end
end
