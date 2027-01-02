# The formula of kawadeomkar/homebrew-tap (P1-PKG-02). For the first release
# release.yml copies it into the tap as a pull request, with the tag's source
# archive and its checksum in place of the two placeholders; every later
# release bumps the tap's copy with `brew bump-formula-pr`. A change here
# reaches the tap only through a pull request there.
class Duscope < Formula
  desc "Fast, queryable disk-usage analyzer with JSON output"
  homepage "https://github.com/kawadeomkar/duscope"
  url "https://github.com/kawadeomkar/duscope/archive/refs/tags/v0.4.2.tar.gz"
  sha256 "d5ef4a7b9a6da8ee405d6776e69a58cfc155da8f306e46018fb0dc3df9cef7c9"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/kawadeomkar/duscope.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/kawadeomkar/tap"
    manifest_sha256 "16cbd82da1b44e9da75b3e864662743052a90c17ce8255c5d932c7229cef9499"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "02addc56c3d7b3f396fb8223c3bfd77b9538cc4e93e76a817368e7d9b1ca7e30"
    sha256 cellar: :any,                 x86_64_linux: "a97439b9eeeabfdbe7b23645b21b08a64d973a9d1a3347b0363c16df544ab99a"
  end

  depends_on "rust" => :build
  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # The root Cargo.toml is a workspace; the binary is the duscope package.
    system "cargo", "install", *std_cargo_args(path: "duscope")
    generate_completions_from_executable(bin/"duscope", "completions")
    (man1/"duscope.1").write Utils.safe_popen_read(bin/"duscope", "man")
  end

  test do
    (testpath/"a/big.bin").write "x" * 8192
    (testpath/"a/small.txt").write "01"
    output = shell_output("#{bin}/duscope top --files #{testpath}/a --json")
    # The path as duscope reports it: symbolic links in testpath resolved.
    assert_match "/a/big.bin", output
    assert_match '"ok":true', output
  end
end
