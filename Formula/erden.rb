# Written by release/write-package-manifests.mjs in erden-sh/erden from release/pins/0.3.0.json, and updated
# by its release workflow. Do not edit by hand.
class Erden < Formula
  desc "Check, package and publish ontologies with the Erden registry"
  homepage "https://erden.sh"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/erden-sh/erden/releases/download/v0.3.0/erden-0.3.0-darwin-arm64.tar.xz"
      sha256 "d48b8654320cdc9d20999584291c001a77e568dd045a7b83286cc08d9ecce96e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/erden-sh/erden/releases/download/v0.3.0/erden-0.3.0-linux-arm64.tar.xz"
      sha256 "dd8322a40e71434497ee143e6193623b6dcb45a4fabf90ad66aabf156b2fb387"
    end
    on_intel do
      url "https://github.com/erden-sh/erden/releases/download/v0.3.0/erden-0.3.0-linux-x64.tar.xz"
      sha256 "69d8f5ac0688f18e05f3c3dd4005db713d6c0a9ce436050a538166f2f61b32b3"
    end
  end

  depends_on arch: :arm64 if OS.mac?

  # The engines check their own SHA-256 before every run, and bin/erden carries the CLI inside its Node.js, so nothing
  # in the archive may be stripped or rewritten.
  skip_clean "libexec"

  def install
    libexec.install Dir["*"]
    bin.install_symlink libexec/"bin/erden", libexec/"bin/den"
    # `erden completions` exists in every single-executable archive (no lib/dist) and in the others that ship it.
    if !(libexec/"lib/dist").exist? || (libexec/"lib/dist/completions.js").exist?
      generate_completions_from_executable(bin/"erden", "completions")
    end
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/erden --version").strip
    assert_equal shell_output("#{bin}/erden help"), shell_output("#{bin}/den help")
    doctor = JSON.parse(shell_output("#{bin}/erden doctor --json"))
    assert_equal "passed", doctor["outcome"]
    system bin/"erden", "init", testpath/"project", "--json"
    assert_path_exists testpath/"project/erden.config.json"
  end
end
