class MkitDomquery < Formula
  desc "Modular CLI toolkit for domain availability, RDAP/WHOIS, DNS security & SSL audits"
  homepage "https://domquery.de"
  url "https://github.com/Only4Demo/MKIT-DomQuery/archive/refs/tags/v4.41.5.tar.gz"
  sha256 "db3dac0b59f2145ee30556aa101a1324b2ade36915669ed324dd7a6eced97f03"
  license "MIT"
  version "4.41.5"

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
