# Ruri の深い版（ruri-deep）。土台の12段を、段と段の差はそのままで全体を 0.03 暗くした（背景の青さは保たれる、いちばん暗いところ）。14色は ruri と同じ
# Ruri（瑠璃。自作）。Neovim の配色は nvim/lua/ruri.lua（tokyonight.nvim の作りに、ruri の色と catppuccin-mocha の割り当てを入れたもの）
# 方針: 青系・区別がはっきり・深くて鮮やか（宝石のような色）・統一感。組み立て方は catppuccin-mocha、色の質感は solarized-osaka、コードの作りは tokyonight.nvim
# 色の名前（bg・fg など）は、どのテーマでも同じ役割の名前（palette.nix の説明を参照）。当てはめ方は themes/catppuccin-mocha.nix と同じ（右のコメントが catppuccin の段・色の名前）
# 決めた順番と理由は docs/log.md
{
  # 各ツールで使うテーマの名前
  ghostty = null; # Ghostty に入っていないので、下の色を直接使う（home.nix）
  nvim = "ruri-deep"; # 自作（nvim/lua/ruri.lua）
  bat = "ruri-deep"; # Neovim の実際の色の割り当てから作った（bat/ruri-deep.tmTheme）
  btop = "TTY"; # btop には入っていないので、ターミナルの16色をそのまま使う
  k9s = null; # k9s には入っていないので、k9s の標準の見た目
  # tmux のステータスバーの右端の三角（6色）。ruri はほかのテーマの虹（赤〜水色）だとバーの中で浮くので、夜空の色だけのグラデーションにした:
  # 色みは赤紫（335°）から水色（205°）まで等間隔（左が暖かい色、右が水色で終わる向きは、ほかのテーマと同じ）。
  # 明るさと鮮やかさは、ruri の sky・sapphire・blue・lavender・mauve・pink の平均（0.66・0.140）
  rainbow = [
    "#c66fb5"
    "#ac79d4"
    "#8886e6"
    "#5894e7"
    "#00a0d5"
    "#00a6b4"
  ];

  palette = {
    # 色
    black = "#000003"; # crust
    red = "#dc427a";
    green = "#59b754";
    yellow = "#cba95b";
    blue = "#4784eb";
    magenta = "#a66be2"; # mauve
    cyan = "#22b6a5"; # teal
    white = "#769bca"; # subtext1
    orange = "#dc772b"; # peach
    pink = "#ce85bc";

    comment = "#445e87"; # overlay1

    bg_bar = "#00000f"; # バー・浮かぶウィンドウ・選んでいないタブ（mantle。通常の背景より少し暗い）
    bg = "#000119"; # 通常の背景（base）
    bg_alt = "#05112f"; # surface0
    bg_band = "#142445"; # 帯（sketchybar の今のアプリなど）（surface1）
    border = "#22375a"; # 枠線（surface2）

    fg_bright = "#86aee1"; # 明るい文字（text）
    fg = "#769bca"; # 通常の文字（subtext1）
    fg_dim = "#6487b3"; # 暗い文字（ステータスライン。subtext0）
    fg_muted = "#344c70"; # さらに暗い文字（行番号。overlay0）

    selection = "#05112f"; # 選んでいる行の背景（surface0）
    search = "#142445"; # 検索結果などの背景（surface1）

    # 差分の背景。green / red / blue を背景 base に混ぜた色（行全体は 15%、_emph と diff_text は 30%）
    diff_add = "#0d1c22";
    diff_delete = "#210b28";
    diff_change = "#0b1538";
    diff_text = "#152858";
    diff_add_emph = "#1b382b";
    diff_delete_emph = "#421436";
  };
}
