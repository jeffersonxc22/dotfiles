# Podman com todas as GPUs NVIDIA via CDI. label=disable só faz diferença onde
# há SELinux (Fedora); em outras distros é inofensivo.
# Para manter o contêiner depois (sem --rm), use `podman run` diretamente.
function podman-gpu --description 'podman run --rm com todas as GPUs NVIDIA (CDI)'
    command podman run --rm --device nvidia.com/gpu=all \
        --security-opt=label=disable $argv
end
