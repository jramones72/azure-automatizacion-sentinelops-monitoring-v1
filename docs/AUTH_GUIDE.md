# Guía de Autenticación - SentinelOps Discovery

Para ejecutar el discovery de forma segura, sigue estos pasos:

1. **Crear Service Principal:**
   ```bash
   az ad sp create-for-rbac --name "SentinelOps-Reader" --role Reader --scopes /subscriptions/TU_SUBSCRIPTION_ID
   ```

2. **Configurar Credenciales:**
   Toma los valores del comando anterior y expórtalos en tu terminal:
   ```bash
   export AZURE_CLIENT_ID="tu-app-id"
   export AZURE_CLIENT_SECRET="tu-password"
   export AZURE_TENANT_ID="tu-tenant-id"
   ```

3. **Ejecutar Discovery:**
   ```bash
   bash scripts/discovery.sh
   ```
