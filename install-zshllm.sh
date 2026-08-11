#!/bin/bash

pyins=$(command -v uv || command -v pipx)
[[ $pyins =~ uv$ ]] && pyins="$pyins tool"

for i in llcat streamdown; do
    $pyins install --force $i
done

[[ -d "$HOME/.zsh" ]] || mkdir "$HOME/.zsh"
cp -pur zsh-llm.zsh "$HOME/.zsh"

grep zsh-llm.zsh "$HOME/.zshrc" > /dev/null || echo "source \"\$HOME/.zsh/zsh-llm.zsh\"" >> "$HOME/.zshrc"
echo "source ~/.zshrc"

