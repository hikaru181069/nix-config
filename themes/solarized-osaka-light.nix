# Solarized Osaka の明るい版（明るい場所用）。craftzdog/solarized-osaka.nvim の light（Neovim で読みこんだ実際の色）
# 背景はクリーム色（#fdf5e2）で、latte の白よりまぶしさが少ない
# 色の名前（bg・fg など）は、どのテーマでも同じ役割の名前（palette.nix の説明を参照）
{
  # 各ツールで使うテーマの名前
  ghostty = null; # Ghostty に入っていないので、下の色を直接使う（home.nix）
  nvim = "solarized-osaka-light"; # craftzdog/solarized-osaka.nvim の solarized-osaka-light（nvim/init.lua の extra_themes。明るい背景）
  bat = "solarized-osaka-light"; # Neovim の実際の色の割り当てから作った（bat/solarized-osaka-light.tmTheme）
  btop = "TTY"; # btop には入っていないので、ターミナルの16色をそのまま使う
  k9s = null; # k9s には入っていないので、k9s の標準の見た目
  # バーの灰色のブロックを地の色に寄せる割合。Solarized は文字と背景の差を控えめにする考え方で、ふつうの 0.45 だとブロックの上の文字（地の色）が読みにくいので、寄せない（0）。それでもモードのブロックは差 2.4 で少し読みにくい（Solarized の控えめな差のまま）
  barDarken = 0.0;
  # tmux のステータスバーの右端の三角（6色）。なめらかな虹: 明るさと鮮やかさ（OKLCH の L・C）をテーマの赤〜青の6色の平均にそろえ、
  # 色み（H）だけをテーマの赤から青へ等間隔に変えた
  # 虹の終わりは、テーマの青（色み 245°）ではなく、水色（色み 215°）にした（お試し。水色で終わるほうが、なめらかに見えるため）
  rainbow = [
    "#d15b51"
    "#be7100"
    "#958800"
    "#4f9b3c"
    "#009c85"
    "#0096ae"
  ];

  palette = {
    black = "#002c38";
    red = "#db302d";
    green = "#849900";
    yellow = "#b28500";
    blue = "#268bd3";
    magenta = "#d23681";
    cyan = "#29a298";
    white = "#ede7d3";
    orange = "#c94c16";
    pink = "#d23681";

    comment = "#9fabad"; # Neovim のコメント（#adb7b7）はバーでは薄すぎるので、1段濃い base0

    bg_bar = "#ede7d3";
    bg = "#fdf5e2";
    bg_alt = "#f5eeda";
    bg_band = "#dcdac9";
    border = "#adb8b8";

    fg_bright = "#586e74";
    fg = "#637981";
    fg_dim = "#8a9899";
    fg_muted = "#b2bab8";

    selection = "#ede7d3";
    search = "#e6d39e";

    diff_add = "#ebe7c0";
    diff_delete = "#f8d7c7";
    diff_change = "#dde5e0";
    diff_text = "#bcd5dd";
    diff_add_emph = "#d9d99e";
    diff_delete_emph = "#f3baac";
  };
}
