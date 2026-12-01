terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

variable "subscription_id" {
  type = string
}

variable "sufijo" {
  type        = string
  description = "Solo minusculas y numeros, para que los nombres sean unicos"
}

variable "sql_password" {
  type      = string
  sensitive = true
}

variable "mi_ip" {
  type        = string
  description = "IP publica de mi computadora"
}

variable "location" {
  type    = string
  default = "eastus"
}

# East US rechazo el servidor SQL, por eso tiene su propia region
variable "sql_location" {
  type    = string
  default = "brazilsouth"
}

# Grupo de recursos
resource "azurerm_resource_group" "rg" {
  name     = "rg-ucb-formula1"
  location = var.location
}

# Storage account y contenedor RAW
resource "azurerm_storage_account" "storage" {
  name                            = "stf1${var.sufijo}"
  resource_group_name             = azurerm_resource_group.rg.name
  location                        = azurerm_resource_group.rg.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  account_kind                    = "StorageV2"
  is_hns_enabled                  = true
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
}

resource "azurerm_storage_container" "raw" {
  name                  = "raw"
  storage_account_name  = azurerm_storage_account.storage.name
  container_access_type = "private"
}

# Sube los CSV de la carpeta datos
resource "azurerm_storage_blob" "csv" {
  for_each = fileset("${path.module}/datos", "*.csv")

  name                   = each.value
  storage_account_name   = azurerm_storage_account.storage.name
  storage_container_name = azurerm_storage_container.raw.name
  type                   = "Block"
  source                 = "${path.module}/datos/${each.value}"
  content_md5            = filemd5("${path.module}/datos/${each.value}")
  content_type           = "text/csv"
}

# Servidor SQL y reglas de firewall
resource "azurerm_mssql_server" "sql" {
  name                         = "sql-f1-br-${var.sufijo}"
  resource_group_name          = azurerm_resource_group.rg.name
  location                     = var.sql_location
  version                      = "12.0"
  administrator_login          = "adminf1"
  administrator_login_password = var.sql_password
  minimum_tls_version          = "1.2"
}

resource "azurerm_mssql_firewall_rule" "servicios_azure" {
  name             = "AllowAzureServices"
  server_id        = azurerm_mssql_server.sql.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}

resource "azurerm_mssql_firewall_rule" "mi_equipo" {
  name             = "MiEquipo"
  server_id        = azurerm_mssql_server.sql.id
  start_ip_address = var.mi_ip
  end_ip_address   = var.mi_ip
}

# Base de datos con la oferta gratuita de Azure SQL (se crea con Azure CLI)
resource "terraform_data" "base_datos" {
  triggers_replace = [azurerm_mssql_server.sql.id]

  provisioner "local-exec" {
    command = join(" ", [
      "az sql db create",
      "--subscription ${var.subscription_id}",
      "--resource-group ${azurerm_resource_group.rg.name}",
      "--server ${azurerm_mssql_server.sql.name}",
      "--name dw_formula_1",
      "--edition GeneralPurpose",
      "--compute-model Serverless",
      "--family Gen5",
      "--capacity 2",
      "--min-capacity 0.5",
      "--auto-pause-delay 60",
      "--backup-storage-redundancy Local",
      "--use-free-limit true",
      "--free-limit-exhaustion-behavior AutoPause",
    ])
  }
}

# Esquemas y tablas (requiere sqlcmd instalado)
locals {
  sql_scripts = [
    "01_bronze.sql",
    "capa_gold_parte1.sql",
    "02_silver.sql",
  ]
}

resource "terraform_data" "esquemas" {
  triggers_replace = [terraform_data.base_datos.id]

  depends_on = [azurerm_mssql_firewall_rule.mi_equipo]

  provisioner "local-exec" {
    interpreter = ["PowerShell", "-NoProfile", "-NonInteractive", "-Command"]

    environment = {
      SQL_SERVER      = azurerm_mssql_server.sql.fully_qualified_domain_name
      SQL_USER        = azurerm_mssql_server.sql.administrator_login
      SQLCMDPASSWORD  = var.sql_password
      SQL_SCRIPT_DIR  = abspath("${path.module}/sql")
      SQL_SCRIPT_LIST = join(";", local.sql_scripts)
    }

    command = <<-POWERSHELL
      $ErrorActionPreference = "Stop"
      $args_sql = @("-S", $env:SQL_SERVER, "-d", "dw_formula_1", "-U", $env:SQL_USER, "-b", "-l", "60")

      foreach ($nombre in $env:SQL_SCRIPT_LIST.Split(";")) {
        $ruta = Join-Path $env:SQL_SCRIPT_DIR $nombre
        Write-Host "Ejecutando $nombre"
        & sqlcmd @args_sql -i $ruta
        if ($LASTEXITCODE -ne 0) { throw "Fallo el script $nombre" }
      }
    POWERSHELL
  }
}

# Data Factory
resource "azurerm_data_factory" "adf" {
  name                = "adf-f1-${var.sufijo}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
}

output "storage_account" {
  value = azurerm_storage_account.storage.name
}

output "servidor_sql" {
  value = azurerm_mssql_server.sql.fully_qualified_domain_name
}

output "data_factory" {
  value = azurerm_data_factory.adf.name
}
