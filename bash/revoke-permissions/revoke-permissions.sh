#!/bin/bash
set -e

##################################################
# revoke-permissions.sh
# -----------------------------------------------
# Script GLOBAL de ejemplo (open source)
# Revoca permisos de edicion sobre formularios
# usando identificadores internos (DK)
##################################################

# =============================================
# RESOLVER RUTAS DEL REPOSITORIO
# =============================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"

# =============================================
# CARGAR CONFIGURACION
# =============================================

CONFIG_FILE="$ROOT_DIR/config/config.local.sh"

if [ ! -f "$CONFIG_FILE" ]; then
  echo "❌ No se encontro config.local.sh en /config"
  echo "👉 Copia config.example.sh y renombralo"
  exit 1
fi

source "$CONFIG_FILE"

# =============================================
# PREPARACION DE LOGS
# =============================================

mkdir -p "$LOG_DIR"
LOG_FILE="${LOG_DIR}/revocacion_permisos_$(date +%Y%m%d_%H%M%S).log"

ADMIN_PERFILES_SQL=$(printf "%s," "${ADMIN_PERFILES[@]}")
ADMIN_PERFILES_SQL=${ADMIN_PERFILES_SQL%,}

# =============================================
# INICIO DE PROCESO
# =============================================

echo "===================================" >> "$LOG_FILE"
echo "Inicio proceso: $(date)" >> "$LOG_FILE"
echo "Formularios (codigo): ${FORMULARIOS_CODIGO[*]}" >> "$LOG_FILE"
echo "===================================" >> "$LOG_FILE"

# =============================================
# FORMULARIOS → SQL
# =============================================

FORMULARIOS_SQL=$(printf "'%s'," "${FORMULARIOS_CODIGO[@]}")
FORMULARIOS_SQL=${FORMULARIOS_SQL%,}

# =============================================
# OBTENER IDs INTERNOS (DK) DE FORMULARIOS
# TABLA FICTICIA: app_forms
# =============================================

DK_FORMULARIOS=$(mysql -h "$DB_HOST" -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" -N -e "
SELECT internal_id
FROM app_forms
WHERE form_code IN (${FORMULARIOS_SQL})
AND status <> 'DELETED';
")

if [ -z "$DK_FORMULARIOS" ]; then
  echo "❌ No se encontraron formularios" >> "$LOG_FILE"
  exit 1
fi

IFS=$'\n' read -r -d '' -a FORMULARIOS_DK <<< "$DK_FORMULARIOS"

FORMULARIOS_DK_SQL=$(printf "%s," "${FORMULARIOS_DK[@]}")
FORMULARIOS_DK_SQL=${FORMULARIOS_DK_SQL%,}

echo "Formularios internos: ${FORMULARIOS_DK[*]}" >> "$LOG_FILE"

# =============================================
# VALIDACION DE REGISTROS A AFECTAR
# TABLAS FICTICIAS:
# - app_profiles
# - app_form_permissions
# =============================================

mysql -h "$DB_HOST" -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" <<EOF >> "$LOG_FILE"
SELECT DISTINCT
  p.profile_id,
  p.profile_name,
  f.form_name,
  perm.can_edit,
  perm.can_create,
  perm.can_delete
FROM app_profiles p
JOIN app_form_permissions perm ON perm.profile_id = p.profile_id
JOIN app_forms f ON f.internal_id = perm.form_id
WHERE
  f.internal_id IN (${FORMULARIOS_DK_SQL})
  AND p.profile_id NOT IN (${ADMIN_PERFILES_SQL})
  AND (
    perm.can_edit = 'YES'
    OR perm.can_create = 'YES'
    OR perm.can_delete = 'YES'
  );
EOF

# =============================================
# ACTUALIZACION DE PERMISOS
# =============================================

mysql -h "$DB_HOST" -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" <<EOF >> "$LOG_FILE"
UPDATE app_form_permissions perm
JOIN app_forms f ON f.internal_id = perm.form_id
SET
  perm.can_edit   = 'NO',
  perm.can_create = 'NO',
  perm.can_delete = 'NO'
WHERE
  f.internal_id IN (${FORMULARIOS_DK_SQL})
  AND perm.profile_id NOT IN (${ADMIN_PERFILES_SQL})
  AND (
    perm.can_edit = 'YES'
    OR perm.can_create = 'YES'
    OR perm.can_delete = 'YES'
  );
EOF

echo "✔ Proceso finalizado correctamente: $(date)" >> "$LOG_FILE"
echo "===================================" >> "$LOG_FILE"
