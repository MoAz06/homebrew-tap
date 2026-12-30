class GitDig < Formula
  desc "Find out who removed a line of code, and when"
  homepage "https://github.com/MoAz06/git-dig"
  url "https://github.com/MoAz06/git-dig/releases/download/v0.6.0/git-dig-linux-x86_64.tar.gz"
  sha256 "d6bc12c69c47f4ff285c43f7318d8a5978630d528b9f687f4b977d516bbf4bfc"
  license "MIT"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      url "https://github.com/MoAz06/git-dig/releases/download/v0.6.0/git-dig-macos-arm64.tar.gz"
      sha256 "5e549f2d9bdf0e551b8449b6ae584b0a5c2ae2ca2489a075c62e3f95a19f78b0"

      depends_on "fzf"
    end

    # Without fzf, because Homebrew would have to compile that on an Intel Mac.
    on_intel do
      url "https://github.com/MoAz06/git-dig/releases/download/v0.6.0/git-dig-macos-x86_64.tar.gz"
      sha256 "9149998afe2b1b651767c075ecfb380c2eddefac485aa7e3c31b9f6d5961356a"
    end
  end

  on_linux do
    depends_on "fzf"

    on_arm do
      url "https://github.com/MoAz06/git-dig/releases/download/v0.6.0/git-dig-linux-aarch64.tar.gz"
      sha256 "6c734b47ddebd193c1548ea75c35ffe0233a49199f5d3b944e72d4d840002d50"
    end
  end

  def install
    bin.install "git-dig"
    man1.install "git-dig.1"
    prefix.install "THIRD-PARTY-LICENSES"
  end

  test do
    system "git", "init", "-q"
    system "git", "config", "user.name", "Test"
    system "git", "config", "user.email", "test@example.com"
    (testpath/"notes.txt").write "keep this\nremove this\n"
    system "git", "add", "notes.txt"
    system "git", "commit", "-q", "-m", "Add notes"
    (testpath/"notes.txt").atomic_write "keep this\n"
    system "git", "commit", "-q", "-a", "-m", "Clean up"

    output = shell_output("#{bin}/git-dig --removed 'remove this'")
    assert_match "Clean up", output
    assert_match "- notes.txt: remove this", output
  end
end
