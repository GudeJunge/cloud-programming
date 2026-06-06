output "cloudfront_domain" {
  description = "CloudFront Domain"
  value       = aws_cloudfront_distribution.website_cdn.domain_name
}

output "cloudfront_distribution_id" {
  description = "CloudFront Distribution ID"
  value       = aws_cloudfront_distribution.website_cdn.id
}

output "s3_bucket_name" {
  description = "S3 Bucket Name"
  value       = aws_s3_bucket.showcase_website.id
}

output "api_gateway_url" {
  description = "API Gateway Endpoint URL"
  value       = aws_apigatewayv2_api.contact_api.api_endpoint
}

# --- Custom Domain Outputs (nur wenn use_custom_domain = true) ---

output "acm_certificate_arn" {
  description = "ARN des ACM-Zertifikats"
  value       = var.use_custom_domain ? aws_acm_certificate.cert[0].arn : null
}

output "acm_validation_cname_name" {
  description = "CNAME-Name für die DNS-Validierung (beim DNS-Registrar als Host eintragen)"
  value       = var.use_custom_domain ? [for dvo in aws_acm_certificate.cert[0].domain_validation_options : trimsuffix(dvo.resource_record_name, ".${var.domain_name}.")] : []
}

output "acm_validation_cname_value" {
  description = "CNAME-Wert für die DNS-Validierung (beim DNS-Registrar eintragen)"
  value       = var.use_custom_domain ? [for dvo in aws_acm_certificate.cert[0].domain_validation_options : dvo.resource_record_value] : []
}

output "custom_domain" {
  description = "Die benutzerdefinierte Domain (falls konfiguriert)"
  value       = var.use_custom_domain ? var.domain_name : null
}

output "website_url" {
  description = "Die URL der Webseite"
  value       = var.use_custom_domain ? "https://${var.domain_name}" : "https://${aws_cloudfront_distribution.website_cdn.domain_name}"
}

output "hinweis" {
  description = "Hinweis zur Bereitstellungszeit"
  value       = "Es kann einige Minuten dauern, bis alle Dienste vollständig bereitgestellt und weltweit verfügbar sind."
}