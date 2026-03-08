#!/bin/bash
# =====================================================
#  setup-router.sh
#  Installs the TV remote on an OpenWrt router
#  Tested on: GL-iNet GL-MT3000
#  Usage: bash setup-router.sh
# =====================================================

# Read values from config.js
ROUTER_IP=$(node -e "$(cat config.js); console.log(CONFIG.router_ip)")
TV_MAC=$(node -e "$(cat config.js); console.log(CONFIG.tv_mac)")
BROADCAST=$(node -e "$(cat config.js); console.log(CONFIG.broadcast_ip)")

echo "🚀 Setting up router at $ROUTER_IP..."
echo "   TV MAC: $TV_MAC"
echo "   Broadcast: $BROADCAST"
echo ""

# 1. Install etherwake on the router
echo "📦 Installing etherwake..."
ssh root@$ROUTER_IP "opkg update && opkg install etherwake"

# 2. Create CGI script for WOL
echo "⚡ Creating WOL endpoint..."
ssh root@$ROUTER_IP "mkdir -p /www/cgi-bin"
ssh root@$ROUTER_IP "echo '#!/bin/sh' > /www/cgi-bin/wol"
ssh root@$ROUTER_IP "echo 'etherwake -i br-lan -b $BROADCAST $TV_MAC' >> /www/cgi-bin/wol"
ssh root@$ROUTER_IP "echo 'echo "Content-Type: text/plain"' >> /www/cgi-bin/wol"
ssh root@$ROUTER_IP "echo 'echo ""' >> /www/cgi-bin/wol"
ssh root@$ROUTER_IP "echo 'echo "OK"' >> /www/cgi-bin/wol"
ssh root@$ROUTER_IP "chmod +x /www/cgi-bin/wol"

# 3. Copy files to router
echo "📁 Copying files..."
scp -O config.js root@$ROUTER_IP:/www/config.js
scp -O tv-remote.html root@$ROUTER_IP:/www/tv-remote.html

echo ""
echo "✅ Done! Open on your phone:"
echo "   http://$ROUTER_IP/tv-remote.html"
