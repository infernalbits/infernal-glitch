#!/bin/bash

# --- Configuration ---
# How long the effect lasts in seconds.
TOTAL_DURATION=60
# How many major "on/off" flickers to create.
FLICKER_COUNT=4
# Duration of each flicker part in milliseconds.
FLICKER_SPEED_MS=0.12
# Max width of the corrupted line in percentage of screen.
CORRUPT_WIDTH_PCT=15

# Customize the large text and font
LARGE_TEXTS=(
  "THEY KEEP CALLING ME"
  "INFERNAL CODE"
)
LARGE_FILLER=(
  	"THRILL"
  	"KILL"
  	"CULT"
  	"INFERNAL CODE"
)
FIGLET_FONT="ansi_regular"
FIGLET_WIDTH=200

# --- ANSI Escape Codes ---
RESET="\e[0m"
CLEAR_SCREEN="\e[2J"
HIDE_CURSOR="\e[?25l"
SHOW_CURSOR="\e[?25h"
# Invert/Reverse video mode
INVERT="\e[7m"
# Invert/Reverse mode off
INVERT_OFF="\e[27m"

# --- Functions ---
function check_dependencies() {
  if ! command -v pyfiglet &>/dev/null; then
    echo -e "\nError: pyfiglet command not found."
    echo -e "Please install it using: pip install pyfiglet\n"
    exit 1
  fi
}

function get_terminal_size() {
  LINES=$(tput lines)
  COLS=$(tput cols)
}

function set_cursor() {
  tput cup "$1" "$2"
}

function full_screen_color() {
  local color_code=$1
  echo -e "${color_code}${CLEAR_SCREEN}"
}

function corrupted_bars() {
  local num_bars=$(( (RANDOM % 5) + 3 ))
  local i
  
  for (( i=0; i<num_bars; i++ )); do
    local random_row=$(( RANDOM % LINES ))
    local random_col=$(( RANDOM % (COLS - (COLS * CORRUPT_WIDTH_PCT / 100)) ))
    local bar_width=$(( (RANDOM % (COLS * CORRUPT_WIDTH_PCT / 100)) + 5 ))
    local random_char=$(head /dev/urandom | tr -dc '[:graph:]' | head -c 1)
    
    set_cursor "$random_row" "$random_col"
    
    # Brighter glitch color
    local bright_glitch_color="\e[38;5;15m" # White foreground
    echo -e "${bright_glitch_color}${random_char}" | sed "s/./${random_char}/g" | cut -c -$bar_width
  done
}

function print_large_text() {
  local text_to_print=$1
  # Get pyfiglet output and center it
  local figlet_output
  figlet_output=$(pyfiglet -f "$FIGLET_FONT" -w "$FIGLET_WIDTH" "$text_to_print" | sed "s/^/    /")
  
  local figlet_lines
  figlet_lines=$(echo "$figlet_output" | wc -l)
  
  local start_row=$(( (LINES - figlet_lines) / 2 ))
  local start_col=0 # Already centered by pyfiglet width and padding
  
  if (( start_row < 0 )); then start_row=0; fi
  
  set_cursor "$start_row" "$start_col"
  echo -e "${INVERT_OFF}${figlet_output}${INVERT}${RESET}"
}

function cleanup() {
  echo -e "${SHOW_CURSOR}${CLEAR_SCREEN}${RESET}"
  tput rmcup
}

function flicker_effect() {
  local i
  local text_index=0
  # Save the current terminal state
  tput smcup
  
  # Hide the cursor and get dimensions
  echo -e "${HIDE_CURSOR}"
  get_terminal_size
  
  # Set colors for glitch effects
  local flicker_color="\e[48;5;0m" # Inverted: Black background
  local bars_color="\e[38;5;196m"   # Bright Red
  
  for (( i=0; i<FLICKER_COUNT; i++ )); do
    # 1. Quick off (black or inverted content)
    local current_text=${LARGE_FILLER[$text_index]}
    full_screen_color "${flicker_color}"
    sleep 0.12
    
    # 2. Quick on (glitched and INVERTED content with large text)
    echo -e "${CLEAR_SCREEN}${INVERT}${RESET}"
    corrupted_bars
    print_large_text "${LARGE_TEXTS[RANDOM % ${#LARGE_TEXTS[@]}]}"
	if [[ ${#LARGE_TEXTS[@]} < 1 ]]; then
    	sleep 0.9
    else
    	sleep 0.3
    fi
    
   # 2. Quick on (glitched and INVERTED content with large text)
    echo -e "${CLEAR_SCREEN}${INVERT_OFF}${RESET}"
#    echo -e "${CLEAR_SCREEN}${INVERT}${RESET}"
    corrupted_bars
    print_large_text "$current_text"  
	if [[ $text_index > 3 ]]; then
    	sleep 0.3
    else
    	sleep 0.12
    fi
         
    # 3. Repeat for a second, more chaotic flicker
    full_screen_color "${flicker_color}"
    corrupted_bars
    sleep 0.12

    text_index=$(( (text_index + 1) % ${#LARGE_FILLER[@]} ))
  done
  
  # A final, large glitch bar with inverted text
  echo -e "${INVERT}"
  set_cursor "$(( LINES / 2 ))" 0
  echo -e "=====================================${INVERT_OFF}"
  sleep 0.2
}

# --- Main script ---
trap cleanup EXIT
check_dependencies
flicker_effect

