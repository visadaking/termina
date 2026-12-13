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

      # 24p on a 200hz panel, no temporal smoothing
      video-sync = "display-resample";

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

    # deband is worth it on sd: dvd, old recordings, low-res anime.
    # 1080p+ stays untouched, since it eats fine detail there.
    profiles.sd = {
      profile-desc = "low-res sources";
      profile-cond = "height <= 720";
      deband = true;
      deband-iterations = 2;
      deinterlace = "auto";
    };
  };

  # the shim reads its own mpv.conf, so pull in the settings above
  xdg.configFile."jellyfin-mpv-shim/mpv.conf".text = ''
    include=~/.config/mpv/mpv.conf
  '';
}
