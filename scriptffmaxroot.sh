#!/system/bin/sh
# ═══════════════════════════════════════════════
#   MOD MENU - Free Fire Max
#   Auto-Revert + Validación + Alertas limpias
# ═══════════════════════════════════════════════

JUEGO="/data/user/0/com.dts.freefiremax/files/split_asset_pack_install_time.apk.pdcache"
PAQUETE="com.dts.freefiremax"
ESPERA=20

# ─── Limpiar pantalla ───
clear

# ─── Verificar archivo ───
if [ ! -f "$JUEGO" ]; then
    clear
    echo ""
    echo "╔════════════════════════════════════════╗"
    echo "║        ⚠  ARCHIVO NO ENCONTRADO        ║"
    echo "╚════════════════════════════════════════╝"
    echo ""
    echo "  El archivo de datos del juego aún no"
    echo "  se ha creado."
    echo ""
    echo "  👉 Abre Free Fire y juega 1-2 partidas"
    echo "     para que se genere automáticamente."
    echo ""
    echo "  Luego vuelve a ejecutar este script."
    echo ""
    sleep 6
    exit 1
fi

# ─── Mods ───
MOD1_N="Color de personajes"
MOD1_O=2832769
MOD1_ORIG="a5 b5 e1 01 f3 b5 e1 01"
MOD1_NEW="64 26 06 0e b2 26 06 0e"
MOD1_RUTA="6173736574732f62696e2f446174612f3231366137313133623766316263373465623232383964343766326134303664"

MOD2_N="Holograma celeste"
MOD2_O=20043
MOD2_ORIG="14 c4 e9 0b 62 c4 e9 0b"
MOD2_NEW="6a 63 42 02 b8 63 42 02"
MOD2_RUTA="6173736574732f62696e2f446174612f6330386161373833666636373466613434386363623938363231386562363439"

MOD3_N="Traspasar Gloo"
MOD3_O=441859
MOD3_ORIG="0d 78 7e 07 5b 78 7e 07"
MOD3_NEW="8c 9e 42 0f da 9e 42 0f"
MOD3_RUTA="6173736574732f62696e2f446174612f3833646362656163363263376365353433383131623934376636666331326535"

MOD4_N="Localizar Barret"
MOD4_O=2507775
MOD4_ORIG="b6 98 c9 0e 04 99 c9 0e"
MOD4_NEW="25 fe d7 0e 73 fe d7 0e"
MOD4_RUTA="6173736574732f62696e2f446174612f6631363531633335376438646230363430626130613136386138366433353632"

# ─── Funciones ───
leer_bytes_hex() {
    dd if="$JUEGO" bs=1 skip=$1 count=$2 2>/dev/null | od -A n -t x1 -v | tr -d ' \n'
}

escribir_bytes() {
    local ESCAPED=$(echo "$2" | tr -d ' ' | sed 's/../\\x&/g')
    printf "$ESCAPED" | dd of="$JUEGO" bs=1 seek=$1 conv=notrunc 2>/dev/null
}

aplicar_mod() {
    local NOMBRE="$1" OFF="$2" ORIG="$3" NUEVO="$4" RUTA="$5"
    local RUTA_LEN=$(( ${#RUTA} / 2 ))
    local RUTA_OFF=$(( OFF - RUTA_LEN ))
    local ORIG_LIMPIO=$(echo "$ORIG" | tr -d ' ')
    local NUEVO_LIMPIO=$(echo "$NUEVO" | tr -d ' ')

    echo "  ▶ $NOMBRE"

    if [ "$(leer_bytes_hex $RUTA_OFF $RUTA_LEN)" != "$RUTA" ]; then
        echo "    ✘ Ruta no coincide"
        return 1
    fi

    local ACT=$(leer_bytes_hex $OFF 8)
    if [ "$ACT" = "$NUEVO_LIMPIO" ]; then
        echo "    ⚠ Ya aplicado"
        return 2
    fi
    if [ "$ACT" != "$ORIG_LIMPIO" ]; then
        echo "    ✘ Bytes no coinciden"
        return 1
    fi

    escribir_bytes $OFF "$NUEVO"

    if [ "$(leer_bytes_hex $OFF 8)" = "$NUEVO_LIMPIO" ]; then
        echo "    ✔ OK"
        return 0
    else
        echo "    ✘ Falló escritura"
        return 1
    fi
}

# ─── Menú ───
echo ""
echo "╔════════════════════════════════════════╗"
echo "║      🎮 MOD MENU - FREE FIRE MAX       ║"
echo "╚════════════════════════════════════════╝"
echo ""
echo "  [1] 🎨 Color de personajes"
echo "  [2] 🟦 Holograma celeste"
echo "  [3] 👁  Traspasar Gloo"
echo "  [4] 🔫 Localizar Barret"
echo "  [5] ✅ Activar TODO"
echo ""
printf "  Selecciona (ej: 1 3  /  5): "
read SELECCION

[ -z "$SELECCION" ] && clear && echo "✘ Nada seleccionado" && sleep 3 && exit 1
echo "$SELECCION" | grep -qw "5" && SELECCION="1 2 3 4"

# ─── Aplicar ───
clear
echo ""
echo "╔════════════════════════════════════════╗"
echo "║          APLICANDO MODS...             ║"
echo "╚════════════════════════════════════════╝"
echo ""

OK=0; SKIP=0; FAIL=0
for N in $SELECCION; do
    case "$N" in
        1) aplicar_mod "$MOD1_N" $MOD1_O "$MOD1_ORIG" "$MOD1_NEW" "$MOD1_RUTA"; R=$?;;
        2) aplicar_mod "$MOD2_N" $MOD2_O "$MOD2_ORIG" "$MOD2_NEW" "$MOD2_RUTA"; R=$?;;
        3) aplicar_mod "$MOD3_N" $MOD3_O "$MOD3_ORIG" "$MOD3_NEW" "$MOD3_RUTA"; R=$?;;
        4) aplicar_mod "$MOD4_N" $MOD4_O "$MOD4_ORIG" "$MOD4_NEW" "$MOD4_RUTA"; R=$?;;
        *) echo "  ⚠ Opción inválida: $N"; R=1;;
    esac
    case $R in 0) OK=$((OK+1));; 2) SKIP=$((SKIP+1));; *) FAIL=$((FAIL+1));; esac
done

# ─── Resultado ───
echo ""
echo "────────────────────────────────────────"
echo "  ✔ Aplicados: $OK    ⚠ Ya estaban: $SKIP    ✘ Fallos: $FAIL"
echo "────────────────────────────────────────"

if [ $FAIL -gt 0 ] && [ $OK -eq 0 ]; then
    echo ""
    echo "  ⚠ No se pudo aplicar ningún mod."
    echo "     El archivo puede haber cambiado."
    echo "     Reinicia el juego y vuelve a intentar."
    echo ""
    sleep 6
    exit 1
fi

echo ""
echo "  ▶ Abriendo Free Fire..."
sleep 1

# ─── Abrir juego ───
am start -n "$PAQUETE/com.dts.freefiremax.MainActivity" >/dev/null 2>&1 || \
    monkey -p "$PAQUETE" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1

# ─── Esperar y restaurar ───
echo ""
echo "  ⏳ Restaurando en $ESPERA segundos..."
echo "     (no cierres el juego)"
sleep $ESPERA

# ─── Restaurar ───
# Restaurar los bytes originales (solo los mods aplicados)
for N in $SELECCION; do
    case "$N" in
        1) escribir_bytes $MOD1_O "$MOD1_ORIG";;
        2) escribir_bytes $MOD2_O "$MOD2_ORIG";;
        3) escribir_bytes $MOD3_O "$MOD3_ORIG";;
        4) escribir_bytes $MOD4_O "$MOD4_ORIG";;
    esac
done

clear
echo ""
echo "╔════════════════════════════════════════╗"
echo "║          ✅  TODO LISTO                ║"
echo "╚════════════════════════════════════════╝"
echo ""
echo "  Los mods están activos en el juego."
echo "  El archivo ya está limpio de nuevo."
echo ""
echo "  🎮 ¡A jugar!"
echo ""
sleep 4
exit 0