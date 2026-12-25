class Catlock < Formula
  desc "Locks the keyboard when a cat steps on it"
  homepage "https://github.com/ujeenet/catlock"
  url "https://github.com/ujeenet/catlock/archive/refs/tags/v1.1.2.tar.gz"
  sha256 "16b3bc6360195e5531f61996dfb0d963251920b2326cd8326fc32d7fa43368a7"
  license "MIT"
  head "https://github.com/ujeenet/catlock.git", branch: "main"

  # Universal binaries: newer macOS versions use these too.
  bottle do
    root_url "https://github.com/ujeenet/catlock/releases/download/v1.1.2"
    sha256 cellar: :any_skip_relocation, arm64_ventura: "1d3689861d78343c2e86b18fd241337e3eb56ed5bbb273a7e83f6194a7085935"
    sha256 cellar: :any_skip_relocation, ventura:       "1d3689861d78343c2e86b18fd241337e3eb56ed5bbb273a7e83f6194a7085935"
  end

  depends_on macos: :ventura

  def install
    args = %w[--disable-sandbox -c release]
    # Bottles run on both Apple silicon and Intel. This needs full Xcode.
    args += %w[--arch arm64 --arch x86_64] if build.bottle?
    system "swift", "build", *args
    bin.install "#{Utils.safe_popen_read("swift", "build", *args, "--show-bin-path").chomp}/catlock"
    # The linker signs only the arm64 half; macOS then never accepts the Accessibility permission.
    system "codesign", "--force", "--sign", "-", "--identifier", "catlock", bin/"catlock"
    pkgshare.install Dir["Sounds/*.mp3"], Dir["Animation/*.mp4"]
  end

  service do
    run opt_bin/"catlock"
    keep_alive successful_exit: false
    process_type :interactive
  end

  def caveats
    <<~EOS
      Start catlock now and at every login:
        brew services start catlock
      Then allow it in System Settings > Privacy & Security > Accessibility.
    EOS
  end

  test do
    assert_match "catlock", shell_output("#{bin}/catlock --version")
  end
end
