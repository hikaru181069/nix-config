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
