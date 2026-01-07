#!/bin/bash
set -e

# RESOLVER RUTA RAIZ DEL REPO

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"

# CARGAR CONFIGURACION GLOBAL

CONFIG_FILE="$ROOT_DIR/config/config.local.sh"

if [ ! -f "$CONFIG_FILE" ]; then
  echo "❌ No se encontrO config.local.sh en /config"
  exit 1
fi

source "$CONFIG_FILE"

# VALIDACIONES BASICAS

mkdir -p "$LOG_DIR"

LOG_FILE="${LOG_DIR}/revocacion_permisos_$(date +%Y%m%d_%H%M%S).log"

# INICIO DEL PROCESO

echo "===================================" >> "$LOG_FILE"
echo "Inicio proceso: $(date)" >> "$LOG_FILE"
echo "Formularios (cOdigo): ${FORMULARIOS_CODIGO[*]}" >> "$LOG_FILE"
echo "===================================" >> "$LOG_FILE"

# CONSTRUCCION DE LISTA SQL

FORMULARIOS_SQL=$(printf "'%s'," "${FORMULARIOS_CODIGO[@]}")
FORMULARIOS_SQL=${FORMULARIOS_SQL%,}

# OBTENER IDs DE FORMULARIOS

DK_FORMULARIOS=$(mysql -h "$DB_HOST" -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT id_formulario
FROM tabla_formularios
WHERE codigo IN (${FORMULARIOS_SQL})
AND estado <> 'ELIMINADO';
")

if [ -z "$DK_FORMULARIOS" ]; then
  echo "❌ No se encontraron formularios" >> "$LOG_FILE"
  exit 1
fi

IFS=$'\n' read -r -d '' -a FORMULARIOS_DK <<< "$DK_FORMULARIOS"
FORMULARIOS_DK_SQL=$(printf "%s," "${FORMULARIOS_DK[@]}")
FORMULARIOS_DK_SQL=${FORMULARIOS_DK_SQL%,}

# VALIDACION PREVIA

mysql -h "$DB_HOST" -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" <<EOF >> "$LOG_FILE"
SELECT DISTINCT
  p.id_perfil,
  p.nombre_perfil,
  f.nombre_formulario,
  pf.editar,
  pf.adicionar,
  pf.eliminar
FROM perfiles p
JOIN perfil_formulario pf ON pf.perfil_id = p.id_perfil
JOIN formularios f ON f.id_formulario = pf.formulario_id
WHERE
  f.id_formulario IN (${FORMULARIOS_DK_SQL})
  AND p.id_perfil <> ${ADMIN_PERFIL};
EOF

# ACTUALIZACION

mysql -h "$DB_HOST" -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" <<EOF >> "$LOG_FILE"
UPDATE perfil_formulario pf
JOIN formularios f ON f.id_formulario = pf.formulario_id
SET
  pf.editar = 'NO',
  pf.adicionar = 'NO',
  pf.eliminar = 'NO'
WHERE
  f.id_formulario IN (${FORMULARIOS_DK_SQL})
  AND pf.perfil_id <> ${ADMIN_PERFIL};
EOF

echo "✔ Proceso finalizado: $(date)" >> "$LOG_FILE"
