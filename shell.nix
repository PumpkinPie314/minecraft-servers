{ pkgs ? import <nixpkgs> {} }:

pkgs.mkShell {
  buildInputs = with pkgs; [
    packwiz
    awscli2
    nodejs_24
  ];
}