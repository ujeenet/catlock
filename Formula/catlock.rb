class Catlock < Formula
  desc "Locks the keyboard when a cat steps on it"
  homepage "https://github.com/ujeenet/catlock"
  url "https://github.com/ujeenet/catlock/archive/refs/tags/v1.1.1.tar.gz"
  sha256 "6b9ece4bd35898297e1aaf2486073ce15b629a0b609528ab64700d23fb33a1dd"
  license "MIT"
  head "https://github.com/ujeenet/catlock.git", branch: "main"

  # Universal binaries: newer macOS versions use these too.
  bottle do
    root_url "https://github.com/ujeenet/catlock/releases/download/v1.1.1"
    sha256 cellar: :any_skip_relocation, arm64_ventura: "26b73f67546300d06faeab2146ed33280da60a97315757dd4ee86d68412e4b62"
    sha256 cellar: :any_skip_relocation, ventura:       "26b73f67546300d06faeab2146ed33280da60a97315757dd4ee86d68412e4b62"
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
