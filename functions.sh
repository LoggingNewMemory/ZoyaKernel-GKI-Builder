#!/usr/bin/env bash

# ==============
#    Functions
# ==============

# Telegram functions
# upload_file <path/to/file> [caption]
upload_file() {
  local FILE="$1"
  local CAPTION="$2"
  if ! [[ -f $FILE ]]; then
    error "file $FILE doesn't exist"
  fi
  chmod 777 $FILE
  if [[ -n "$CAPTION" ]]; then
    curl -s -F document=@"$FILE" "https://api.telegram.org/bot$TG_BOT_TOKEN/sendDocument" \
      -F "chat_id=$TG_CHAT_ID" \
      -F "caption=$CAPTION" \
      -F "disable_web_page_preview=true" \
      -F "parse_mode=markdown"
  else
    curl -s -F document=@"$FILE" "https://api.telegram.org/bot$TG_BOT_TOKEN/sendDocument" \
      -F "chat_id=$TG_CHAT_ID" \
      -F "disable_web_page_preview=true" \
      -F "parse_mode=markdown"
  fi
}

# reply_file <message_id> <path/to/file> [caption]
reply_file() {
  local MESSAGE_ID="$1"
  local FILE="$2"
  local CAPTION="$3"
  if ! [[ -f $FILE ]]; then
    error "file $FILE doesn't exist"
  fi
  chmod 777 "$FILE"
  
  if [[ -n "$CAPTION" ]]; then
    curl -s -F document=@"$FILE" "https://api.telegram.org/bot$TG_BOT_TOKEN/sendDocument" \
      -F "chat_id=$TG_CHAT_ID" \
      -F "reply_to_message_id=$MESSAGE_ID" \
      -F "caption=$CAPTION" \
      -F "disable_web_page_preview=true" \
      -F "parse_mode=markdown"
  else
    curl -s -F document=@"$FILE" "https://api.telegram.org/bot$TG_BOT_TOKEN/sendDocument" \
      -F "chat_id=$TG_CHAT_ID" \
      -F "reply_to_message_id=$MESSAGE_ID" \
      -F "disable_web_page_preview=true" \
      -F "parse_mode=markdown"
  fi
}

# send_msg <text>
send_msg() {
  local MESSAGE="$1"
  curl -s -X POST "https://api.telegram.org/bot$TG_BOT_TOKEN/sendMessage" \
    -d "chat_id=$TG_CHAT_ID" \
    -d "disable_web_page_preview=true" \
    -d "parse_mode=markdown" \
    -d "text=$MESSAGE"
}
# reply_msg <text>
reply_msg() {
  local MESSAGE_ID="$1"
  local MESSAGE="$2"
  curl -s -X POST "https://api.telegram.org/bot$TG_BOT_TOKEN/sendMessage" \
    -d "chat_id=$TG_CHAT_ID" \
    -d "reply_to_message_id=$MESSAGE_ID" \
    -d "disable_web_page_preview=true" \
    -d "parse_mode=markdown" \
    -d "text=$MESSAGE"
}

# simplify_gh_url <github-repository-url>
simplify_gh_url() {
  local URL="$1"
  echo "$URL" | sed "s|https://github.com/||g" | sed "s|.git||g"
}

# Kernel scripts function
config() {
  $workdir/ksrc/scripts/config --file $DEFCONFIG_FILE $@
}

# Logging function
log() {
  echo -e "[LOG] $*"
}

error() {
  echo -e "[ERROR] $*"
  local LOG_NAME="BuildLog-${VARIANT:-Unknown}.log"
  cp "$workdir/build.log" "$workdir/$LOG_NAME"
  if [[ -n $MESSAGE_ID ]]; then
    reply_msg "$MESSAGE_ID" "ERROR: $*"
    reply_file "$MESSAGE_ID" "$workdir/$LOG_NAME" "Build Failed"
  else
    send_msg "ERROR: $*"
    upload_file "$workdir/$LOG_NAME" "Build Failed"
  fi
  exit 1
}
