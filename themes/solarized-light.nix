# Solarized（本家。Ethan Schoonover）の明るい版（明るい場所用）。本家の16色（https://ethanschoonover.com/solarized/）
# Neovim は maxmx03/solarized.nvim（本家の16色をそのまま使う。コードの色分けは標準の winter）
# 色の名前（bg・fg など）は、どのテーマでも同じ役割の名前（palette.nix の説明を参照）
{
  # 各ツールで使うテーマの名前
  ghostty = "iTerm2 Solarized Light"; # Ghostty に入っている本家の16色
  nvim = "solarized-light"; # maxmx03/solarized.nvim（nvim/init.lua の extra_themes。明るい背景）
  bat = "solarized-light"; # Neovim の実際の色の割り当てから作った（bat/solarized-light.tmTheme）
  btop = "TTY"; # btop には入っていないので、ターミナルの16色をそのまま使う
  k9s = null; # k9s には入っていないので、k9s の標準の見た目
  # バーの灰色のブロックを地の色に寄せる割合。Solarized は文字と背景の差を控えめにする考え方で、ふつうの 0.45 だとブロックの上の文字（地の色）が読みにくいので、寄せない（0）。それでもモードのブロックは差 2.4 で少し読みにくい（Solarized の控えめな差のまま）
  barDarken = 0.0;
  # tmux のステータスバーの右端の三角（6色）。なめらかな虹: 明るさと鮮やかさ（OKLCH の L・C）をテーマの赤〜青の6色の平均にそろえ、
  # 色み（H）だけをテーマの赤から青へ等間隔に変えた
  # 虹の終わりは、テーマの青（色み 245°）ではなく、水色（色み 215°）にした（お試し。水色で終わるほうが、なめらかに見えるため）
  rainbow = [
    "#d25c52"
    "#bf7100"
    "#968800"
    "#4f9b3d"
    "#009c86"
    "#0096af"
  ];

  palette = {
    black = "#073642";
    red = "#dc322f";
    green = "#859900";
    yellow = "#b58900";
    blue = "#268bd2";
    magenta = "#d33682";
    cyan = "#2aa198";
    white = "#eee8d5";
    orange = "#cb4b16";
    pink = "#d33682";

    comment = "#93a1a1";

    bg_bar = "#eee8d5";
    bg = "#fdf6e3";
    bg_alt = "#f6efdc";
    bg_band = "#dedbcb";
    border = "#93a1a1";

    fg_bright = "#586e75";
    fg = "#657b83";
    fg_dim = "#8b9a9b";
    fg_muted = "#a8b2ae";

    selection = "#eee8d5";
    search = "#e7d59f";

    diff_add = "#ebe8c1";
    diff_delete = "#f8d9c8";
    diff_change = "#dde6e0";
    diff_text = "#bcd6de";
    diff_add_emph = "#d9da9f";
    diff_delete_emph = "#f3bbad";
  };
}
