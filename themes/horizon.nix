# Horizon。lunarvim/horizon.nvim の色（足りない色は Ghostty の Horizon から）
# 暗い背景に、ピンクや赤が目立つ暖かい色のテーマ
# 色の名前（bg・fg など）は、どのテーマでも同じ役割の名前（palette.nix の説明を参照）
{
  # 各ツールで使うテーマの名前
  ghostty = "Horizon"; # Ghostty に入っている
  ghosttyOverride = {
    background = "#1d1f27"; # Ghostty の Horizon は #1c1e26。Neovim（horizon.nvim）の背景に合わせた
  };
  nvim = "horizon"; # lunarvim/horizon.nvim（nvim/init.lua）
  bat = "horizon"; # Neovim（lunarvim/horizon.nvim）の実際の色の割り当てから作った（bat/horizon.tmTheme）
  btop = "TTY"; # btop には入っていないので、ターミナルの16色をそのまま使う
  k9s = null; # k9s には入っていないので、k9s の標準の見た目
  # tmux のステータスバーの右端の三角（6色）。なめらかな虹: 明るさと鮮やかさ（OKLCH の L・C）をテーマの赤〜青の6色の平均にそろえ、
  # 色み（H）だけをテーマの赤から青へ等間隔に変えた
  rainbow = [
    "#f2889a"
    "#ee935c"
    "#caaa3c"
    "#8bbe66"
    "#32c7a7"
    "#13c1e1"
  ];

  palette = {
    # 色
    black = "#16161c";
    red = "#e95678";
    green = "#27d796";
    yellow = "#fac29a";
    blue = "#26bbd9"; # Ghostty の Horizon の青（プラグインには青が無い）
    magenta = "#b877db";
    cyan = "#25b2bc";
    white = "#c8ccd4";
    orange = "#f09383";
    pink = "#ee64ac"; # Ghostty の Horizon の桃色

    comment = "#6c6f93"; # Horizon の目立たない色（accent）。Neovim のコメント（#4b4c53）はバーでは暗すぎるので、こちらにした

    bg_bar = "#16161c"; # バー・浮かぶウィンドウ・選んでいないタブ（プラグインの dark）
    bg = "#1d1f27"; # 通常の背景
    bg_alt = "#21252e"; # 通常と少し違う背景（Neovim の CursorLine）
    bg_band = "#2e303e"; # sketchybar のアプリ名の帯など（プラグインの reference）
    border = "#4b4c53"; # 枠線

    fg_bright = "#d5d8da"; # 明るい文字（Ghostty の Horizon の文字の色）
    fg = "#c8ccd4"; # 通常の文字（プラグインの light_gray。Neovim の本文の #8b8d8f はバーでは暗すぎる）
    fg_dim = "#8b8d8f"; # 暗い文字（Neovim の本文の色）
    fg_muted = "#4b4c53"; # さらに暗い文字（comment より暗く）

    selection = "#214a63"; # 選んでいる行の背景（Neovim の Visual）
    search = "#083c5a"; # 検索結果などの背景

    # 差分の背景。ほかのテーマとそろえて、green / red / blue を背景に混ぜた色（行全体は 15%、_emph と diff_text は 30%）
    diff_add = "#1e3b38";
    diff_delete = "#3c2733";
    diff_change = "#1e3642";
    diff_text = "#204e5c";
    diff_add_emph = "#205648";
    diff_delete_emph = "#5a303f";
  };
}
