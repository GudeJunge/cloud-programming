# Cloud Programming – Installationsanleitung

Serverlose Cloud-Architektur zur Hosten einer einfachen Showcase-Webseite mit einem Kontakformular auf AWS mit S3, CloudFront, WAF, API Gateway, Lambda und DynamoDB. Bereitstellung per Terraform.

## Voraussetzungen

- [Git](https://git-scm.com/)
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/install-cliv2.html)
- [Terraform CLI](https://developer.hashicorp.com/terraform/downloads)
- AWS-Konto
- Eigene Domain + DNS-Registrar Zugang (nur bei `use_custom_domain = true`)

## Variablen

| Variable | Typ | Default | Beschreibung |
|---|---|---|---|
| `aws_region` | `string` | `"eu-north-1"` | AWS-Region für regionengebundene Dienste |
| `project_name` | `string` | `"cloud-programming"` | Basis-Name für alle Ressourcen |
| `use_custom_domain` | `bool` | `false` | Aktiviert benutzerdefinierte Domain mit TLS-Zertifikat |
| `domain_name` | `string` | `""` | Benutzerdefinierte Domain (z.B. `npcs.chat`). Erforderlich wenn `use_custom_domain = true` |

## Bereitstellung

### 1. Repository klonen

```bash
cd <Arbeitsverzeichnis>
git clone https://github.com/GudeJunge/cloud-programming
```

### 2. AWS CLI authentifizieren

```bash
aws login
```

### 3. Terraform initialisieren

```bash
terraform init
```

### 4. Infrastruktur bereitstellen

#### Option A: Ohne Custom Domain (empfohlen zum Testen)

```bash
terraform apply
```

Die Webseite ist nach Abschluss über die CloudFront-Domain erreichbar (siehe Output `website_url`).

#### Option B: Mit Custom Domain und TLS-Zertifikat

```bash
terraform apply -var="use_custom_domain=true" -var="domain_name=example.com"
```

> **Hinweis**: Terraform pausiert beim Schritt `aws_acm_certificate_validation` und wartet auf die DNS-Validierung. Die CNAME-Werte für die Validierung werden automatisch im Terminal ausgegeben.

**Während Terraform wartet:**

1. **CNAME für TLS-Zertifikat** beim DNS-Registrar (z.B. Namecheap) anlegen:
   - **Host**: Der angezeigte `CNAME Name`
   - **Value**: Der angezeigte `CNAME Value`

2. Warten (wenige Minuten bis max. 1 Stunde). Terraform fährt automatisch fort.

3. **CNAME für CloudFront Domain** beim DNS-Registrar anlegen:
   - **Host**: `@`
   - **Value**: Die angezeigte `CloudFront Domain`
