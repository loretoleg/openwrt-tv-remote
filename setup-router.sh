#!/bin/bash
# =====================================================
#  setup-router.sh
#  Instala el control remoto en un router con OpenWrt
#  Probado en: GL-iNet GL-MT3000
#  Uso: bash setup-router.sh
# =====================================================

# Lee config.js para extraer los valores
ROUTER_IP=$(node -e "$(cat config.js); console.log(CONFIG.router_ip)")
TV_MAC=$(node -e "$(cat config.js); console.log(CONFIG.tv_mac)")
BROADCAST=$(node -e "$(cat config.js); console.log(CONFIG.broadcast_ip)")

echo "🚀 Configurando router en $ROUTER_IP..."
echo "   TV MAC: $TV_MAC"
echo "   Broadcast: $BROADCAST"
echo ""

# 1. Instalar etherwake en el router
echo "📦 Instalando etherwake..."
ssh root@$ROUTER_IP "opkg update && opkg install etherwake"

# 2. Crear script CGI para WOL
echo "⚡ Creando endpoint WOL..."
ssh root@$ROUTER_IP "mkdir -p /www/cgi-bin"
ssh root@$ROUTER_IP "echo '#!/bin/sh' > /www/cgi-bin/wol"
ssh root@$ROUTER_IP "echo 'etherwake -i br-lan -b $BROADCAST $TV_MAC' >> /www/cgi-bin/wol"
ssh root@$ROUTER_IP "echo 'echo \"Content-Type: text/plain\"' >> /www/cgi-bin/wol"
ssh root@$ROUTER_IP "echo 'echo \"\"' >> /www/cgi-bin/wol"
ssh root@$ROUTER_IP "echo 'echo \"OK\"' >> /www/cgi-bin/wol"
ssh root@$ROUTER_IP "chmod +x /www/cgi-bin/wol"

# 3. Copiar archivos al router
echo "📁 Copiando archivos..."
scp -O config.js root@$ROUTER_IP:/www/config.js
scp -O tv-remote.html root@$ROUTER_IP:/www/tv-remote.html

echo ""
echo "✅ Listo! Abre en tu teléfono:"
echo "   http://$ROUTER_IP/tv-remote.html"
