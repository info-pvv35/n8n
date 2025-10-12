#!/bin/bash
#docker-compose up -d ngrok
#ngrok http 5678
#sleep 10
NGROK_URL=$(curl -s http://localhost:4040/api/tunnels | grep -o 'https://[^"]*\.ngrok-free\.app')
echo "Ngrok URL: $NGROK_URL"
sed -i "s|WEBHOOK_URL: .*|WEBHOOK_URL: $NGROK_URL|" docker-compose.yml
docker compose up -d n8n
echo "Setup complete! Webhook URL: $NGROK_URL"