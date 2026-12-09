class Gpuviewer < Formula
  desc "GPU task manager that remembers: history, narrated events, per-process telemetry"
  homepage "https://github.com/singhpratech/gpuviewer"
  version "0.2.2"
  license any_of: ["MIT", "Apache-2.0"]

  on_macos do
    on_arm do
      url "https://github.com/singhpratech/gpuviewer/releases/download/v0.2.2/gpuviewer-0.2.2-aarch64-apple-darwin.tar.gz"
      sha256 "e5b479e8754bcf4b2a5abb2c58c609df7361a843b27544726f6fbafa10dd6a08"
    end
    on_intel do
      # No Intel macOS binary is published: gpuviewer's macOS backend targets Apple Silicon.
      url "https://github.com/singhpratech/gpuviewer/archive/refs/tags/v0.2.2.tar.gz"
      sha256 "4d5cc35fd7569dd8ff30a92707d9ed22817c3e088638abc7f88930832b50e8ad"
      depends_on "rust" => :build
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/singhpratech/gpuviewer/releases/download/v0.2.2/gpuviewer-0.2.2-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "a9ea11507efe6c96122e98b55c1ea42efd21eac331f715f49c70524bdc2cc20f"
    end
  end

  def install
    if File.exist?("gpuviewer")
      bin.install "gpuviewer"
    else
      system "cargo", "install", *std_cargo_args(path: "crates/tui")
    end
  end

  def caveats
    <<~EOS
      Recording starts when gpuviewer is open. Try the simulated 8h demo:
        gpuviewer demo
      Linux NVIDIA users need the driver's libnvidia-ml.so.1 (it ships with the driver).
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gpuviewer --version")
    output = shell_output("#{bin}/gpuviewer --json --once --mock --no-persist")
    assert_match '"type":"frame"', output
  end
end
