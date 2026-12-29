class GitDig < Formula
  desc "Find out who removed a line of code, and when"
  homepage "https://github.com/MoAz06/git-dig"
  url "https://github.com/MoAz06/git-dig/releases/download/v0.5.0/git-dig-linux-x86_64.tar.gz"
  sha256 "723c7d8f1cb4be2fe4ed544fbab9a606a67483c189a70e7deb64137da44c1e6c"
  license "MIT"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      url "https://github.com/MoAz06/git-dig/releases/download/v0.5.0/git-dig-macos-arm64.tar.gz"
      sha256 "df98fe9726d83c925e92fe86d3e1e1adcc04976c10478421457b526a9d7a39fe"

      depends_on "fzf"
    end

    # Without fzf, because Homebrew would have to compile that on an Intel Mac.
    on_intel do
      url "https://github.com/MoAz06/git-dig/releases/download/v0.5.0/git-dig-macos-x86_64.tar.gz"
      sha256 "529cc1462df6219ba2c88a737b51ea3a7de3bf10e189a660e386a9db84b4c38c"
    end
  end

  on_linux do
    depends_on arch: :x86_64
    depends_on "fzf"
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
