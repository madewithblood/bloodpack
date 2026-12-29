class Bloodpack < Formula
  desc "Pack repositories into token-efficient LLM context"
  homepage "https://github.com/madewithblood/bloodpack"
  version "0.1.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/madewithblood/bloodpack/releases/download/v0.1.1/bloodpack-macos-arm64"
      sha256 "a8afd590630f64af6bdd43ff5c6f8ad50393953c22d6e77d60053a5544dfa797"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/madewithblood/bloodpack/releases/download/v0.1.1/bloodpack-linux-x86_64"
      sha256 "7184ac445e132f72a423d805aa473640ac4e9ba39a8829255ca4e6abbb82e52b"
    end
    on_arm do
      url "https://github.com/madewithblood/bloodpack/releases/download/v0.1.1/bloodpack-linux-arm64"
      sha256 "56cea6d1c46c33ce9928cea483e163620e39c9209cdae9bcbdd1ed81d444085c"
    end
  end

  def install
    bin.install Dir["bloodpack-*"].first => "bloodpack"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bloodpack --version")
  end
end
