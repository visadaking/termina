{ ... }:
{
  # mp settings
  programs.mpv = {
    enable = true;

    # gpu-hq
    defaultProfiles = [ "gpu-hq" ];

    config = {
      # libplacebo renderer on vulkan
      vo = "gpu-next";
      gpu-api = "vulkan";

      # vaapi handles h264/hevc/vp9/av1
      hwdec = "auto-safe";

      # upscaling/sharpen for sd sources
      scale = "ewa_lanczossharp";
      cscale = "ewa_lanczossharp";
      dscale = "mitchell";
      correct-downscaling = true;
      linear-downscaling = true;
      sigmoid-upscaling = true;
      deband = true;
      deband-iterations = 2;

      # 23.976/24p content on a 200hz panel
      video-sync = "display-resample";
      interpolation = true;
      tscale = "oversample";

      dither-depth = "auto";
      target-colorspace-hint = true;

      # pipewire audio
      ao = "pipewire";
      audio-channels = "auto-safe";

      # english subs first
      slang = "en,eng";
      sub-auto = "fuzzy";
      sub-font-size = 44;

      # mpv dvd
      dvd-device = "/dev/sr0";

      save-position-on-quit = true;
      keep-open = "yes";
      cache = true;
    };
  };
}
