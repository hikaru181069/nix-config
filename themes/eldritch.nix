# Eldritch。Neovim の eldritch-theme/eldritch.nvim の色（lua/eldritch/colors.lua の default）
# 暗い紫の背景に、緑・桃色・水色のネオン（Outrun Electric に近い）
# 色の名前（bg・fg など）は、どのテーマでも同じ役割の名前（palette.nix の説明を参照）。Eldritch での名前は、それぞれのコメントに書いた
{
  # 各ツールで使うテーマの名前
  ghostty = null; # Ghostty に入っていないので、下の色を直接使う（home.nix）
  nvim = "eldritch"; # eldritch-theme/eldritch.nvim（nvim/init.lua）
  bat = "eldritch"; # Neovim（eldritch.nvim）の実際の色の割り当てから作った（bat/eldritch.tmTheme）
  btop = "TTY"; # btop には入っていないので、ターミナルの16色をそのまま使う
  k9s = null; # k9s には入っていないので、k9s の標準の見た目
  # tmux のステータスバーの右端の三角（6色）。なめらかな虹: 明るさと鮮やかさ（OKLCH の L・C）をテーマの赤〜青の6色の平均にそろえ、
  # 色み（H）だけをテーマの赤から青へ等間隔に変えた
  rainbow = [
    "#ff959a"
    "#ffa557"
    "#d8be3d"
    "#90d474"
    "#1bdcbc"
    "#00d4fa"
  ];

  palette = {
    # 色（ターミナルの16色は、プラグインの terminal_color と同じ）
    black = "#1a1c2c"; # terminal_color_0
    red = "#f16c75"; # red
    green = "#37f499"; # green
    yellow = "#f1fc79"; # yellow
    blue = "#10a1bd"; # dark_cyan（Eldritch に青は無い。ターミナルの青も dark_cyan）
    magenta = "#a48cf2"; # purple
    cyan = "#04d1f9"; # cyan
    white = "#abb4da"; # fg_dark（ターミナルの7番と同じ）
    orange = "#f7c67f"; # orange
    pink = "#f265b5"; # pink

    comment = "#7081d0"; # comment

    bg_bar = "#171928"; # バー・浮かぶウィンドウ・選んでいないタブ（bg_dark）
    bg = "#212337"; # 通常の背景（bg）
    bg_alt = "#25283d"; # 通常と少し違う背景（bg と bg_band の間）
    bg_band = "#292e42"; # sketchybar のアプリ名の帯など（bg_highlight。Neovim のカーソル行）
    border = "#3b4261"; # 枠線（fg_gutter）

    fg_bright = "#ebfafa"; # 明るい文字（fg。Eldritch の文字はもともと明るい）
    fg = "#ebfafa"; # 通常の文字（fg）
    fg_dim = "#abb4da"; # 暗い文字（fg_dark）
    fg_muted = "#414868"; # さらに暗い文字（terminal_black。ターミナルの8番と同じ）

    selection = "#722f55"; # 選んでいる行の背景（magenta3。Neovim の Visual）
    search = "#5f644b"; # 検索結果などの背景（背景に黄を 30% 混ぜた）

    # 差分の背景。ほかのテーマとそろえて、green / red / blue を背景に混ぜた色（行全体は 15%、_emph と diff_text は 30%）
    # 行全体の追加・削除は、Eldritch の Neovim の DiffAdd・DiffDelete とちょうど同じ色になった
    diff_add = "#244246";
    diff_delete = "#402e40";
    diff_change = "#1e364b";
    diff_text = "#1c495f";
    diff_add_emph = "#286254";
    diff_delete_emph = "#5f394a";
  };
}
