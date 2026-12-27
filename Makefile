lint:
	shellcheck completion.bash
	shellcheck n
	checkbashisms n

install:
	install -Dm755 n $$HOME/.local/bin/n
	install -Dm644 completion.bash \
		$${XDG_DATA_HOME:-$$HOME/.local/share}/bash-completion/completions/n
	if ! command -V n! >/dev/null 2>&1; then ln -s n $$HOME/.local/bin/n!; fi
