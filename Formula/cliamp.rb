class Cliamp < Formula
  desc "A retro terminal music player inspired by Winamp 2.x"
  homepage "https://github.com/bjarneo/cliamp"

  head do
    url "https://github.com/bjarneo/cliamp.git", branch: "main"
    depends_on "go" => :build
  end

  depends_on "flac"
  depends_on "libvorbis"
  depends_on "libogg"
  depends_on "mpg123"
  depends_on "ffmpeg" => :recommended
  depends_on "yt-dlp" => :recommended
  version "3.0.1"

  on_macos do
    on_arm do
      url "https://github.com/bjarneo/cliamp/releases/download/v3.0.1/cliamp-darwin-arm64"
      sha256 "56909b1cf97a22fd9ba21a1abe28d8d17a9cf49159f63a4540ea21cf38a49cf9"
    end
    on_intel do
      url "https://github.com/bjarneo/cliamp/releases/download/v3.0.1/cliamp-darwin-amd64"
      sha256 "356f0d4366ae88ae51e6708c8a223833c49d4b8b58c4fb9f74283e6ad4335a0e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bjarneo/cliamp/releases/download/v3.0.1/cliamp-linux-arm64"
      sha256 "98552aa709dd10d18db4314ef882b1492c5f840b04395cbdbfc48a7f620858b8"
    end
    on_intel do
      url "https://github.com/bjarneo/cliamp/releases/download/v3.0.1/cliamp-linux-amd64"
      sha256 "89ad28b6b794d35d378178f351c00c698615600a8fdb34ff22c7a8c4a32fd124"
    end
  end

  resource "icon" do
    url "https://raw.githubusercontent.com/bjarneo/cliamp/v3.0.1/Cliamp.png"
    sha256 "5970299c8877716c4ebabfe9024cf5d4e2225afe8b61bee4b5a3218ce28b9292"
  end

  resource "desktop" do
    url "https://raw.githubusercontent.com/bjarneo/cliamp/v3.0.1/cliamp.desktop"
    sha256 "3e2af63bbd6ddfbee31f2312a82d39d56bb332d209f2593450a4c93194386ebe"
  end

  def install
    if build.head?
      # Build from source for HEAD
      system "go", "build", "-ldflags", "-s -w", "-o", bin/"cliamp", "."
    else
      # Use pre-built binary for stable releases
      binary = Dir["cliamp-*"].first
      bin.install binary => "cliamp"
    end

    # Ship icon under pkgshare so it's always available; expose as
    # XDG icon + desktop entry on Linux for app-launcher integration.
    resource("icon").stage { pkgshare.install "Cliamp.png" => "cliamp.png" }

    on_linux do
      (share/"icons/hicolor/512x512/apps").install_symlink pkgshare/"cliamp.png"
      (share/"pixmaps").install_symlink pkgshare/"cliamp.png"
      resource("desktop").stage { (share/"applications").install "cliamp.desktop" }
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cliamp --version")
  end
end
