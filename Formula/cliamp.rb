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
  version "3.0.2"

  on_macos do
    on_arm do
      url "https://github.com/bjarneo/cliamp/releases/download/v3.0.2/cliamp-darwin-arm64"
      sha256 "96a9ae972c0adbb14ac848e1d0f605408a02db03d5e04726083b96ce1bd6089a"
    end
    on_intel do
      url "https://github.com/bjarneo/cliamp/releases/download/v3.0.2/cliamp-darwin-amd64"
      sha256 "dd243d6fd525df8321aa79653774aea0c51178765c6966af839dab57169e652d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bjarneo/cliamp/releases/download/v3.0.2/cliamp-linux-arm64"
      sha256 "63c2c5301ddb373bfc67144b0a77c06006d7f9f86ecab838a480ab792d792f98"
    end
    on_intel do
      url "https://github.com/bjarneo/cliamp/releases/download/v3.0.2/cliamp-linux-amd64"
      sha256 "eea044fd1bab76b285ee3ea8f94c1896a985f031dfb4a984307d8e858cdd86d2"
    end
  end

  resource "icon" do
    url "https://raw.githubusercontent.com/bjarneo/cliamp/v3.0.2/Cliamp.png"
    sha256 "5970299c8877716c4ebabfe9024cf5d4e2225afe8b61bee4b5a3218ce28b9292"
  end

  resource "desktop" do
    url "https://raw.githubusercontent.com/bjarneo/cliamp/v3.0.2/cliamp.desktop"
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
