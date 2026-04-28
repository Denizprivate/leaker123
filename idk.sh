#!/bin/bash

# Colors
RED="\033[1;31m"
GREEN="\033[1;32m"
CYAN="\033[1;36m"
RESET="\033[0m"

echo -e "${CYAN}=== DenizPrivate Source Decoder v2 ===${RESET}"
read -p "Enter script URL: " url

if [[ -z "$url" ]]; then
  echo -e "${RED}[-] No URL provided.${RESET}"
  exit 1
fi

output_file="deniz_output_$(date +%s).txt"

echo -e "${GREEN}[+] Fetching script...${RESET}"
content=$(curl -s "$url")

if [[ -z "$content" ]]; then
  echo -e "${RED}[-] Failed to fetch content.${RESET}"
  exit 1
fi

final_output="$content"

# Try base64 decode
decoded_base64=$(echo "$content" | base64 -d 2>/dev/null)
if [[ $? -eq 0 && -n "$decoded_base64" ]]; then
  echo -e "${GREEN}[+] Base64 detected → decoded.${RESET}"
  final_output="$decoded_base64"
fi

# Try gzip decode
decoded_gzip=$(echo "$final_output" | gzip -d 2>/dev/null)
if [[ $? -eq 0 && -n "$decoded_gzip" ]]; then
  echo -e "${GREEN}[+] Gzip detected → decompressed.${RESET}"
  final_output="$decoded_gzip"
fi

echo -e "${CYAN}----------------------------------------${RESET}"
echo "$final_output"
echo -e "${CYAN}----------------------------------------${RESET}"

# Save to file
echo "$final_output" > "$output_file"
echo -e "${GREEN}[+] Saved to: $output_file${RESET}"

# Clipboard support
if command -v xclip &>/dev/null; then
  echo "$final_output" | xclip -selection clipboard
  echo -e "${GREEN}[+] Copied to clipboard (xclip)${RESET}"
elif command -v xsel &>/dev/null; then
  echo "$final_output" | xsel --clipboard --input
  echo -e "${GREEN}[+] Copied to clipboard (xsel)${RESET}"
elif command -v wl-copy &>/dev/null; then
  echo "$final_output" | wl-copy
  echo -e "${GREEN}[+] Copied to clipboard (Wayland)${RESET}"
else
  echo -e "${RED}[-] Clipboard tool not found (install xclip/xsel/wl-clipboard)${RESET}"
fi

echo -e "${GREEN}[+] Done.${RESET}"
