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
  version "3.0.0"

  on_macos do
    on_arm do
      url "https://github.com/bjarneo/cliamp/releases/download/v3.0.0/cliamp-darwin-arm64"
      sha256 "d81ffa5f56074cbabd99428e30b77f6d8acabf2e40b1fc9e597a53568abd33d6"
    end
    on_intel do
      url "https://github.com/bjarneo/cliamp/releases/download/v3.0.0/cliamp-darwin-amd64"
      sha256 "6c2bc08aa99c1e9e70b5e22d528b90f4f1c04f679c32b5bafe286e4f975deba9"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bjarneo/cliamp/releases/download/v3.0.0/cliamp-linux-arm64"
      sha256 "5172c2e927c36ca86d1d8cf12857df5ebb298ffff3b7dc1ea0d10d3d74f2cbfa"
    end
    on_intel do
      url "https://github.com/bjarneo/cliamp/releases/download/v3.0.0/cliamp-linux-amd64"
      sha256 "96c4220e9faae17e4286840cb9a28ff0ed4da83bdbd31f856c7b1b7861d381a6"
    end
  end

  resource "icon" do
    url "https://raw.githubusercontent.com/bjarneo/cliamp/v3.0.0/Cliamp.png"
    sha256 "5970299c8877716c4ebabfe9024cf5d4e2225afe8b61bee4b5a3218ce28b9292"
  end

  resource "desktop" do
    url "https://raw.githubusercontent.com/bjarneo/cliamp/v3.0.0/cliamp.desktop"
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
