# Newest upstream claude-code, independent of the nixos-26.05 channel.
#
# The nixpkgs derivation takes a `manifest` argument and derives both the
# download URL and the binary's sha256 from it, so pinning a newer release is
# just a matter of vendoring a newer manifest.json -- no hashes to compute and
# no fork of the derivation (wrapper, ripgrep/procps, bubblewrap sandbox and
# DISABLE_AUTOUPDATER all come along unchanged).
#
# Bump with:  just claude        (or `just claude stable`)
{ pkgs ? import <nixpkgs> { } }:

pkgs.claude-code.override {
  manifest = pkgs.lib.importJSON ./manifest.json;
}
