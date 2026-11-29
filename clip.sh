#!/usr/bin/env bash
# ==============================================================================
# AutoClip Interactive CLI Launcher (clip.sh)
# Menjalankan pemotongan video AI lokal menggunakan Ollama & AutoClip Pipeline
# ==============================================================================

set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

# Warna Terminal
C_RESET='\033[0m'
C_BOLD='\033[1m'
C_CYAN='\033[0;36m'
C_GREEN='\033[0;32m'
C_YELLOW='\033[1;33m'
C_BLUE='\033[0;34m'
C_RED='\033[0;31m'

# Pastikan virtualenv Python tersedia
PYTHON_BIN="$ROOT/.venv/bin/python"
if [[ ! -x "$PYTHON_BIN" ]]; then
    if [[ -x "$ROOT/venv/bin/python" ]]; then
        PYTHON_BIN="$ROOT/venv/bin/python"
    else
        PYTHON_BIN="python3"
    fi
fi

# Pastikan folder samples ada
mkdir -p "$ROOT/samples" "$ROOT/data"

clear_screen() {
    if [[ -t 1 ]]; then
        clear 2>/dev/null || true
    fi
}

show_banner() {
    echo -e "${C_CYAN}${C_BOLD}"
    echo "=================================================================="
    echo "            🎬  AUTOCLIP LOCAL AI PIPELINE LAUNCHER              "
    echo "               Powered by Ollama & Local Models                  "
    echo "=================================================================="
    echo -e "${C_RESET}"
}

show_instructions() {
    echo -e "${C_BOLD}📌 PANDUAN PENYIMPANAN MATERI MENTAH:${C_RESET}"
    echo -e "   Taruh file video mentah Anda ke dalam folder:"
    echo -e "   ${C_GREEN}${ROOT}/samples/<nama_folder>/${C_RESET}"
    echo ""
    echo -e "   ${C_YELLOW}Struktur yang direkomendasikan:${C_RESET}"
    echo -e "   📁 samples/"
    echo -e "      └── 📁 podcast-1/"
    echo -e "          ├── 🎥 video.mp4     (Format: .mp4, .mov, .mkv)"
    echo -e "          └── 📄 video.srt     (File subtitle / transkrip jika ada)"
    echo ""
    echo -e "   ${C_BLUE}Catatan:${C_RESET} Jika ada file .srt dengan nama sama di folder yang sama,"
    echo -e "   AutoClip akan mendeteksinya secara otomatis."
    echo "=================================================================="
    echo ""
}

# Mode argumen langsung (non-interaktif): ./clip.sh <path_video> [path_srt]
if [[ $# -ge 1 && "$1" != "--help" && "$1" != "-h" ]]; then
    show_banner
    VIDEO_FILE="$1"
    SRT_FILE="${2:-}"

    # Jika SRT tidak diberikan, cek apakah ada file .srt dengan nama sama
    if [[ -z "$SRT_FILE" ]]; then
        AUTO_SRT="${VIDEO_FILE%.*}.srt"
        if [[ -f "$AUTO_SRT" ]]; then
            SRT_FILE="$AUTO_SRT"
        fi
    fi

    echo -e "${C_GREEN}▶ Menjalankan pemrosesan AutoClip langsung:${C_RESET}"
    echo -e "  Video   : ${C_BOLD}$VIDEO_FILE${C_RESET}"
    if [[ -n "$SRT_FILE" && -f "$SRT_FILE" ]]; then
        echo -e "  Subtitle: ${C_BOLD}$SRT_FILE${C_RESET}"
        exec "$PYTHON_BIN" backend/cli.py --data-dir ./data run "$VIDEO_FILE" --srt "$SRT_FILE" --provider ollama --model qwen2.5-coder:7b
    else
        echo -e "  Subtitle: ${C_YELLOW}(Tidak ada / akan otomatis dianalisis)${C_RESET}"
        exec "$PYTHON_BIN" backend/cli.py --data-dir ./data run "$VIDEO_FILE" --provider ollama --model qwen2.5-coder:7b
    fi
    exit 0
fi

# Mode Interaktif CLI UI
clear_screen
show_banner
show_instructions

echo -e "${C_BOLD}🔍 Memindai video yang tersedia di folder samples/...${C_RESET}"

# Kumpulkan file video
VIDEOS=()
while IFS= read -r file; do
    [[ -n "$file" ]] && VIDEOS+=("$file")
done < <(find "$ROOT/samples" -type f \( -name "*.mp4" -o -name "*.mov" -o -name "*.mkv" -o -name "*.webm" \) 2>/dev/null | sort || true)

# Tambahkan contoh bawaan jika ada
EXAMPLE_VIDEO="$ROOT/backend/assets/example/source.mp4"
HAS_EXAMPLE=false
if [[ -f "$EXAMPLE_VIDEO" ]]; then
    HAS_EXAMPLE=true
fi

echo ""
echo -e "${C_BOLD}Pilih video yang ingin di-clipping:${C_RESET}"
INDEX=1

for v in "${VIDEOS[@]}"; do
    REL_PATH="${v#$ROOT/}"
    echo -e "  ${C_CYAN}[$INDEX]${C_RESET} $REL_PATH"
    ((INDEX++))
done

EXAMPLE_INDEX=0
if [[ "$HAS_EXAMPLE" == true ]]; then
    EXAMPLE_INDEX=$INDEX
    echo -e "  ${C_GREEN}[$EXAMPLE_INDEX]${C_RESET} backend/assets/example/source.mp4 (Contoh Bawaan AutoClip)"
    ((INDEX++))
fi

MANUAL_INDEX=$INDEX
echo -e "  ${C_YELLOW}[$MANUAL_INDEX]${C_RESET} Masukkan path file secara manual"
((INDEX++))

EXIT_INDEX=$INDEX
echo -e "  ${C_RED}[$EXIT_INDEX]${C_RESET} Keluar"
echo ""

read -rp "Masukkan pilihan nomor [1-$EXIT_INDEX]: " USER_CHOICE

CHOSEN_VIDEO=""
CHOSEN_SRT=""

if [[ "$USER_CHOICE" =~ ^[0-9]+$ ]]; then
    if (( USER_CHOICE >= 1 && USER_CHOICE <= ${#VIDEOS[@]} )); then
        CHOSEN_VIDEO="${VIDEOS[$((USER_CHOICE-1))]}"
    elif [[ "$HAS_EXAMPLE" == true && "$USER_CHOICE" -eq "$EXAMPLE_INDEX" ]]; then
        CHOSEN_VIDEO="$EXAMPLE_VIDEO"
        CHOSEN_SRT="$ROOT/backend/assets/example/source.srt"
    elif [[ "$USER_CHOICE" -eq "$MANUAL_INDEX" ]]; then
        echo ""
        read -rp "Ketik path file video (.mp4/.mov): " MANUAL_PATH
        if [[ -f "$MANUAL_PATH" ]]; then
            CHOSEN_VIDEO="$MANUAL_PATH"
        elif [[ -f "$ROOT/$MANUAL_PATH" ]]; then
            CHOSEN_VIDEO="$ROOT/$MANUAL_PATH"
        else
            echo -e "${C_RED}❌ File tidak ditemukan: $MANUAL_PATH${C_RESET}"
            exit 1
        fi
    elif [[ "$USER_CHOICE" -eq "$EXIT_INDEX" ]]; then
        echo "Keluar."
        exit 0
    else
        echo -e "${C_RED}Pilihan tidak valid.${C_RESET}"
        exit 1
    fi
else
    echo -e "${C_RED}Input harus berupa angka.${C_RESET}"
    exit 1
fi

# Cek subtitle jika belum diset
if [[ -z "$CHOSEN_SRT" ]]; then
    AUTO_SRT="${CHOSEN_VIDEO%.*}.srt"
    if [[ -f "$AUTO_SRT" ]]; then
        CHOSEN_SRT="$AUTO_SRT"
        echo -e "${C_GREEN}✓ Subtitle otomatis terdeteksi: ${CHOSEN_SRT#$ROOT/}${C_RESET}"
    else
        DIR_NAME="$(dirname "$CHOSEN_VIDEO")"
        SRT_IN_DIR=$(find "$DIR_NAME" -maxdepth 1 -name "*.srt" | head -n 1 || true)
        if [[ -n "$SRT_IN_DIR" && -f "$SRT_IN_DIR" ]]; then
            CHOSEN_SRT="$SRT_IN_DIR"
            echo -e "${C_GREEN}✓ Subtitle ditemukan di folder: ${CHOSEN_SRT#$ROOT/}${C_RESET}"
        fi
    fi
fi

echo ""
echo -e "${C_BOLD}Pilihan Model Ollama:${C_RESET}"
echo -e "  [1] qwen2.5-coder:7b (Model lokal yang sudah terpasang)"
echo -e "  [2] qwen2.5:7b (Rekomendasi AutoClip)"
echo -e "  [3] Ketik model lain"
read -rp "Pilih model [Default: 1]: " MODEL_CHOICE
MODEL_NAME="qwen2.5-coder:7b"
if [[ "$MODEL_CHOICE" == "2" ]]; then
    MODEL_NAME="qwen2.5:7b"
elif [[ "$MODEL_CHOICE" == "3" ]]; then
    read -rp "Ketik nama model Ollama: " MODEL_NAME
fi

echo ""
echo -e "${C_CYAN}==================================================================${C_RESET}"
echo -e "${C_GREEN}🚀 MEMULAI PIPELINE AUTOCLIP...${C_RESET}"
echo -e "   Video : ${C_BOLD}${CHOSEN_VIDEO#$ROOT/}${C_RESET}"
if [[ -n "$CHOSEN_SRT" ]]; then
    echo -e "   SRT   : ${C_BOLD}${CHOSEN_SRT#$ROOT/}${C_RESET}"
else
    echo -e "   SRT   : ${C_YELLOW}(Tanpa file SRT terpisah)${C_RESET}"
fi
echo -e "   Model : ${C_BOLD}ollama · $MODEL_NAME${C_RESET}"
echo -e "${C_CYAN}==================================================================${C_RESET}"
echo ""

if [[ -n "$CHOSEN_SRT" ]]; then
    exec "$PYTHON_BIN" backend/cli.py --data-dir ./data run "$CHOSEN_VIDEO" --srt "$CHOSEN_SRT" --provider ollama --model "$MODEL_NAME"
else
    exec "$PYTHON_BIN" backend/cli.py --data-dir ./data run "$CHOSEN_VIDEO" --provider ollama --model "$MODEL_NAME"
fi
