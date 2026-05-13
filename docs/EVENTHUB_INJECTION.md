# Guía de Inyección de Event Hub Connection String

La configuración de Vector (`config/vector.yaml`) requiere conectarse al Azure Event Hub para enviar los logs recolectados. Por razones de seguridad, **nunca** se debe quemar (hardcodear) la cadena de conexión en el archivo de configuración.

En su lugar, el proyecto SentinelOps utiliza el patrón de inyección mediante Azure Key Vault y la extensión de máquina virtual (VM Extension) `AzureKeyVaultForLinux`.

## 🔄 Flujo de Inyección de Credenciales

1. **Creación del Recurso:** Terraform crea el namespace de Event Hub y extrae dinámicamente su Primary Connection String.
2. **Almacenamiento Seguro:** Terraform guarda este string en el Azure Key Vault (`kv-sentinel-prd-XXX`) bajo el nombre de secreto `eventhub-connection-string`.
3. **Acceso de Identidad:** La VM de Vector, que cuenta con una Managed Identity (SystemAssigned), tiene permisos (RBAC) para leer secretos de este Key Vault específico.
4. **Despliegue Local:** En el servidor Vector, se configura una tarea automatizada (o mediante VM Extension) que consulta la API local de metadatos de Azure para autenticarse y extraer el secreto.
5. **Inyección en Tiempo de Ejecución:** El script de arranque de Vector inyecta la variable de entorno `EVENTHUB_CONNECTION_STRING` antes de levantar el servicio, permitiendo que `vector.yaml` la consuma.

## 💻 Simulación Manual (Para Pruebas)

Si necesitas ejecutar Vector manualmente para probar la configuración, puedes extraer el secreto y exportarlo de la siguiente manera:

```bash
# Iniciar sesión con permisos de lectura al Key Vault
az login

# Obtener el secreto
export EVENTHUB_CONNECTION_STRING=$(az keyvault secret show \
  --vault-name "TU_KEY_VAULT_NAME" \
  --name "eventhub-connection-string" \
  --query "value" -o tsv)

# Iniciar vector
vector --config config/vector.yaml
```

Este proceso garantiza que el pipeline de telemetría opere con credenciales siempre actualizadas y cifradas en tránsito y reposo.
