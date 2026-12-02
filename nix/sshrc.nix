{ pkgs, ... }:

# This is probably the most basic way to install a package from github. Keep it as reference even if we end up ditching sshrc.
#
# The standard environment is the basic build environment for building nixos packages. Here, we're not actually building anything, just copying committed shell
# scripts into the output as-is, so, we could probably make a much more minimalist derivation instead, but this works and is very simple, so, it will do for now.
# The current setup likely means that this derivation will get rebuild whenever stdenv changes, but since building it is essentially a no-op, it's no big deal.
#
# References :
# * https://github.com/NixOS/nixpkgs/blob/master/doc/stdenv/stdenv.chapter.md
# * https://nixos.org/guides/nix-pills/19-fundamentals-of-stdenv
# * https://ryantm.github.io/nixpkgs/stdenv/stdenv/
# * https://nlewo.github.io/nixos-manual-sphinx/configuration/adding-custom-packages.xml.html
#
let
  sshrc =
    with pkgs;
    stdenv.mkDerivation {
      name = "sshrc";
      src = pkgs.fetchFromGitHub {
        # The original repo (and user) are gone :/
        # owner = "Russell91";
        owner = "toadjaune";
        repo = "sshrc";
        rev = "0.6.2";
        hash = "sha256-isRAc8m41Nku9mVVuw/mU/t1g0lOiNHpu6I/N8c16Gw=";
      };
      dontBuild = true; # There's nothing to build here, just copying files as-is
      installPhase = ''
        mkdir -p $out/bin
        cp sshrc $out/bin/sshrc
        cp moshrc $out/bin/moshrc
      '';
    };
in
{
  home.packages = [ sshrc ];
}

# TODO: The sshrc config is still managed by ansible. Migrate it here (probably removing parts of it in the process)
