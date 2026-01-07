# Revoke Permissions Script

Script en Bash para **revocar permisos** (editar, adicionar, eliminar)
sobre formularios específicos en una base de datos.

---

## Funcionalidad
- Obtiene formularios a partir de códigos
- Identifica perfiles con permisos activos
- Revoca permisos excepto al perfil administrador
- Registra el proceso en archivos de log

---

## Requisitos
- Bash
- Cliente MySQL
- Acceso a la base de datos

---

## Configuración

1. Copia el archivo de configuración:
```bash
cp config.example.sh config.local.sh
