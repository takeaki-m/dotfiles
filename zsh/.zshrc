### split zsh
ZSHHOME="${HOME}/.zsh.d"

if [ -d $ZSHHOME -a -r $ZSHHOME -a \
     -x $ZSHHOME ]; then

    # Source the .profile.zsh file first
    profile_zsh="$ZSHHOME/profile.zsh"
    if [ -f "$profile_zsh" -o -h "$profile_zsh" ] && [ -r "$profile_zsh" ]; then
        . "$profile_zsh"
    fi

    # Source the remaining zsh files
    for i in $ZSHHOME/*; do
        if [ "$i" != "$profile_zsh" ]; then
          [[ ${i##*/} = *.zsh ]] && [ \( -f $i -o -h $i \) -a -r $i ]  && . $i
        fi
    done
fi

# libpqは利用しないので、コメントアウト
# export PATH="/opt/homebrew/opt/libpq/bin:$PATH"
# homebrewでinstallしたgitを利用する
if [[ -f /opt/homebrew/opt/git ]] then
  export PATH="/opt/homebrew/opt/git:$PATH"
fi

# native path of claude code installed at .local/bin
export PATH="$HOME/.local/bin:$PATH"

test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh"


[[ "$TERM_PROGRAM" == "kiro" ]] && . "$(kiro --locate-shell-integration-path zsh)"
# The following lines have been added by Docker Desktop to enable Docker CLI completions.
# ユーザー名の異なる環境でも動くよう、Docker Desktop が書いた絶対パスを $HOME に置き換えている
fpath=($HOME/.docker/completions $fpath)
autoload -Uz compinit
if [[ -O /opt/homebrew ]]; then
  compinit
else
  compinit -i
fi
# End of Docker CLI completions

# Added by Antigravity
# ユーザー名の異なる環境でも動くよう、インストーラが書いた絶対パスを $HOME に置き換えている
export PATH="$HOME/.antigravity/antigravity/bin:$PATH"

# volta
export VOLTA_HOME=$HOME/.volta
export PATH="$VOLTA_HOME/bin:$PATH"

# pnpm completion
source <(pnpm completion zsh)
#THIS MUST BE AT THE END OF THE FILE FOR SDKMAN TO WORK!!!
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"
