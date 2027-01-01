class MkitDomquery < Formula
  desc "Modular CLI toolkit for domain availability, RDAP/WHOIS, DNS security & SSL audits"
  homepage "https://domquery.de"
  url "https://github.com/Only4Demo/MKIT-DomQuery/archive/refs/tags/v4.58.1.tar.gz"
  sha256 "c80d67f95c63c6517b5747d48d233f44aad5298897aaad55f1fca4e78a3f48e0"
  license "MIT"
  version "4.58.1"

  depends_on "python@3"

  def install
    prefix.install "domquery.zsh", "domquery.bash", "domquery_linux.bash", "de_words.txt", "en_words.txt", "install.sh", "uninstall.sh", "VERSION", "README.md", "LICENSE"
    (bin/"domquery-setup").write <<~EOS
      #!/usr/bin/env bash
      exec bash "#{prefix}/install.sh" "$@"
    EOS
  end

  def caveats
    <<~EOS
      Run once to register the 34 domq-* functions in your shell (~/.zshrc or ~/.bashrc):
        domquery-setup
    EOS
  end

  test do
    assert_match version.to_s, File.read("#{prefix}/domquery.zsh")
  end
end
