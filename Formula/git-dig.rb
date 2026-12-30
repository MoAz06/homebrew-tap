class GitDig < Formula
  desc "Find out who removed a line of code, and when"
  homepage "https://github.com/MoAz06/git-dig"
  url "https://github.com/MoAz06/git-dig/releases/download/v0.7.0/git-dig-linux-x86_64.tar.gz"
  sha256 "aefcc59bdd86f39d62dc4e03045c09dc7b0ca85c3c1a3e8ce172855ba4594dcd"
  license "MIT"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      url "https://github.com/MoAz06/git-dig/releases/download/v0.7.0/git-dig-macos-arm64.tar.gz"
      sha256 "65539dcde0a0b335feba85c497f8a6cb1b04edbbb1cdd9b5cd50784cde46f8d4"

      depends_on "fzf"
    end

    # Without fzf, because Homebrew would have to compile that on an Intel Mac.
    on_intel do
      url "https://github.com/MoAz06/git-dig/releases/download/v0.7.0/git-dig-macos-x86_64.tar.gz"
      sha256 "1d8e4d902000df73d0fc026f304d33a627d2ba5c40ee519f920ea01540739e95"
    end
  end

  on_linux do
    depends_on "fzf"

    on_arm do
      url "https://github.com/MoAz06/git-dig/releases/download/v0.7.0/git-dig-linux-aarch64.tar.gz"
      sha256 "efd36ba381a23765e8b840762c1f5197b66462003fd32cd6e1f27e5b6b70e157"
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
