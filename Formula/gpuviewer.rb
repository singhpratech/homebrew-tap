class Gpuviewer < Formula
  desc "GPU task manager that remembers: history, narrated events, per-process telemetry"
  homepage "https://github.com/singhpratech/gpuviewer"
  license any_of: ["MIT", "Apache-2.0"]

  # url/sha256 below are rewritten by .github/workflows/bump.yml from each release's
  # SHA256SUMS-<target> assets; keep exactly one url + sha256 pair per platform block.
  on_macos do
    on_arm do
      url "https://github.com/singhpratech/gpuviewer/releases/download/v0.3.0/gpuviewer-0.3.0-aarch64-apple-darwin.tar.gz"
      sha256 "f452c9b34c2541da75c1093571db7b6d731fedaa7bac07075384bc28b653f385"
    end
    on_intel do
      # No Intel macOS binary is published: gpuviewer's macOS backend targets Apple Silicon.
      url "https://github.com/singhpratech/gpuviewer/archive/refs/tags/v0.3.0.tar.gz"
      sha256 "6d9210cd665ad078649bc5b2b05898bc5ccc901b370803e9b3503c49e78a214d"
      depends_on "rust" => :build
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/singhpratech/gpuviewer/releases/download/v0.3.0/gpuviewer-0.3.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "71c888a413113cec4796d1d384242c9b2934e33bbd6ea88fbb89662fb28df6ee"
    end
  end

  livecheck do
    url :stable
    strategy :github_latest
  end

  # gpuviewer (CLI/TUI), plus from 0.3 on gpuviewer-gui (window app) and gpuviewer-tray
  # (background recorder). Releases before 0.3 carry only the first, so each companion
  # is installed if the archive / source tree has it — an older pinned version still
  # installs, and the test block below insists on all three from 0.3 on.
  def install
    if File.exist?("gpuviewer")
      # Prebuilt release archive.
      bin.install "gpuviewer"
      %w[gpuviewer-gui gpuviewer-tray].each do |b|
        bin.install b if File.exist?(b)
      end
      if OS.linux? && File.directory?("share/applications")
        # Launcher entries + hicolor icons, laid out as in the release tarball.
        (share/"applications").install Dir["share/applications/*.desktop"]
        (share/"icons").install Dir["share/icons/*"]
      end
    else
      # Source tarball (Intel Macs): build every binary crate the tag contains.
      %w[crates/tui crates/gui crates/tray].each do |dir|
        system "cargo", "install", *std_cargo_args(path: dir) if File.directory?(dir)
      end
    end
  end

  def caveats
    <<~EOS
      Recording starts when gpuviewer is open. Try the simulated 8h demo:
        gpuviewer demo
      From 0.3 on, `gpuviewer-gui` opens the window app and `gpuviewer-tray` keeps
      recording in the background ("Start at login" is in its menu).
      Linux NVIDIA users need the driver's libnvidia-ml.so.1 (it ships with the driver).
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gpuviewer --version")
    output = shell_output("#{bin}/gpuviewer --json --once --mock --no-persist")
    assert_match '"type":"frame"', output
    if version >= Version.new("0.3.0")
      # The tray answers --version without a display. The GUI is only checked for
      # presence: a headless test runner cannot open a window.
      assert_match version.to_s, shell_output("#{bin}/gpuviewer-tray --version")
      assert_path_exists bin/"gpuviewer-gui"
    end
  end
end
