#!/bin/bash

# Hyperion CLI Wrapper
# A premium CLI experience for managing the Hyperion runtime on Linux.

COMMAND=$1
SHIFT_ARGS="${@:2}"

case $COMMAND in
    "start")
        echo "🚀 Starting Hyperion Runtime..."
        docker-compose up -d
        ;;
    "stop")
        echo "🛑 Stopping Hyperion Runtime..."
        docker-compose down
        ;;
    "logs")
        docker-compose logs -f
        ;;
    "chat")
        # A simple CLI chat interface using curl
        MODEL=${2:-"llama3"}
        echo "💬 Chatting with $MODEL (Ctrl+C to exit)"
        while true; do
            read -p ">> " PROMPT
            curl -s http://localhost:11434/api/generate -d "{\"model\": \"$MODEL\", \"prompt\": \"$PROMPT\", \"stream\": false}" | jq -r '.response'
        done
        ;;
    "status")
        docker ps --filter "name=hyperion-runtime"
        ;;
    *)
        echo "Usage: hyperion-cli [start|stop|logs|chat|status]"
        exit 1
        ;;
esac
