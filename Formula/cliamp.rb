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
  version "2.5.0"

  on_macos do
    on_arm do
      url "https://github.com/bjarneo/cliamp/releases/download/v2.5.0/cliamp-darwin-arm64"
      sha256 "de8c93d1286bf557aa36b23d77441caacd1d164d7101506c9db75bb46361d66c"
    end
    on_intel do
      url "https://github.com/bjarneo/cliamp/releases/download/v2.5.0/cliamp-darwin-amd64"
      sha256 "9cbf86f5bf90fabe87135fdd0f5c2e055bda8ad77b78295814336297e0b15207"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bjarneo/cliamp/releases/download/v2.5.0/cliamp-linux-arm64"
      sha256 "e470739537ae06b3055db2ad94335f88a617dca14e2865e613cd225f55157daf"
    end
    on_intel do
      url "https://github.com/bjarneo/cliamp/releases/download/v2.5.0/cliamp-linux-amd64"
      sha256 "81e08ccc2b48f4ba5a4b293283a01448c945bc3dff6012b6dedf6be8ef6bc8c2"
    end
  end

  resource "icon" do
    url "https://raw.githubusercontent.com/bjarneo/cliamp/v2.5.0/Cliamp.png"
    sha256 "5970299c8877716c4ebabfe9024cf5d4e2225afe8b61bee4b5a3218ce28b9292"
  end

  resource "desktop" do
    url "https://raw.githubusercontent.com/bjarneo/cliamp/v2.5.0/cliamp.desktop"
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
