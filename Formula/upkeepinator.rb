class Upkeepinator < Formula
  desc "Fetch and archive release notes for outdated Homebrew packages"
  homepage "https://github.com/Duracell1989/upkeepinator"
  url "https://github.com/Duracell1989/upkeepinator/archive/refs/tags/v0.23.0.tar.gz"
  sha256 "c47eaf0c8f62e025636cd43048b309e6d95ff146992e4f2cc6053075a0e890ac"
  license "MIT"

  depends_on xcode: ["16.0", :build]
  depends_on macos: :sonoma

  def install
    system "swift", "build", "--disable-sandbox", "-c", "release"
    bin.install ".build/release/upkeep"
  end

  test do
    # Must stay on a path that reads nothing and writes nothing: `brew test`
    # sandboxes the working directory but NOT $HOME, and Foundation's
    # homeDirectoryForCurrentUser reads getpwuid rather than $HOME, so there
    # is no way to point a real run at scratch state. v0.1.0's test ran the
    # binary bare and fetched notes into the tester's actual archive.
    assert_match version.to_s, shell_output("#{bin}/upkeep --version")
    assert_match "--update", shell_output("#{bin}/upkeep --help")
  end
end
