// ウィンドウの余白の色を直す: 上の余白はすぐ下の行とつなげ、下の余り（行の高さで割り切れない分）は背景色で塗る
// window-padding-color = extend-always は、余りを真上のマスの色で塗るので、tmux のバーが下に伸びて見える
// 画面の px の数（上の余白・行の高さ・マスの幅）は、home.nix の1か所で決めて書きこむ（下の値は書きこまれる前の仮の値）
// 背景の透け具合（1.0 は不透明）。半透明のときは home.nix が書きかえる
const float opacity = 1.0;
// バーの色（palette の bg_bar）。home.nix が書きかえる
const vec3 barColor = vec3(0.0, 0.0, 0.0);
const float topPad = 8.0;
const float cellH = 49.0;
const float cellW = 22.0;

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    fragColor = texture(iChannel0, fragCoord / iResolution.xy);
    float rest = mod(iResolution.y - topPad, cellH);
    if (fragCoord.y > iResolution.y - rest) {
        fragColor = vec4(iBackgroundColor * opacity, opacity);
    }
    // 上の余白は、その列の真下の行の、左右あわせて 9 マス（1 マス cellW）の中でいちばん多い色で塗る
    // Ghostty はマスの背景色で塗るので、そのままだと Neovim のタブの斜めの区切り（背景はタブの色）の上だけ、隙間のように見える。
    // 列ごとに真下の色で塗ると、今のタブページの番号のブロック（灰色は 3 マスだけ）の上だけ飛び出し、
    // 左端の 1 色で塗ると、tmux で左右に分けて左右の色がちがうとき、右側の上が左の色になった。いちばん多い色なら、どちらも起きない
    // （細いもの（4 マス以下）は、まわりの色にのみこまれる。左右の境目の上では、切りかわる位置が 1 マスほどずれることがある）
    // ただし真下がバーの色なら、細くてもそのまま上まで塗る（Neovim の窓の見出しの左の、バーの色の斜めの区切りの上が、すき間に見えた）
    vec4 below = texture(iChannel0, vec2(fragCoord.x, topPad + 0.5) / iResolution.xy);
    if (fragCoord.y < topPad && distance(below.rgb, barColor) < 0.01) {
        fragColor = below;
    } else if (fragCoord.y < topPad) {
        vec3 c[9];
        for (int k = 0; k < 9; k++) {
            // 真ん中（その列）から近い順: 0, -1, +1, -2, +2 …（同じ数なら、近いほうの色を選ぶため）
            float off = float((k + 1) / 2) * ((k % 2 == 1) ? -cellW : cellW);
            float x = clamp(fragCoord.x + off, 0.5, iResolution.x - 0.5);
            c[k] = texture(iChannel0, vec2(x, topPad + 0.5) / iResolution.xy).rgb;
        }
        int best = 0;
        int bestCount = 0;
        for (int a = 0; a < 9; a++) {
            int n = 0;
            for (int b = 0; b < 9; b++) {
                if (distance(c[a], c[b]) < 0.004) n++;
            }
            if (n > bestCount) {
                best = a;
                bestCount = n;
            }
        }
        fragColor = texture(iChannel0, vec2(clamp(fragCoord.x + float((best + 1) / 2) * ((best % 2 == 1) ? -cellW : cellW), 0.5, iResolution.x - 0.5), topPad + 0.5) / iResolution.xy);
    }
}
