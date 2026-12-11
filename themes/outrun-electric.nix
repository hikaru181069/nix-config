# Outrun Electric（自作。Night より背景が暗い種類。sora と同じく、バーを真っ黒にして、背景を少し暗くした）。VS Code のテーマ「Outrun Electric Meets Synthwave」（edevars/outrun-meets-synthwave）の色を参考にした
# Neovim の配色は nvim/lua/outrun.lua（outrun-electric）、bat は bat/outrun-electric.tmTheme（どちらも自作）
# 元のテーマには本当の緑が無い（ターミナルの緑も青系 #62a9cf）ので、緑の役には git の追加行の色（#a7da1e）を当てた。
# 赤の役は、ターミナルの赤（ピンク #ff2e97）ではなく、差分の削除の赤（#e61f44）。ピンクは pink に入れた
# 色の名前（bg・fg など）は、どのテーマでも同じ役割の名前（palette.nix の説明を参照）
{
  # 各ツールで使うテーマの名前
  ghostty = null; # Ghostty に入っていないので、下の色を直接使う（home.nix）
  nvim = "outrun-electric"; # 自作（nvim/lua/outrun.lua）
  bat = "outrun-electric"; # 自作（bat/outrun-electric.tmTheme。VS Code の色分けの決まりをそのまま当てはめた）
  btop = "TTY"; # btop には入っていないので、ターミナルの16色をそのまま使う
  k9s = null; # k9s には入っていないので、k9s の標準の見た目
  # tmux のステータスバーの右端の三角（6色）。なめらかな虹: 明るさと鮮やかさ（OKLCH の L・C）をテーマの赤〜青の6色の平均にそろえ、
  # 色み（H）だけをテーマの赤から青へ等間隔に変えた
  # 虹の終わりは、テーマの青（色み 231°）ではなく、水色（色み 215°）にした（お試し。水色で終わるほうが、なめらかに見えるため）
  rainbow = [
    "#ff9698"
    "#ff9e49"
    "#d4b816"
    "#86cf65"
    "#00d6b5"
    "#00ceef"
  ];

  palette = {
    # 色（VS Code の色の名前）
    black = "#283034"; # terminal.ansiBlack
    red = "#e61f44"; # markup.deleted（差分の削除）
    green = "#a7da1e"; # markup.inserted.git_gutter（git の追加行）
    yellow = "#ffd400"; # constant.numeric・terminal.ansiYellow
    blue = "#42c6ff"; # storage・terminal.ansiBlue
    magenta = "#ff2afc"; # keyword・terminal.ansiMagenta
    cyan = "#a3d6e0"; # support.constant（青と見分けるため、明るい水色）
    white = "#d9e0e9"; # terminal.ansiWhite
    orange = "#ff9b50"; # entity.name.function
    pink = "#ff2e97"; # editorCursor・terminal.ansiRed

    comment = "#546a90"; # comment

    bg_bar = "#000000"; # バー・選んでいないタブ（真っ黒。MacBook のノッチと境目がなくなる。sora と同じ。前は sideBar.background の #090819）
    bg = "#07051a"; # 通常の背景（editor.background の #0c0a20 を、色みはそのままで少し暗くした（OKLCH の明るさ 0.85 倍。sora と同じ））
    bg_alt = "#0f0e22"; # 通常と少し違う背景（bg と bg_band の間）
    bg_band = "#171629"; # sketchybar のアプリ名の帯など（カーソル行。背景に文字の色を 7% 混ぜた）
    border = "#763b8c"; # 枠線（input.border）

    fg_bright = "#ffffff"; # 明るい文字
    fg = "#f2f3f7"; # 通常の文字（editor.foreground）
    fg_dim = "#b8b9c1"; # 暗い文字（文字を背景に 25% 寄せた）
    fg_muted = "#484f7d"; # さらに暗い文字（editorLineNumber.foreground）

    selection = "#484f7d"; # 選んでいる行の背景（editor.selectionBackground）
    search = "#514312"; # 検索結果などの背景（背景に黄を 30% 混ぜた）

    # 差分の背景。ほかのテーマとそろえて、green / red / blue を背景に混ぜた色（行全体は 15%、_emph と diff_text は 30%）
    diff_add = "#1f251b";
    diff_delete = "#280920";
    diff_change = "#10223c";
    diff_text = "#193f5f";
    diff_add_emph = "#37451b";
    diff_delete_emph = "#4a0d27";
  };
}
