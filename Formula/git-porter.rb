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
      url "https://github.com/kitten/git-porter/releases/download/v0.2.0/git-porter-0.2.0-macos-arm64.tar.gz"
      sha256 "f37cf01601c113603f69a51a405a83d4bb4f9577c64a81f33f17c4888e162758"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/kitten/git-porter/releases/download/v0.2.0/git-porter-0.2.0-linux-arm64.tar.gz"
      sha256 "a87b450fe1622fa1c920779cfbbdaa6ad6a0996817080f8da00f98d22b933fdb"
    end
    on_intel do
      url "https://github.com/kitten/git-porter/releases/download/v0.2.0/git-porter-0.2.0-linux-x86_64.tar.gz"
      sha256 "d2b3e02bedb5f977858adec5a6831fc249b1a3a75e76272fa79c613680789ffe"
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
