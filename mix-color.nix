# a を b に t だけ寄せた色（"#rrggbb"。小文字で書く）
a: b: t:
let
  digits = "0123456789abcdef";
  digit = c: builtins.head (builtins.filter (i: builtins.substring i 1 digits == c) (builtins.genList (i: i) 16));
  byte = hex: i: digit (builtins.substring i 1 hex) * 16 + digit (builtins.substring (i + 1) 1 hex);
  toHex = n: builtins.substring (builtins.div n 16) 1 digits + builtins.substring (n - builtins.div n 16 * 16) 1 digits;
  ch = i: toHex (builtins.floor (byte a i + (byte b i - byte a i) * t + 0.5));
in
"#" + ch 1 + ch 3 + ch 5
