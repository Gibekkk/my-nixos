{ pkgs, ... }: {
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    # VA-API driver for the Intel HD 5500 (Broadwell): hardware video decoding.
    # Without it, video (e.g. the video wallpaper in plasmashell) was decoded
    # and colour-converted on the CPU. libva picks it automatically for i915.
    # (The AMD Radeon already has radeonsi_drv_video from Mesa.)
    # ROCm OpenCL (rocmPackages.clr.icd) was removed: it does not support the
    # GCN 1.0 Radeon R7 M260X.
    extraPackages = [ pkgs.intel-vaapi-driver ];
  };
}
