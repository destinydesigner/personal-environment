{ ... }:


{
	programs.zsh = {
		enable = true;
		enableCompletion = true;
		autosuggestion.enable = true;
		syntaxHighlighting.enable = true;
		oh-my-zsh.enable = false;

		initContent = ''
			typeset -U path
			path=("$HOME/.nix-profile/bin" $path)
			'';

		shellAliases = {
			ls = "ls -G";
			ll = "ls -lGh";
			l = "ls -lGh";
			la = "ls -aG";
		};
	};

	programs.starship = {
		enable = true;
		enableZshIntegration = true;
		presets = [
			"pastel-powerline"
		];
	};
	programs.atuin = {
		enable = true;
		enableZshIntegration = true;

		settings = {
			auto_sync = false;
		};
	};
	programs.zoxide = {
		enable = true;
		enableZshIntegration = true;
	};
}
