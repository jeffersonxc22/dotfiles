function git-use-https --description 'Remove a regra que força SSH e volta ao HTTPS padrão'
    git config --global --unset url."git@github.com:".insteadOf
    echo "♻️  Git resetado: voltando ao padrão original (HTTPS)."
end
