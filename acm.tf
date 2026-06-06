# Validierung: Wenn use_custom_domain = true, muss domain_name gesetzt sein
check "custom_domain_requires_domain_name" {
  assert {
    condition     = var.use_custom_domain == false || var.domain_name != ""
    error_message = "Wenn use_custom_domain = true, muss domain_name gesetzt sein."
  }
}

# ACM-Zertifikat muss in us-east-1 sein (Voraussetzung für CloudFront)
resource "aws_acm_certificate" "cert" {
  count    = var.use_custom_domain ? 1 : 0
  provider = aws.us_east_1

  domain_name       = var.domain_name
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Project = var.project_name
  }
}

# Terraform wartet hier, bis die DNS-Validierung abgeschlossen ist.
# Der Nutzer muss den CNAME-Eintrag manuell beim DNS-Registrar eintragen.
# Die nötigen CNAME-Werte werden automatisch im Terminal ausgegeben (siehe unten).
resource "aws_acm_certificate_validation" "cert_validation" {
  count    = var.use_custom_domain ? 1 : 0
  provider = aws.us_east_1

  certificate_arn         = aws_acm_certificate.cert[0].arn
  validation_record_fqdns = [for dvo in aws_acm_certificate.cert[0].domain_validation_options : dvo.resource_record_name]
}

# Gibt die DNS-Validierungsdaten direkt im Terminal aus, sobald das Zertifikat
# erstellt wurde. So muss kein zweites Terminal geöffnet werden.
resource "terraform_data" "print_validation_records" {
  count = var.use_custom_domain ? 1 : 0

  triggers_replace = [aws_acm_certificate.cert[0].arn]

  provisioner "local-exec" {
    command = "echo ============================================= && echo DNS-Validierung erforderlich! && echo Bitte folgenden CNAME-Eintrag beim DNS-Registrar anlegen: && echo CNAME Name:  ${trimsuffix(tolist(aws_acm_certificate.cert[0].domain_validation_options)[0].resource_record_name, ".${var.domain_name}.")} && echo CNAME Value: ${tolist(aws_acm_certificate.cert[0].domain_validation_options)[0].resource_record_value} && echo Terraform wartet automatisch auf die Validierung... && echo ============================================="
  }
}
