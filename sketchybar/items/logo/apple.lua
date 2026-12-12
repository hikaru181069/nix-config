-- Padding item required because of bracket
local pad = SBAR.add("item", { width = 5 })

local apple = SBAR.add("item", {
  icon = {
    font = { size = 22.0 },
    string = ICONS.apple,
    color = COLORS.subtext0,
    padding_right = 8,
    padding_left = 8,
  },
  label = { drawing = false },
  padding_left = 1,
  padding_right = 1,
  click_script = "sketchybar-menus -s 0",
})

-- 矢印の見た目: りんごは、テーマのメインの背景（bg。ターミナルやエディタの背景と同じ色）の上に置く（ユーザーの希望）。
-- 右の区切りで、その色からバーの色（bg_bar）へ切りかわる（斜めなら ◣、三角なら ▶ の形が見える）
if BAR_STYLE == "arrows" then
  local PL = require("helpers.powerline")
  apple:set({
    padding_left = 0,
    padding_right = 0,
    -- りんごは赤い果物なので、テーマの赤（ユーザーの希望）
    icon = { font = { size = 18.0 }, color = COLORS.red, padding_left = 16, padding_right = 4 },
    -- バーの上から下まで（38pt）、左端まで広げる（帯の高さ 25pt だと、上・下・左にバーの色のふちが見えた）
    background = { drawing = true, color = COLORS.base, height = 38, corner_radius = 0, border_width = 0 },
  })
  pad:set({
    padding_left = 0,
    padding_right = 0,
    background = { drawing = true, color = COLORS.base, height = 38, corner_radius = 0, border_width = 0 },
  })
  -- 右の区切りも、バーの高さいっぱいの画像（home.nix がテーマの bg の色で作る。傾きはほかの区切りと同じ。幅 13 × 38 / 25 ≒ 20）
  local arrow = PL.arrow(PL.R, COLORS.base, COLORS.bg_bar)
  arrow.width = 20
  arrow.icon.drawing = false
  arrow.background.height = 38
  arrow.background.image = { drawing = true, string = os.getenv("HOME") .. "/.config-nix/sketchybar/apple_arrow.png", scale = 0.5, corner_radius = 0, border_width = 0 }
  SBAR.add("item", "apple.arrow", arrow)
end
