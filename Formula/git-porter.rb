class GitPorter < Formula
  desc "Guarded Git handoff between your laptop and an agent box"
  homepage "https://github.com/kitten/git-porter"
  license "MIT"

  uses_from_macos "git"
  uses_from_macos "openssh"

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sonoma
    on_arm do
      url "https://github.com/kitten/git-porter/releases/download/v0.2.1/git-porter-0.2.1-macos-arm64.tar.gz"
      sha256 "3efd9d65ff1bc70d5845cefb94ca96e8a6e8c6cc5c4b22ae2c2321b0a5ef8dd6"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/kitten/git-porter/releases/download/v0.2.1/git-porter-0.2.1-linux-arm64.tar.gz"
      sha256 "d241a3c962fff1550819416a33a9f69c126f2e56191bfc60b627a2a0979d29c8"
    end
    on_intel do
      url "https://github.com/kitten/git-porter/releases/download/v0.2.1/git-porter-0.2.1-linux-x86_64.tar.gz"
      sha256 "649a65b81ac2167f30cdac36c67d9381aa68b256a6d08d713df0377a7200c352"
    end
  end

  def install
    bin.install "git-porter", "git-send", "git-receive"
    doc.install "README.md"
  end

  test do
    ENV["XDG_CONFIG_HOME"] = testpath/"config"
    ENV["XDG_DATA_HOME"] = testpath/"data"
    ENV["XDG_CACHE_HOME"] = testpath/"cache"
    ENV["XDG_STATE_HOME"] = testpath/"state"
    ENV["XDG_RUNTIME_DIR"] = testpath/"run"
    (testpath/"run").mkpath
    (testpath/"run").chmod 0700
    ENV["GIT_CONFIG_NOSYSTEM"] = "1"
    ENV["GIT_CONFIG_GLOBAL"] = File::NULL
    system "git", "init", "--initial-branch=main"
    assert_match version.to_s, shell_output("#{bin}/git-porter --version")
    assert_match "No such file or directory", shell_output("#{bin}/git-porter key:public 2>&1", 1)
    %w[git-send git-receive].each do |command|
      assert_match "--branch requires a branch name", shell_output("#{bin}/#{command} --branch 2>&1", 1)
    end
  end
end
