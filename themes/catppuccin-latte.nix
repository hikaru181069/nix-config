# Catppuccin Latte（明るいテーマ。明るい場所用）。公式の色（https://catppuccin.com/palette）
# 色の名前（bg・fg など）は、どのテーマでも同じ役割の名前（palette.nix の説明を参照）。当てはめ方は themes/catppuccin-mocha.nix と同じ（右のコメントが Catppuccin での名前）
{
  # 各ツールで使う、最初から入っているテーマの名前
  ghostty = "Catppuccin Latte"; # Ghostty に入っているので、そのまま使う
  nvim = "catppuccin-latte"; # catppuccin/nvim の latte（nvim/init.lua の extra_themes。明るい背景）
  bat = "catppuccin-latte"; # Neovim（catppuccin/nvim）の実際の色の割り当てから作った（bat/catppuccin-latte.tmTheme）
  btop = "TTY"; # btop には入っていないので、ターミナルの16色（Ghostty の Catppuccin Latte）をそのまま使う
  k9s = null; # k9s には入っていないので、k9s の標準の見た目
  # バーの灰色のブロックを地の色に寄せる割合。ふつうの 0.45 だと、明るい地ではブロックの上の文字（地の色）との差が 2.0 しかなく読みにくいので、
  # 0.15 にした（差 3.2〜3.8。暗いテーマと同じくらい）
  barDarken = 0.15;
  # tmux のステータスバーの右端の三角（6色）。なめらかな虹: 明るさと鮮やかさ（OKLCH の L・C）をテーマの赤〜青の6色の平均にそろえ、
  # 色み（H）だけをテーマの赤から青へ等間隔に変えた
  # 虹の終わりは、テーマの青（色み 262°）ではなく、水色（色み 215°）にした（お試し。水色で終わるほうが、なめらかに見えるため）
  rainbow = [
    "#e64f5b"
    "#cc7000"
    "#a18b00"
    "#4da313"
    "#00a288"
    "#009cb6"
  ];

  palette = {
    # 色
    black = "#dce0e8"; # crust
    red = "#d20f39";
    green = "#40a02b";
    yellow = "#df8e1d";
    blue = "#1e66f5";
    magenta = "#8839ef"; # mauve
    cyan = "#179299"; # teal
    white = "#5c5f77"; # subtext1
    orange = "#fe640b"; # peach
    pink = "#ea76cb";

    comment = "#8c8fa1"; # overlay1

    bg_bar = "#e6e9ef"; # バー・浮かぶウィンドウ・選んでいないタブ（mantle。通常の背景より少し暗い）
    bg = "#eff1f5"; # 通常の背景（base）
    bg_alt = "#ccd0da"; # surface0
    bg_band = "#bcc0cc"; # 帯（sketchybar の今のアプリなど）（surface1）
    border = "#acb0be"; # 枠線（surface2）

    fg_bright = "#4c4f69"; # 明るい文字（text。明るいテーマでは、いちばん濃い文字）
    fg = "#5c5f77"; # 通常の文字（subtext1）
    fg_dim = "#6c6f85"; # 暗い文字（ステータスライン。subtext0）
    fg_muted = "#9ca0b0"; # さらに暗い文字（行番号。overlay0）

    selection = "#ccd0da"; # 選んでいる行の背景（surface0）
    search = "#bcc0cc"; # 検索結果などの背景（surface1）

    # 差分の背景。green / red / blue を背景 base に混ぜた色（行全体は 15%、_emph と diff_text は 30%）
    diff_add = "#d5e5d7";
    diff_delete = "#ebcfd9";
    diff_change = "#d0dcf5";
    diff_text = "#b0c7f5";
    diff_add_emph = "#bad9b8";
    diff_delete_emph = "#e6adbd";
  };
}
