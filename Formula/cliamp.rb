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
  version "2.4.1"

  on_macos do
    on_arm do
      url "https://github.com/bjarneo/cliamp/releases/download/v2.4.1/cliamp-darwin-arm64"
      sha256 "8fa560926d6bd7fbd93a5160917a31cdb9a86ae62db54946e8f22ae2fc0061d7"
    end
    on_intel do
      url "https://github.com/bjarneo/cliamp/releases/download/v2.4.1/cliamp-darwin-amd64"
      sha256 "b78f79455e77d5048b24a24b438cbf0d41eb9e0d376e60dcca1e3d981b75c412"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bjarneo/cliamp/releases/download/v2.4.1/cliamp-linux-arm64"
      sha256 "f4e591542bb834fdff2ca21a85101e9b41a1dd35e28756eccfa1a42c265babb3"
    end
    on_intel do
      url "https://github.com/bjarneo/cliamp/releases/download/v2.4.1/cliamp-linux-amd64"
      sha256 "cb6e9a08f2b9617d56b5e472d08d3cd68ad1312a161224a33c6f82e26c1ab2b1"
    end
  end

  resource "icon" do
    url "https://raw.githubusercontent.com/bjarneo/cliamp/v2.4.1/Cliamp.png"
    sha256 "5970299c8877716c4ebabfe9024cf5d4e2225afe8b61bee4b5a3218ce28b9292"
  end

  resource "desktop" do
    url "https://raw.githubusercontent.com/bjarneo/cliamp/v2.4.1/cliamp.desktop"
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
