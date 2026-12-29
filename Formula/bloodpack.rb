class Bloodpack < Formula
  desc "Pack repositories into token-efficient LLM context"
  homepage "https://github.com/sourabhjagga/bloodpack"
  version "0.1.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/sourabhjagga/bloodpack/releases/download/v0.1.0/bloodpack-macos-arm64"
      sha256 "33b732c52ea22a2ed3c297865ec9896d5df76cf1265710f9db981ffb7b5beea8"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/sourabhjagga/bloodpack/releases/download/v0.1.0/bloodpack-linux-x86_64"
      sha256 "fa47509af467bdca9fb68971789b6d2a68c231ad8c67bf8ec462fc6fa902b5e0"
    end
    on_arm do
      url "https://github.com/sourabhjagga/bloodpack/releases/download/v0.1.0/bloodpack-linux-arm64"
      sha256 "1a094554bc789bdc09860a1cdc64992fc27d2da13ddaa7cf9978e352d3c80a5b"
    end
  end

  def install
    bin.install Dir["bloodpack-*"].first => "bloodpack"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bloodpack --version")
  end
end
