#!/bin/bash

function icon_map() {
  case "$1" in
  "Brave Browser")
    icon_result="󰇧"
    ;;
  "Cursor")
    icon_result="󰘦"
    ;;
  "Ghostty")
    icon_result="󰊠"
    ;;
  "myArc")
    icon_result=$(printf '\363\260\226\237') # md-web: no Arc logo in Nerd Fonts
    ;;
  "Telegram")
    icon_result=$(printf '\357\213\206') # fa-telegram
    ;;
  "WhatsApp")
    icon_result=$(printf '\363\260\226\243') # md-whatsapp
    ;;
  "Slack")
    icon_result="󰒱"
    ;;
  "Mail" | "Mailspring" | "MailMate" | "Superhuman" | "Spark" | "邮件")
    icon_result="󰇮"
    ;;
  "MyCal" | "Calendar" | "日历" | "Fantastical" | "Cron" | "Amie" | "Calendrier" | "Notion Calendar")
    icon_result="󰃭"
    ;;
  "Dia")
    icon_result="󰖟"
    ;;
  "Comet")
    icon_result="󰚩"
    ;;
  "Zen")
    icon_result="󰈹"
    ;;
  "WezTerm")
    icon_result="󰆍"
    ;;
  "Rex Beta" | "Rex")
    icon_result=$(printf '\363\261\215\242') # md-google_downasaur
    ;;
  "ChatGPT")
    icon_result=$(printf '\356\262\201') # cod-openai
    ;;
  "Claude")
    icon_result="󱙺"
    ;;
  *)
    icon_result="󰏗"
    ;;
  esac
}

# Some apps put invisible direction marks in their name (WhatsApp starts with
# U+200E), which would miss every case above: strip them first. Octal bytes,
# since macOS's bash 3.2 has no \u escapes: U+200E, U+200F, U+FEFF.
name=$1
for mark in $'\342\200\216' $'\342\200\217' $'\357\273\277'; do name=${name//$mark/}; done

icon_map "$name"
echo "$icon_result"