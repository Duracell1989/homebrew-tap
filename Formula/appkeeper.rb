class Appkeeper < Formula
  desc "Fetch release notes for outdated packages and upgrade them on request"
  homepage "https://github.com/Duracell1989/appkeeper"
  url "https://github.com/Duracell1989/appkeeper/archive/refs/tags/v0.24.1.tar.gz"
  sha256 "f8705cfc3303b1fe20e778cab22835a19f98d25a909ad405c1ed4fe11f21705f"
  license "MIT"

  depends_on xcode: ["16.0", :build]
  depends_on macos: :sonoma

  def install
    system "swift", "build", "--disable-sandbox", "-c", "release"
    bin.install ".build/release/appkeep"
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
