#!/usr/bin/env bash
# CinAI Studios · template de IMAGEM
# Baixa o Krea 2 (Comfy-Org) e as LoRAs do curso (rbanzatti/cinai-studios) para /workspace/models.
# Arquivos que já existem são pulados. Acompanhe em /workspace/download.log
set -u
M=/workspace/models
mkdir -p $M/{diffusion_models,text_encoders,vae,checkpoints,clip_vision,upscale_models}
mkdir -p $M/loras/{qualidade,estilo,edicao}

dl() {  # dl <url> <pasta> [nome_do_arquivo]
  local url="$1" dir="$2" name="${3:-}"
  [ -z "$name" ] && name="$(basename "${url%%\?*}")"
  if [ -s "$dir/$name" ] && [ ! -f "$dir/$name.aria2" ]; then
    echo "[ok] $name já existe"; return
  fi
  local auth=()
  if [[ "$url" == *huggingface.co* && -n "${HF_TOKEN:-}" ]]; then
    auth=(--header="Authorization: Bearer $HF_TOKEN")
  fi
  echo "[baixando] $name"
  aria2c -x16 -s16 -k1M --continue=true --console-log-level=warn --summary-interval=30 \
         "${auth[@]}" -d "$dir" -o "$name" "$url" \
    && echo "[ok] $name" || echo "[ERRO] falhou: $name"
}

# --- Krea 2 Turbo (FP8) + text encoder + VAE (Comfy-Org) ---
K2=https://huggingface.co/Comfy-Org/Krea-2/resolve/main
dl "$K2/diffusion_models/krea2_turbo_fp8_scaled.safetensors" $M/diffusion_models
dl "$K2/text_encoders/qwen3vl_4b_fp8_scaled.safetensors"     $M/text_encoders
dl "$K2/vae/qwen_image_vae.safetensors"                      $M/vae

# --- LoRAs do CinAI Studios (huggingface.co/rbanzatti/cinai-studios, pasta imagem/loras) ---
CINAI=https://huggingface.co/rbanzatti/cinai-studios/resolve/main/imagem/loras

# edição
dl "$CINAI/edicao/krea2_identity_edit_v2.safetensors"            $M/loras/edicao
dl "$CINAI/edicao/krea2_general_edit_v2.safetensors"             $M/loras/edicao
# qualidade e realismo
dl "$CINAI/qualidade/krea2_Enhancer.safetensors"                 $M/loras/qualidade
dl "$CINAI/qualidade/krea2_realism_lora.safetensors"             $M/loras/qualidade
dl "$CINAI/qualidade/Verite_realism.safetensors"                 $M/loras/qualidade
dl "$CINAI/qualidade/realism_engine_krea2_v3.1.safetensors"      $M/loras/qualidade
# estilos
dl "$CINAI/estilo/disney3d_v1_000002250.safetensors"             $M/loras/estilo
dl "$CINAI/estilo/blackrose_anime_krea2_v1.safetensors"          $M/loras/estilo
dl "$CINAI/estilo/horror-and-creepy-atmosphere-epoch-09.safetensors" $M/loras/estilo
dl "$CINAI/estilo/krea2_retroanime.safetensors"                  $M/loras/estilo
dl "$CINAI/estilo/krea2_softwatercolor.safetensors"              $M/loras/estilo
dl "$CINAI/estilo/krea2_kidsdrawing.safetensors"                 $M/loras/estilo

# --- LoRAs extras do aluno: EXTRA_LORAS="url1 url2 ..." (Hugging Face ou Civitai) ---
# Civitai: o nome real do arquivo vem do servidor; um marcador evita baixar de novo.
mkdir -p $M/loras/.baixados
for u in ${EXTRA_LORAS:-}; do
  if [[ "$u" == *civitai.* ]]; then
    mark="$M/loras/.baixados/$(echo -n "$u" | md5sum | cut -c1-16)"
    [ -f "$mark" ] && { echo "[ok] LoRA Civitai já baixada: $u"; continue; }
    url="$u"
    if [ -n "${CIVITAI_TOKEN:-}" ]; then
      [[ "$url" == *\?* ]] && url="$url&token=$CIVITAI_TOKEN" || url="$url?token=$CIVITAI_TOKEN"
    fi
    echo "[baixando] LoRA Civitai: $u"
    aria2c -x16 -s16 -k1M --console-log-level=warn --content-disposition-default-utf8=true \
           --auto-file-renaming=false --allow-overwrite=true -d $M/loras "$url" \
      && touch "$mark" && echo "[ok] $u" || echo "[ERRO] falhou: $u (a LoRA pode exigir CIVITAI_TOKEN)"
  else
    dl "$u" $M/loras
  fi
done

echo "=== DOWNLOADS FINALIZADOS === (no ComfyUI, aperte R para atualizar a lista de modelos)"
