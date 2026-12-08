{ ... }:
{
  xdg.configFile."kitty/themes/noctalia.conf".text = ''
    # Tokyo Night Storm palette for Kitty.

    foreground              #c0caf5
    background              #24283b
    selection_foreground    #c0caf5
    selection_background    #364a82
    cursor                  #c0caf5
    cursor_text_color       #24283b
    url_color               #73daca

    active_border_color     #7aa2f7
    inactive_border_color   #565f89
    active_tab_foreground   #c0caf5
    active_tab_background   #364a82
    inactive_tab_foreground #a9b1d6
    inactive_tab_background #1f2335
    tab_bar_background      #1f2335

    color0  #1d202f
    color8  #414868
    color1  #f7768e
    color9  #f7768e
    color2  #9ece6a
    color10 #9ece6a
    color3  #e0af68
    color11 #e0af68
    color4  #7aa2f7
    color12 #7aa2f7
    color5  #bb9af7
    color13 #bb9af7
    color6  #7dcfff
    color14 #7dcfff
    color7  #a9b1d6
    color15 #c0caf5
  '';

  xdg.configFile."kitty/kitty.conf".text = ''
    # termina kitty config
    # base: termina-dots/config/kitty
    # ghostty parity: opacity, padding, blur, cursor, keybinds

    cursor_trail 1
    window_padding_width 8 10

    include themes/noctalia.conf

    hide_window_decorations no
    background_opacity 0.88
    background_blur 1

    font_family Maple Mono NF
    font_size 11.5
    bold_font Maple Mono NF
    italic_font Maple Mono NF
    bold_italic_font Maple Mono NF

    cursor_shape beam
    cursor_blink_interval 0.5

    scrollback_lines 10000
    enable_audio_bell no

    tab_bar_style powerline
    tab_powerline_style slanted
    tab_bar_edge bottom
    tab_title_template "{index}: {title}"

    # clipboard / tabs / windows
    # ghostty parity: selecting text copies it to the system clipboard
    copy_on_select clipboard
    strip_trailing_spaces smart
    map ctrl+shift+c copy_to_clipboard
    map ctrl+shift+v paste_from_clipboard
    map ctrl+shift+t new_tab
    map ctrl+shift+n new_os_window

    # scrolling
    map ctrl+shift+up scroll_line_up
    map ctrl+shift+down scroll_line_down
    map ctrl+shift+home scroll_home
    map ctrl+shift+end scroll_end

    # font size
    map ctrl+shift+equal increase_font_size
    map ctrl+shift+minus decrease_font_size
    map ctrl+shift+backspace restore_font_size

    # split/window switching
    map ctrl+shift+[ previous_window
    map ctrl+shift+] next_window
  '';
}
