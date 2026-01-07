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

--

## Base de datos de pruebas
app_forms (
  internal_id INT,
  form_code VARCHAR(50),
  form_name VARCHAR(100),
  status VARCHAR(20)
);

app_profiles (
  profile_id INT,
  profile_name VARCHAR(100)
);

app_form_permissions (
  profile_id INT,
  form_id INT,
  can_edit VARCHAR(2),
  can_create VARCHAR(2),
  can_delete VARCHAR(2)
);


