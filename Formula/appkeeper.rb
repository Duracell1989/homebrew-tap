class Appkeeper < Formula
  desc "Fetch release notes for outdated packages and upgrade them on request"
  homepage "https://github.com/Duracell1989/appkeeper"
  url "https://github.com/Duracell1989/appkeeper/releases/download/v0.24.2/appkeep-0.24.2-universal.tar.gz"
  sha256 "420cf6547067fc7eb91d59cdb2c598e0bdf0b87d3143efaf57950e85423b42ae"
  license "MIT"

  depends_on macos: :sonoma

  # Prebuilt since 0.24.2: one universal binary (Apple silicon and Intel),
  # signed and notarized by the release workflow, so no Xcode is needed.
  def install
    bin.install "appkeep"
  end

  test do
    # Must stay on a path that reads nothing and writes nothing: `brew test`
    # sandboxes the working directory but NOT $HOME, and Foundation's
    # homeDirectoryForCurrentUser reads getpwuid rather than $HOME, so there
    # is no way to point a real run at scratch state. v0.1.0's test ran the
    # binary bare and fetched notes into the tester's actual archive.
    assert_match version.to_s, shell_output("#{bin}/appkeep --version")
    assert_match "--update", shell_output("#{bin}/appkeep --help")
  end
end
