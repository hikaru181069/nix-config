# 選べるフォント（font コマンド）。どれも 18.5pt で幅 22px。行の高さが 49px になるよう adjust（px）を足す
# （Ghostty の余白とシェーダーは、1行 49px で計算してある）
# lineRatio: 文字の上端〜下端の高さ（文字の大きさの何倍か）
# arrowRatio: Nerd Font の三角（e0b0）の実際の高さ（文字の大きさの何倍か）。sketchybar の三角の大きさの計算に使う
#   lineRatio より少し大きいフォントがあり、そのまま lineRatio で計算すると三角が帯より少しはみ出す（fontTools で測った）
# adjustWidth: 幅が 22px にならないフォントだけ、幅に足す分（px）。書かなければ 0
# japanese: 日本語を出すフォント（Ghostty の2つ目のフォント）。書かなければ PlemolJP。日本語入りのフォントは、自分の日本語が先に使われる
{
  jetbrains = {
    family = "JetBrainsMono Nerd Font";
    lineRatio = 1.32;
    arrowRatio = 1.332;
    adjust = 0;
    # 日本語は UDEV Gothic の BIZ UDゴシック（JetBrains Mono に合うように調整されている）
    japanese = "UDEV Gothic 35NFLG";
  };
  # IBM Plex Mono に合字を足したもの
  lilex = {
    family = "Lilex Nerd Font";
    lineRatio = 1.3;
    arrowRatio = 1.314;
    adjust = 1;
  };
  maple = {
    family = "Maple Mono NF";
    lineRatio = 1.32;
    arrowRatio = 1.32;
    adjust = 0;
    # 日本語も同じ作り手の Maple Mono CN にする（そろって見える）
    japanese = "Maple Mono NF CN";
  };
  # Vercel のフォント。すっきりした今どきの見た目（合字あり）
  geist = {
    family = "GeistMono Nerd Font";
    lineRatio = 1.3;
    arrowRatio = 1.313;
    adjust = 1;
  };
  # 素直で落ち着いた形（合字あり）。行がとても低いので、行の間が広めに見える
  commit = {
    family = "CommitMono Nerd Font";
    lineRatio = 1.1;
    arrowRatio = 1.111;
    adjust = 8;
  };
  # GitHub の Monaspace の基本の書体 Neon（Nerd Font 版の名前は Monaspice）。幅が 22.9px と少し広い
  monaspace = {
    family = "MonaspiceNe Nerd Font";
    lineRatio = 1.245;
    arrowRatio = 1.257;
    adjust = 3;
  };
  # 合字の種類が多い。幅が 22.8px と少し広い
  fira = {
    family = "FiraCode Nerd Font";
    lineRatio = 1.231;
    arrowRatio = 1.243;
    adjust = 3;
  };
  # 斜体が筆記体のような形（合字あり）。幅が 20.2px と細く、行が高いので、幅を 2px 足して行を 3px 減らす
  victor = {
    family = "VictorMono Nerd Font";
    lineRatio = 1.409;
    arrowRatio = 1.424;
    adjust = -3;
    adjustWidth = 2;
  };
  # ここから日本語入り。英字の幅が 22px になる「35」版（英字:日本語 = 3:5）を使う。行が低いので 6px 足して 49px にする
  # IBM Plex Mono + IBM Plex Sans JP（Lilex と同じ IBM Plex の仲間）
  plemoljp = {
    family = "PlemolJP35 Console NF";
    lineRatio = 1.175;
    arrowRatio = 1.152;
    adjust = 6;
  };
  # JetBrains Mono + BIZ UDゴシック（合字あり）
  udev = {
    family = "UDEV Gothic 35NFLG";
    lineRatio = 1.161;
    arrowRatio = 1.222;
    adjust = 6;
  };
  # Hack + 源柔ゴシック（白源）
  hackgen = {
    family = "HackGen35 Console NF";
    lineRatio = 1.166;
    arrowRatio = 1.175;
    adjust = 6;
  };
}
