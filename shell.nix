{ pkgs ? import <nixpkgs> {} }:

pkgs.mkShell {
  buildInputs = with pkgs; [
    packwiz
    flyctl
    # terraform
  ];
}