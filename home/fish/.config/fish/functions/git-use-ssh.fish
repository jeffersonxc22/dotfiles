function git-use-ssh --description 'Passa a usar SSH em todo clone do GitHub'
    git config --global url."git@github.com:".insteadOf "https://github.com/"
    echo "✅ Git configurado: agora o GitHub usará SSH por padrão!"
end
