# Docker com todas as GPUs NVIDIA (runtime nvidia). Sem acesso ao socket
# (usuário fora do grupo docker ou grupo ainda não aplicado), sobe com sudo.
# Para manter o contêiner depois (sem --rm), use `docker run` diretamente.
function docker-gpu --description 'docker run --rm com todas as GPUs NVIDIA'
    if test -w /var/run/docker.sock
        command docker run --rm --gpus all $argv
    else
        sudo docker run --rm --gpus all $argv
    end
end
