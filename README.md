# 📺 TV Remote — OpenWrt Router Hosted

Control remoto web hosteado directamente en tu router OpenWrt. Sin PC, sin nube, sin Docker. Accesible desde cualquier dispositivo en tu red local.

> ⚠️ **Compatibilidad actual: Sony Bravia únicamente.**
> Para otras marcas ver la sección [Adaptar a otra marca](#adaptar-a-otra-marca).

---

## Arquitectura

```
[Teléfono] ──HTTP──► [Router OpenWrt] ──IRCC/REST──► [TV Sony Bravia]
                            │
                        WOL (UDP) ──────────────────► [TV apagada]
```

---

## Requisitos

- Router con **OpenWrt** (probado en GL-iNet GL-MT3000)
- TV **Sony Bravia** con las siguientes opciones activadas:
  - `Configuración → Red → Control remoto por dispositivo` → **ON**
  - `Configuración → Red → Activación remota (WOL)` → **ON**
  - `Configuración → Red → Pre-Shared Key` → define una clave (ej: `1234`)

---

## Instalación

### 1 — Edita `config.js`

Es el **único archivo que debes modificar**:

```javascript
const CONFIG = {
  tv_ip:        '192.168.1.100',     // IP de tu TV
  psk:          '1234',              // Pre-Shared Key configurada en la TV
  tv_mac:       'AA:BB:CC:DD:EE:FF', // MAC de tu TV
  router_ip:    '192.168.1.1',       // IP de tu router
  broadcast_ip: '192.168.1.255',     // Igual que router_ip pero con .255 al final
};
```

> Sony: `Configuración → Red → Estado de la red` para ver IP y MAC de la TV.

### 2 — Instala

```bash
bash setup-router.sh
```

Pedirá la contraseña SSH del router (la misma del panel web) y se encarga de todo.

### 3 — Abre en tu teléfono

```
http://<router_ip>/tv-remote.html
```

💡 Guárdalo como acceso directo en la pantalla de inicio.

---

## Actualizar

Si cambias cualquier archivo, vuelve a correr:

```bash
bash setup-router.sh
```

---

## Adaptar a otra marca

Modifica únicamente las funciones `sendCmd` y `sendPower` en `tv-remote.html`. El resto del proyecto (config, setup, WOL) no cambia.

| Marca | Protocolo |
|---|---|
| **Sony Bravia** | IRCC + REST API ✅ |
| Samsung | Websocket (puerto 8001/8002) |
| LG | SSAP (puerto 3000) |
| Philips | JointSpace REST API |

Pregúntale a una IA: *"Tengo este repo. ¿Qué cambio mínimo necesito en `tv-remote.html` para que funcione con un TV [marca] [modelo]?"*

---

## Troubleshooting

**Botones no responden** — Verifica que la TV está en la misma red y que el PSK en `config.js` es correcto.

**WOL no enciende la TV** — Verifica que "Activación remota" está ON en la configuración de la TV.

**La página no carga** — Vuelve a correr `bash setup-router.sh`.

---

## Referencia de comandos IRCC — Sony Bravia (RM-J1100)

<details>
<summary>Ver tabla completa</summary>

| Función | Código IRCC |
|---|---|
| Apagar | `AAAAAQAAAAEAAAAvAw==` |
| Encender | `AAAAAQAAAAEAAAAuAw==` |
| Volumen + | `AAAAAQAAAAEAAAASAw==` |
| Volumen - | `AAAAAQAAAAEAAAATAw==` |
| Silencio | `AAAAAQAAAAEAAAAUAw==` |
| Canal ▲ | `AAAAAQAAAAEAAAAQAw==` |
| Canal ▼ | `AAAAAQAAAAEAAAARAw==` |
| Arriba | `AAAAAQAAAAEAAAB0Aw==` |
| Abajo | `AAAAAQAAAAEAAAB1Aw==` |
| Izquierda | `AAAAAQAAAAEAAAA0Aw==` |
| Derecha | `AAAAAQAAAAEAAAAzAw==` |
| OK | `AAAAAQAAAAEAAABlAw==` |
| Inicio | `AAAAAQAAAAEAAABgAw==` |
| Regresar | `AAAAAgAAAJcAAAAjAw==` |
| Input | `AAAAAQAAAAEAAAAlAw==` |

> Para obtener los códigos de tu modelo específico:
> ```bash
> curl -X POST http://<tv_ip>/sony/system \
>   -H "Content-Type: application/json" \
>   -H "X-Auth-PSK: <psk>" \
>   -d '{"method":"getRemoteControllerInfo","id":1,"params":[],"version":"1.0"}'
> ```

</details>
