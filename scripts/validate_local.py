#!/usr/bin/env python3
"""
Validación local del proyecto SentinelOps para Windows
No requiere conexión a Azure
"""

import os
import sys
import yaml
import json
import re
from pathlib import Path

def check_python_version():
    """Verificar versión de Python"""
    version = sys.version_info
    print(f"✅ Python {version.major}.{version.minor}.{version.micro}")
    return version.major >= 3

def check_project_structure():
    """Verificar estructura básica del proyecto"""
    required_dirs = ["config", "infra", "scripts", "docs"]
    required_files = [
        "config/vector.yaml",
        "README.md",
        ".env.example"
    ]
    
    print("\n📁 Verificando estructura del proyecto:")
    
    all_ok = True
    for dir_name in required_dirs:
        if os.path.isdir(dir_name):
            print(f"  ✅ Directorio {dir_name}/ encontrado")
        else:
            print(f"  ❌ Directorio {dir_name}/ NO encontrado")
            all_ok = False
    
    for file_name in required_files:
        if os.path.isfile(file_name):
            print(f"  ✅ Archivo {file_name} encontrado")
        else:
            print(f"  ❌ Archivo {file_name} NO encontrado")
            all_ok = False
    
    return all_ok

def validate_vector_yaml():
    """Validar sintaxis YAML del archivo Vector"""
    print("\n🔧 Validando configuración Vector YAML:")
    
    try:
        with open("config/vector.yaml", "r", encoding="utf-8") as f:
            content = f.read()
        
        # Verificar que el archivo no esté vacío
        if len(content.strip()) == 0:
            print("  ❌ Archivo Vector YAML está vacío")
            return False
        
        # Verificar expresión regular corregida
        regex_pattern = r"parse_regex\(\.message, r'^\[(?P<timestamp>[^\]]+)\]\s+(?P<level>\w+)\s+--\s+:\s+(?P<msg>.*)'\)"
        if re.search(regex_pattern, content):
            print("  ✅ Expresión regular corregida encontrada")
        else:
            print("  ⚠️  Expresión regular no encontrada (puede estar en formato diferente)")
        
        # Intentar parsear YAML
        try:
            data = yaml.safe_load(content)
            print("  ✅ Sintaxis YAML válida")
            return True
        except yaml.YAMLError as e:
            print(f"  ❌ Error en sintaxis YAML: {e}")
            return False
            
    except FileNotFoundError:
        print("  ❌ Archivo config/vector.yaml no encontrado")
        return False
    except Exception as e:
        print(f"  ❌ Error leyendo archivo: {e}")
        return False

def check_env_files():
    """Verificar archivos de entorno (.env opcional si existe .env.example)"""
    print("\n🔐 Verificando archivos de entorno:")
    
    all_ok = True
    
    if os.path.isfile(".env.example"):
        with open(".env.example", "r", encoding="utf-8") as f:
            ex = f.read()
        if len(ex.strip()) > 0:
            print("  ✅ .env.example tiene contenido")
        else:
            print("  ⚠️  .env.example está vacío")
            all_ok = False
    else:
        print("  ❌ .env.example no encontrado")
        all_ok = False
    
    if os.path.isfile(".env"):
        with open(".env", "r", encoding="utf-8") as f:
            content = f.read()
        if len(content.strip()) > 0:
            print("  ✅ .env tiene contenido")
            important_vars = ["AZURE_SUBSCRIPTION_ID", "EVENTHUB_CONNECTION_STRING"]
            for var in important_vars:
                if var in content:
                    print(f"    ✅ Variable {var} encontrada")
                else:
                    print(f"    ⚠️  Variable {var} no encontrada")
        else:
            print("  ⚠️  .env está vacío")
            all_ok = False
    else:
        print("  ⚠️  .env no encontrado (opcional: copiar desde .env.example)")
    
    return all_ok

def check_terraform_files():
    """Verificar archivos Terraform básicos"""
    print("\n🏗️ Verificando archivos Terraform:")
    
    tf_files = [
        "infra/environments/prod/main.tf",
        "infra/environments/prod/backend.tf",
        "infra/environments/prod/backend.hcl.example",
        "infra/environments/prod/versions.tf",
        "infra/environments/prod/key_vault_vm_access.tf"
    ]
    
    all_ok = True
    for tf_file in tf_files:
        if os.path.isfile(tf_file):
            with open(tf_file, "r", encoding="utf-8") as f:
                content = f.read()
            
            if len(content.strip()) > 0:
                print(f"  ✅ {tf_file} tiene contenido")
            else:
                print(f"  ⚠️  {tf_file} está vacío")
                all_ok = False
        else:
            print(f"  ❌ {tf_file} no encontrado")
            all_ok = False
    
    return all_ok

def check_documentation():
    """Verificar documentación importante"""
    # Lista de archivos de documentación a verificar
    doc_files = [
        "docs/OPERATIONS_RUNBOOK.md",
        "README.md"
    ]
    
    all_ok = True
    for doc in doc_files:
        if os.path.isfile(doc):
            file_size = os.path.getsize(doc)
            if file_size > 1000:  # Más de 1KB
                print(f"  ✅ {doc} ({file_size} bytes)")
            else:
                print(f"  ⚠️  {doc} muy pequeño ({file_size} bytes)")
                all_ok = False
        else:
            print(f"  ❌ {doc} no encontrado")
            all_ok = False
    
    return all_ok

def check_scripts():
    """Verificar scripts importantes"""
    print("\n⚡ Verificando scripts:")
    
    scripts = [
        "scripts/validate_sentinelops.sh",
        "scripts/test_corrections.sh",
        "scripts/test_vector_config.sh",
        "scripts/audit_summary.sh"
    ]
    
    all_ok = True
    for script in scripts:
        if os.path.isfile(script):
            file_size = os.path.getsize(script)
            print(f"  ✅ {script} ({file_size} bytes)")
        else:
            print(f"  ❌ {script} no encontrado")
            all_ok = False
    
    return all_ok

def main():
    """Función principal"""
    print("=" * 60)
    print("🛡️ VALIDACIÓN LOCAL - SentinelOps Project")
    print("=" * 60)
    print("Este script valida la estructura y configuración local")
    print("sin requerir conexión a Azure.")
    print("=" * 60)
    
    # Cambiar al directorio del proyecto si es necesario
    project_root = Path(__file__).parent.parent
    os.chdir(project_root)
    print(f"📂 Directorio: {os.getcwd()}")
    
    # Ejecutar verificaciones
    checks = [
        ("Python Version", check_python_version),
        ("Project Structure", check_project_structure),
        ("Vector YAML", validate_vector_yaml),
        ("Environment Files", check_env_files),
        ("Terraform Files", check_terraform_files),
        ("Documentation", check_documentation),
        ("Scripts", check_scripts)
    ]
    
    results = []
    for check_name, check_func in checks:
        print(f"\n{'='*40}")
        print(f"🔍 {check_name}")
        print(f"{'='*40}")
        try:
            result = check_func()
            results.append((check_name, result))
        except Exception as e:
            print(f"  ❌ Error en verificación: {e}")
            results.append((check_name, False))
    
    # Resumen
    print("\n" + "=" * 60)
    print("📋 RESUMEN DE VALIDACIÓN")
    print("=" * 60)
    
    passed = sum(1 for _, result in results if result)
    total = len(results)
    
    for check_name, result in results:
        status = "✅ PASÓ" if result else "❌ FALLÓ"
        print(f"{status}: {check_name}")
    
    print(f"\n🎯 Resultado: {passed}/{total} verificaciones pasaron")
    
    if passed == total:
        print("\n✨ ¡Validación local completada exitosamente!")
        print("El proyecto está listo para configuración con Azure.")
    else:
        print(f"\n⚠️  {total - passed} verificaciones fallaron.")
        print("Revisa los mensajes de error arriba.")
    
    return 0 if passed == total else 1

if __name__ == "__main__":
    sys.exit(main())