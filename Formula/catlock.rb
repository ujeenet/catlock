class Catlock < Formula
  desc "Locks the keyboard when a cat steps on it"
  homepage "https://github.com/ujeenet/catlock"
  url "https://github.com/ujeenet/catlock/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "d022d3f503f1db554360dedcaad5e2df1386890d2f13116501ee4b1c4947e422"
  license "MIT"
  head "https://github.com/ujeenet/catlock.git", branch: "main"

  depends_on macos: :ventura

  def install
    args = %w[--disable-sandbox -c release]
    # Bottles run on both Apple silicon and Intel. This needs full Xcode.
    args += %w[--arch arm64 --arch x86_64] if build.bottle?
    system "swift", "build", *args
    bin.install "#{Utils.safe_popen_read("swift", "build", *args, "--show-bin-path").chomp}/catlock"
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
