# Restore pkgs.kernelPatches.tools_128bit_types for the Raspberry Pi vendor kernel.
#
# With glibc >= 2.44, aarch64 asm/sigcontext.h and asm/ptrace.h use __u128,
# which the kernel's tools/include/linux/types.h only defines since Linux 7.3.
# Without it, tools/bpf/resolve_btfids fails to build ("unknown type name
# '__u128'").
#
# nixos-hardware applies this patch only if nixpkgs provides it, but nixpkgs
# removed it (NixOS/nixpkgs@9a89be8c46) once no mainline kernel needed it.
# Drop this module once nixos-hardware ships the patch itself or the RPi
# kernel is 7.3+.
{ ... }:

{
  nixpkgs.overlays = [
    (final: prev: {
      kernelPatches = prev.kernelPatches // {
        tools_128bit_types = rec {
          name = "tools-add-128-bit-integer-types-for-aarch64";
          patch = final.fetchpatch {
            name = name + ".patch";
            url = "https://github.com/torvalds/linux/commit/10a47fb67340bca274276faf855d7d460afd9a7a.patch";
            hash = "sha256-w6ZnvodW2kS3bqtZVvVN5qDt1Zc7fJvnywki3MBsER0=";
          };
        };
      };
    })
  ];
}
