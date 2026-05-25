# glitzy

> **adjective**
>
> *1. attractive in a showy and often superficial way*

[Nixpkgs](https://github.com/NixOS/nixpkgs) wrapper that adds `x86-64-v3` and `-O3` optimizations by default across all packages, and LTO from the earliest point in the bootstrap

## Usage

`glitzy` can be imported similar to Nixpkgs itself. The overlays and configuration changes will be automatically applied

```nix
let
  glitzy = fetchTarball "https://github.com/getchoo/glitzy/archive/refs/main.tar.gz";
in

(import glitzy { }).hello
```

When encountering packages that fail to build with LTO, try adding `enableLTO = false` to its arguments. It is also recommended to open an issue here reporting it, or to make a PR yourself modifying `lto-fixes-overlay.nix`!

## Special Thanks

- [@RossComputerGuy](https://github.com/RossComputerGuy) in https://github.com/NixOS/nixpkgs/pull/399656 for helping me figure out the `--plugin` issue in `bintools`
