# LaserWave のハイコントラスト版（Hi-C）。lettertwo/laserwave.nvim の hi_c（lua/laserwave/flavor.lua。Neovim で読みこんだ実際の色）
# 通常の laserwave より背景が暗く（#27212e → #19151e）、色が鮮やか。コメントも明るい
# ターミナルの色はプラグインのもの（赤はピンク寄り）。ほかの色の決め方は themes/laserwave.nix と同じ
# 色の名前（bg・fg など）は、どのテーマでも同じ役割の名前（palette.nix の説明を参照）
{
  # 各ツールで使うテーマの名前
  ghostty = null; # Ghostty に入っていないので、下の色を直接使う（home.nix）
  nvim = "laserwave-hi-c"; # lettertwo/laserwave.nvim の laserwave-hi_c（nvim/init.lua の extra_themes）
  bat = "laserwave-hi-c"; # Neovim の実際の色の割り当てから作った（bat/laserwave-hi-c.tmTheme）
  btop = "TTY"; # btop には入っていないので、ターミナルの16色をそのまま使う
  k9s = null; # k9s には入っていないので、k9s の標準の見た目
  # tmux のステータスバーの右端の三角（6色）。なめらかな虹: 明るさと鮮やかさ（OKLCH の L・C）をテーマの赤〜青の6色の平均にそろえ、
  # 色み（H）だけをテーマの赤から青へ等間隔に変えた（青がもともと水色寄り（色み 210°）なので、終わりはテーマの青のまま）
  rainbow = [
    "#ffa6d7"
    "#ffafa0"
    "#fcb84d"
    "#bad463"
    "#56e4b0"
    "#01dffa"
  ];

  palette = {
    # 色
    black = "#b4abbe";
    red = "#ff52bf";
    green = "#3feabf";
    yellow = "#ffe261";
    blue = "#1ed3ec";
    magenta = "#d887f5";
    cyan = "#acdfef";
    white = "#ffffff";
    orange = "#ffb85b";
    pink = "#ff52bf";

    comment = "#b4abbe";

    bg_bar = "#131016"; # バー・浮かぶウィンドウ・選んでいないタブ（背景を黒に 25% 寄せた）
    bg = "#19151e"; # 通常の背景
    bg_alt = "#241d2c"; # 通常と少し違う背景（bg と bg_band の間）
    bg_band = "#30253a"; # sketchybar のアプリ名の帯など（Neovim のカーソル行）
    border = "#ff52bf"; # 枠線

    fg_bright = "#ffffff"; # 明るい文字（文字と同じ（もう白））
    fg = "#ffffff"; # 通常の文字
    fg_dim = "#c6c4c7"; # 暗い文字（文字を背景に 25% 寄せた）
    fg_muted = "#958d9e"; # さらに暗い文字（コメントの色を背景に 20% 寄せた）

    selection = "#382a45"; # 選んでいる行の背景（Neovim の Visual）
    search = "#744690"; # 検索結果などの背景（Neovim の Search）

    # 差分の背景。ほかのテーマとそろえて、green / red / blue を背景に混ぜた色（行全体は 15%、_emph と diff_text は 30%）
    diff_add = "#1f3536";
    diff_delete = "#3c1e36";
    diff_change = "#1a313d";
    diff_text = "#1a4e5c";
    diff_add_emph = "#24554e";
    diff_delete_emph = "#5e274e";
  };
}
