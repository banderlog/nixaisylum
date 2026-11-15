## rust dev tools
{ pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    rustc
    cargo
    cargo-audit
    cargo-deny
    cargo-fuzz
    cargo-nextest
    rustfmt
    clippy
    rust-analyzer
    pkg-config
    gcc
    openssl
    openssl.dev
  ];

  environment.variables = {
    # Required for rust-analyzer to find the Rust standard library source
    RUST_SRC_PATH = "${pkgs.rust.packages.stable.rustPlatform.rustLibSrc}";

    # Tells pkg-config and openssl-sys where OpenSSL headers and libraries live
    PKG_CONFIG_PATH = "${pkgs.openssl.dev}/lib/pkgconfig";
    OPENSSL_DIR = "${pkgs.openssl.dev}";
    OPENSSL_LIB_DIR = "${pkgs.openssl.out}/lib";
    OPENSSL_INCLUDE_DIR = "${pkgs.openssl.dev}/include";
  };
}
