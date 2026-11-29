{
  description = "hikarusato の開発環境";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    # 作業中の版（master）。nixpkgs-unstable にまだ来ていない新しいものを、1つだけ先に使うとき用（今は opencode）
    nixpkgs-master.url = "github:NixOS/nixpkgs/master";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, nixpkgs-master, home-manager, nix-darwin, ... }: {
    # 名前は Mac のローカルホスト名と同じにする（darwin-rebuild が自動でこれを選ぶ）
    darwinConfigurations."hikaru-mbp" = nix-darwin.lib.darwinSystem {
      modules = [
        ./darwin.nix
        # opencode だけ master から入れる（ChatGPT 向けの直しが入った 2.4 系を早く使うため）。unstable に来たら消してよい
        {
          nixpkgs.overlays = [
            (final: prev: {
              # Codex の入力欄と送信済みの発言にも、テーマの配色を当てる。どのテーマでも同じ書きかえにして、
              # 色は ~/.codex/themes/nix-config-prompt（Claude Code のテーマと一緒に Neovim の色から作る。「文字の色 背景の色」）から読む。
              # なのでテーマを切りかえても Codex の組み立て直しは起きない（起きるのは Codex の版が変わったときだけ）
              codex = prev.codex.overrideAttrs (old: {
                # ステータスラインを Neovim と同じ見た目にして、いちばん下（tmux のバーのすぐ上）に置く。
                # Ctrl-O の記録の画面でも同じものを出す。Fullscreen でも Ctrl-O で記録の画面を開く（codex/nix_statusline.rs）
                patches = (old.patches or [ ]) ++ [
                  ./codex/nix-statusline.patch
                  # Ctrl-O の記録の画面の見出し（/ T R A N S C R I P T）とふだんの案内の3行を出さない
                  ./codex/nix-transcript-header.patch
                ];
                postPatch = (old.postPatch or "") + ''
                  cp ${./codex/nix_statusline.rs} tui/src/bottom_pane/nix_statusline.rs
                  substituteInPlace tui/src/style.rs \
                    --replace-fail 'pub fn user_message_style() -> Style {' 'pub fn user_message_style() -> Style {
                      if let Some(style) = nix_prompt_style() {
                          return style;
                      }' \
                    --replace-fail 'pub(crate) fn history_prompt_style() -> Style {' 'fn nix_prompt_colors() -> Option<((u8, u8, u8), (u8, u8, u8))> {
                      static COLORS: std::sync::OnceLock<Option<((u8, u8, u8), (u8, u8, u8))>> = std::sync::OnceLock::new();
                      *COLORS.get_or_init(|| {
                          let home = std::env::var_os("HOME")?;
                          let path = std::path::Path::new(&home).join(".codex/themes/nix-config-prompt");
                          let text = std::fs::read_to_string(path).ok()?;
                          let mut parts = text.split_whitespace().map(|hex| {
                              let hex = hex.trim_start_matches("#");
                              if hex.len() != 6 {
                                  return None;
                              }
                              let byte = |i: usize| u8::from_str_radix(hex.get(i..i + 2)?, 16).ok();
                              Some((byte(0)?, byte(2)?, byte(4)?))
                          });
                          Some((parts.next()??, parts.next()??))
                      })
                  }

                  fn nix_prompt_style() -> Option<Style> {
                      let (fg, bg) = nix_prompt_colors()?;
                      match effective_stdout_color_level() {
                          StdoutColorLevel::TrueColor | StdoutColorLevel::Ansi256 => {
                              Some(Style::default().fg(best_color(fg)).bg(best_color(bg)))
                          }
                          StdoutColorLevel::Ansi16 | StdoutColorLevel::Unknown => None,
                      }
                  }

                  pub(crate) fn history_prompt_style() -> Style {
                      if let Some(style) = nix_prompt_style() {
                          return style;
                      }'

                  cp ${./codex/neovim_highlight.rs} tui/src/markdown_render/neovim_highlight.rs
                  cp ${./codex/neovim-highlight.lua} tui/src/markdown_render/neovim-highlight.lua
                  substituteInPlace tui/src/markdown_render.rs \
                    --replace-fail 'mod mermaid;' 'mod mermaid;
                  mod neovim_highlight;' \
                    --replace-fail 'None => highlight_code_to_lines(&code, &lang),' \
                      'None => neovim_highlight::highlight(&code, &lang)
                          .unwrap_or_else(|| highlight_code_to_lines(&code, &lang)),'
                '';
              });

              # master は 2.4.1 なので、本家の最新 2.4.2 に上げて自分で組み立てる
              opencode =
                nixpkgs-master.legacyPackages.${prev.stdenv.hostPlatform.system}.opencode.overrideAttrs
                  (finalAttrs: old: {
                    version = "2.4.2";
                    src = old.src.override {
                      tag = "v${finalAttrs.version}";
                      hash = "sha256-9TZ2myisKUFQGFsydllTiJYgCaUJ7snL2nYYdUVronY=";
                    };
                    node_modules = old.node_modules.overrideAttrs {
                      inherit (finalAttrs) version src;
                      outputHash = "sha256-tjdecBggHjaq2RJeA4VYB6cO2P/Nf8bh4OWZfK3MfSM=";
                    };
                  });
            })
          ];
        }
        # home-manager も nix-darwin の中で一緒に適用する
        home-manager.darwinModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.users.hikarusato = import ./home.nix;
        }
      ];
    };
  };
}
