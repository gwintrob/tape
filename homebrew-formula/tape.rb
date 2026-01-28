class Tape < Formula
  desc "Simple CLI screen recorder for macOS"
  homepage "https://github.com/gwintrob/tape"
  url "https://github.com/gwintrob/tape/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "20e46033440a577b340b803d102308a6992de93cb813e8c61dfab89526e4442f"
  license "MIT"

  depends_on :macos => :sequoia
  depends_on xcode: ["15.0", :build]

  def install
    system "swift", "build", "-c", "release", "--disable-sandbox"
    bin.install ".build/release/tape"
  end

  test do
    assert_match "tape", shell_output("#{bin}/tape 2>&1", 1)
  end
end
