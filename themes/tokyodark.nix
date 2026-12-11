# Tokyo Dark。Neovim の tiagovla/tokyodark.nvim の色（lua/tokyodark/palette.lua）
# tokyonight をもっと暗くして、色を強くしたもの
# 色の名前（bg・fg など）は、どのテーマでも同じ役割の名前（palette.nix の説明を参照）。Tokyo Dark での名前は、それぞれのコメントに書いた
{
  # 各ツールで使うテーマの名前
  ghostty = null; # Ghostty に入っていないので、下の色を直接使う（home.nix）
  nvim = "tokyodark"; # tiagovla/tokyodark.nvim（nvim/init.lua）
  bat = "tokyodark"; # Neovim（tokyodark.nvim）の実際の色の割り当てから作った（bat/tokyodark.tmTheme）
  btop = "TTY"; # btop には入っていないので、ターミナルの16色をそのまま使う
  k9s = null; # k9s には入っていないので、k9s の標準の見た目
  # tmux のステータスバーの右端の三角（6色）。なめらかな虹: 明るさと鮮やかさ（OKLCH の L・C）をテーマの赤〜青の6色の平均にそろえ、
  # 色み（H）だけをテーマの赤から青へ等間隔に変えた
  # 虹の終わりは、テーマの青（色み 264°）ではなく、水色（色み 215°）にした（お試し。水色で終わるほうが、なめらかに見えるため）
  rainbow = [
    "#ea8192"
    "#e58c54"
    "#c2a234"
    "#84b75f"
    "#27bf9f"
    "#00b9d7"
  ];

  palette = {
    # 色（ターミナルの16色は、プラグインの terminal_color と同じ）
    black = "#06080a"; # black
    red = "#ee6d85"; # red
    green = "#95c561"; # green
    yellow = "#d7a65f"; # yellow
    blue = "#7199ee"; # blue
    magenta = "#a485dd"; # purple
    cyan = "#38a89d"; # cyan
    white = "#a0a8cd"; # fg（ターミナルの7番と同じ）
    orange = "#f6955b"; # orange
    pink = "#fe6d85"; # bg_red（Tokyo Dark に桃色は無いので、いちばん近い明るい赤）

    # Neovim のコメント（grey #4a5057）はバーでは暗すぎるので、文字の色を背景に 45% 寄せた色にした
    comment = "#60657e";

    bg_bar = "#06080a"; # バー・浮かぶウィンドウ・選んでいないタブ（black。Tokyo Dark に背景より暗い色はこれだけ）
    bg = "#11121d"; # 通常の背景（bg0）
    bg_alt = "#161624"; # 通常と少し違う背景（bg と bg_band の間）
    bg_band = "#1a1b2a"; # sketchybar のアプリ名の帯など（bg1。Neovim のカーソル行）
    border = "#353945"; # 枠線（bg3）

    fg_bright = "#c6cbe1"; # 明るい文字（Tokyo Dark に無いので、文字の色を白に 40% 寄せた）
    fg = "#a0a8cd"; # 通常の文字（fg）
    fg_dim = "#7c83a1"; # 暗い文字（文字を背景に 25% 寄せた）
    fg_muted = "#4a5057"; # さらに暗い文字（grey。Neovim の行番号・コメント）

    selection = "#212234"; # 選んでいる行の背景（bg2。Neovim の Visual）
    search = "#4c3e31"; # 検索結果などの背景（背景に黄を 30% 混ぜた）

    # 差分の背景。ほかのテーマとそろえて、green / red / blue を背景に混ぜた色（行全体は 15%、_emph と diff_text は 30%）
    diff_add = "#252d27";
    diff_delete = "#32202d";
    diff_change = "#1f263c";
    diff_text = "#2e3a5c";
    diff_add_emph = "#394831";
    diff_delete_emph = "#532d3c";
  };
}
