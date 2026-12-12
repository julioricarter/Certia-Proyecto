
resource "aws_wafv2_web_acl" "main" {
  name        = "${var.name_prefix}-cloudfront"
  description = "Protege la distribucion de CloudFront de ${var.name_prefix}."
  scope       = "CLOUDFRONT"

  default_action {
    allow {}
  }

  # Core rule set: incluye las reglas contra Cross-Site Scripting (XSS).
  rule {
    name     = "reglas-comunes"
    priority = 1

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${var.name_prefix}-reglas-comunes"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "inyeccion-sql"
    priority = 2

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesSQLiRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${var.name_prefix}-inyeccion-sql"
      sampled_requests_enabled   = true
    }
  }

  # Entradas maliciosas conocidas, entre ellas la vulnerabilidad Log4j.
  rule {
    name     = "entradas-maliciosas"
    priority = 3

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesKnownBadInputsRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${var.name_prefix}-entradas-maliciosas"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "limite-por-ip"
    priority = 4

    action {
      block {}
    }

    statement {
      rate_based_statement {
        limit                 = var.rate_limit_per_minute
        evaluation_window_sec = 60
        aggregate_key_type    = "IP"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${var.name_prefix}-limite-por-ip"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "${var.name_prefix}-waf"
    sampled_requests_enabled   = true
  }
}

# El nombre debe empezar con "aws-waf-logs-" para que WAF pueda escribir.
resource "aws_cloudwatch_log_group" "waf" {
  #checkov:skip=CKV_AWS_158:La llave KMS de la plataforma está en us-east-2; este grupo vive en us-east-1 y usa el cifrado por defecto de CloudWatch Logs.
  name              = "aws-waf-logs-${var.name_prefix}"
  retention_in_days = var.log_retention_days
}

resource "aws_wafv2_web_acl_logging_configuration" "main" {
  resource_arn            = aws_wafv2_web_acl.main.arn
  log_destination_configs = [aws_cloudwatch_log_group.waf.arn]

  # No se guardan los tokens de sesión en los registros.
  redacted_fields {
    single_header {
      name = "authorization"
    }
  }
}