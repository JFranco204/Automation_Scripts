#!/bin/bash

##################################################
# CONFIGURACIÓN DE EJEMPLO
# -----------------------------------------------
# Este archivo es una PLANTILLA.
# No contiene datos reales.
#
# Copia este archivo como `config.local.sh`
# y completa los valores en tu entorno local.
##################################################

#############################################
# CONEXIÓN A BASE DE DATOS
#############################################

# Host de la base de datos
DB_HOST="AQUI_VA_TU_HOST"

# Usuario de la base de datos
DB_USER="AQUI_VA_TU_USUARIO"

# Contraseña de la base de datos
DB_PASS="AQUI_VA_TU_CONTRASEÑA"

# Nombre de la base de datos
DB_NAME="AQUI_VA_TU_BASE_DE_DATOS"

#############################################
# CONFIGURACIÓN GENERAL
#############################################

# IDs de perfiles que NO deben ser afectados
ADMIN_PERFILES=(
  "ID_ADMIN_1"
  "ID_ADMIN_2"
)

# Ruta donde se guardarán los logs
LOG_DIR="/ruta/a/tus/logs"

# FORMULARIOS
#############################################

FORMULARIOS_CODIGO=(
  "FORM001"
  "FORM002"
)
