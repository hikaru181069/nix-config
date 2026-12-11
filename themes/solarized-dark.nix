# Solarized（本家。Ethan Schoonover）の暗い版。本家の16色（https://ethanschoonover.com/solarized/）
# Neovim は maxmx03/solarized.nvim（本家の16色をそのまま使う。コードの色分けは標準の winter）
# 色の名前（bg・fg など）は、どのテーマでも同じ役割の名前（palette.nix の説明を参照）
{
  # 各ツールで使うテーマの名前
  ghostty = "iTerm2 Solarized Dark"; # Ghostty に入っている本家の16色
  nvim = "solarized-dark"; # maxmx03/solarized.nvim（nvim/init.lua の extra_themes）
  bat = "solarized-dark"; # Neovim の実際の色の割り当てから作った（bat/solarized-dark.tmTheme）
  btop = "TTY"; # btop には入っていないので、ターミナルの16色をそのまま使う
  k9s = null; # k9s には入っていないので、k9s の標準の見た目
  # バーの灰色のブロックを地の色に寄せる割合。Solarized は文字と背景の差を控えめにする考え方で、ふつうの 0.45 だとブロックの上の文字（地の色）が読みにくいので、0.15 にした
  barDarken = 0.15;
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

    comment = "#586e75";

    bg_bar = "#002028"; # バー・浮かぶウィンドウ（背景を黒に 25% 寄せた）
    bg = "#002b36";
    bg_alt = "#073642";
    bg_band = "#1f4751";
    border = "#586e75";

    fg_bright = "#93a1a1";
    fg = "#839496";
    fg_dim = "#627a7e";
    fg_muted = "#466168";

    selection = "#073642";
    search = "#364726";

    diff_add = "#143c2e";
    diff_delete = "#212c35";
    diff_change = "#06394d";
    diff_text = "#0b4865";
    diff_add_emph = "#284c26";
    diff_delete_emph = "#422d34";
  };
}
