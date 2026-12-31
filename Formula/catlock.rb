class Catlock < Formula
  desc "Locks the keyboard when a cat steps on it"
  homepage "https://github.com/ujeenet/catlock"
  url "https://github.com/ujeenet/catlock/archive/refs/tags/v1.1.4.tar.gz"
  sha256 "332a07fa2883d4fbcd5b3d7669c502c8bc618f9946de7b4882cb89c599337bb6"
  license "MIT"
  head "https://github.com/ujeenet/catlock.git", branch: "main"

  # Universal binaries: newer macOS versions use these too.
  bottle do
    root_url "https://github.com/ujeenet/catlock/releases/download/v1.1.4"
    sha256 cellar: :any_skip_relocation, arm64_ventura: "490c66fd46008f3a474094b252636572a3cee42466ecba828851e53ac03a9b41"
    sha256 cellar: :any_skip_relocation, ventura:       "490c66fd46008f3a474094b252636572a3cee42466ecba828851e53ac03a9b41"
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
