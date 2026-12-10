# 🎬 CinAI Studios · Template de IMAGEM

ComfyUI + **Krea 2 Turbo** + edição (**Identity Edit V2** e **General Edit V2**) para RunPod.
Cria os personagens, os cenários e as **imagens de início e de fim** de cada cena do filme.

## O que vem pronto
- 9 workflows no menu **Workflows** do ComfyUI (de `00_COMECE_AQUI` a `08_PRONTO_levar_para_o_video`)
- Download automático no primeiro boot:
  - Krea 2 Turbo, text encoder e VAE (Comfy-Org)
  - 12 LoRAs do curso (huggingface.co/rbanzatti/cinai-studios → `imagem/loras/`)
- JupyterLab para baixar as imagens

## Configurar o template no RunPod
| Campo | Valor |
|---|---|
| Container image | `rafaelbanzatti/cinai-imagem:latest` |
| Container disk | 30 GB |
| Volume disk | **60 GB** em `/workspace` (no deploy: Persistent storage → Volume disk) |
| HTTP ports | `8188` (ComfyUI), `8888` (Jupyter) |
| TCP ports | `22` (SSH, opcional) |

**Variáveis de ambiente**
| Nome | Para que serve |
|---|---|
| `JUPYTER_PASSWORD` | senha do Jupyter |
| `EXTRA_LORAS` | opcional: links de LoRAs extras, separados por espaço |
| `CIVITAI_TOKEN` | opcional: só se usar LoRAs do Civitai em `EXTRA_LORAS` |
| `COMFY_ARGS` | opcional (padrão `--enable-cors-header`) |

GPU recomendada: RTX 4090 / 5090 (24–32 GB). O download leva poucos minutos; acompanhe em `/workspace/download.log` até aparecer `=== DOWNLOADS FINALIZADOS ===`.

## Build da imagem (GitHub Actions)
1. Suba este repositório no GitHub (a pasta `.github` precisa ir junto).
2. Em *Settings → Secrets and variables → Actions*, crie `DOCKERHUB_USERNAME` e `DOCKERHUB_TOKEN`.
3. Cada push na `main` gera `rafaelbanzatti/cinai-imagem:latest`.

## Licenças
Krea 2 e as LoRAs seguem a **Krea 2 Community License** e as licenças de cada autor (créditos em huggingface.co/rbanzatti/cinai-studios).
