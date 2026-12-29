class Bloodpack < Formula
  desc "Pack repositories into token-efficient LLM context"
  homepage "https://github.com/sourabhjagga/bloodpack"
  version "0.1.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/sourabhjagga/bloodpack/releases/download/v0.1.0/bloodpack-macos-arm64"
      sha256 "REPLACE_WITH_MACOS_ARM64_SHA256"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/sourabhjagga/bloodpack/releases/download/v0.1.0/bloodpack-linux-x86_64"
      sha256 "REPLACE_WITH_LINUX_X86_64_SHA256"
    end
    on_arm do
      url "https://github.com/sourabhjagga/bloodpack/releases/download/v0.1.0/bloodpack-linux-arm64"
      sha256 "REPLACE_WITH_LINUX_ARM64_SHA256"
    end
  end

  def install
    bin.install Dir["bloodpack-*"].first => "bloodpack"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bloodpack --version")
  end
end
