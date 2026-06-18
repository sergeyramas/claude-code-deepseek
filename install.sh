#!/usr/bin/env bash
# install.sh — установщик «Claude Code ↔ DeepSeek без прокси».
# Идемпотентный: можно запускать повторно, ничего не сломает.
#
#   curl -fsSL https://raw.githubusercontent.com/sergeyramas/claude-code-deepseek/main/install.sh | bash
#
# Что делает:
#   1. Копирует bin/claude-deepseek и bin/deepseek в ~/.local/bin (chmod +x).
#   2. Создаёт симлинк ~/.local/bin/cds → claude-deepseek.
#   3. Создаёт ~/.deepseek/ (chmod 700) и пустой ~/.deepseek/api_key (chmod 600).
#   4. Проверяет, что ~/.local/bin в PATH; если нет — подсказывает, как добавить.
#   5. Печатает скрытую команду для вставки ключа.

set -euo pipefail

BIN_DIR="$HOME/.local/bin"
KEY_DIR="$HOME/.deepseek"
KEY_FILE="$KEY_DIR/api_key"

# Источник скриптов: либо рядом (git clone), либо качаем с GitHub (curl | bash).
RAW_BASE="https://raw.githubusercontent.com/sergeyramas/claude-code-deepseek/main"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd || true)"

say()  { printf '%s\n' "$*"; }
ok()   { printf '\033[32m✓\033[0m %s\n' "$*"; }
warn() { printf '\033[33m!\033[0m %s\n' "$*"; }

say "→ Устанавливаю Claude Code ↔ DeepSeek (прямой метод, без прокси)"

# --- 1. каталог bin ---
mkdir -p "$BIN_DIR"

fetch() {
  # fetch <имя_файла> — кладёт bin/<имя> в $BIN_DIR/<имя>
  local name="$1"
  local dest="$BIN_DIR/$name"
  if [[ -n "$SCRIPT_DIR" && -f "$SCRIPT_DIR/bin/$name" ]]; then
    cp "$SCRIPT_DIR/bin/$name" "$dest"
  else
    curl -fsSL "$RAW_BASE/bin/$name" -o "$dest"
  fi
  chmod +x "$dest"
  ok "установлен $dest"
}

fetch claude-deepseek
fetch deepseek

# --- 2. симлинк cds ---
ln -sfn "$BIN_DIR/claude-deepseek" "$BIN_DIR/cds"
ok "симлинк $BIN_DIR/cds → claude-deepseek"

# --- 3. каталог ключа ---
mkdir -p "$KEY_DIR"
chmod 700 "$KEY_DIR"
if [[ ! -f "$KEY_FILE" ]]; then
  : > "$KEY_FILE"
  ok "создан пустой $KEY_FILE"
else
  ok "$KEY_FILE уже существует — не трогаю"
fi
chmod 600 "$KEY_FILE"

# --- 4. проверка PATH ---
case ":$PATH:" in
  *":$BIN_DIR:"*) ok "$BIN_DIR уже в PATH" ;;
  *)
    warn "$BIN_DIR НЕ в PATH. Добавь в ~/.zshrc (или ~/.bashrc):"
    say  "    export PATH=\"\$HOME/.local/bin:\$PATH\""
    say  "  затем перезапусти терминал или: source ~/.zshrc"
    ;;
esac

# --- 5. инструкция по ключу ---
say ""
if [[ -s "$KEY_FILE" ]]; then
  ok "Ключ уже лежит в $KEY_FILE — готово."
else
  say "Осталось вставить ключ DeepSeek (получить: https://platform.deepseek.com/api_keys)."
  say "Скрытно, без попадания в историю shell:"
  say ""
  say "    read -rs DS_KEY && printf '%s' \"\$DS_KEY\" > ~/.deepseek/api_key && chmod 600 ~/.deepseek/api_key && unset DS_KEY"
  say ""
  say "(набери команду, нажми Enter, вставь ключ — он не отобразится — и снова Enter)"
fi

say ""
ok "Готово. Команды:"
say "    cds              — весь Claude Code на DeepSeek V4 Pro"
say "    deepseek \"...\"   — делегировать задачу в DeepSeek Pro (headless)"
say "    deepseek -f \"...\"— то же на DeepSeek V4 Flash"
say "    claude           — твоя обычная подписка (Opus) — не затронута"
