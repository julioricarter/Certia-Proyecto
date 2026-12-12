# ---------------------------------------------------------------------------
# Amazon S3: solo guarda los archivos de la web. Es privado y solo CloudFront
# puede leerlo mediante Origin Access Control (OAC).
# ---------------------------------------------------------------------------
data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "web" {
  #checkov:skip=CKV_AWS_18:Los accesos ya quedan en los registros del WAF; no se justifica otro bucket de logs.
  #checkov:skip=CKV_AWS_144:La web se regenera desde el repositorio; no necesita réplica en otra región.
  #checkov:skip=CKV2_AWS_62:Ningún proceso reacciona a eventos del bucket de la web.
  #checkov:skip=CKV_AWS_145:Usa SSE-S3 porque CloudFront con OAC necesitaría permisos adicionales sobre la llave KMS; los archivos de la web son públicos.
  bucket        = "${var.name_prefix}-web-${data.aws_caller_identity.current.account_id}"
  force_destroy = true
}

resource "aws_s3_bucket_ownership_controls" "web" {
  bucket = aws_s3_bucket.web.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "web" {
  bucket = aws_s3_bucket.web.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "web" {
  bucket = aws_s3_bucket.web.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "web" {
  bucket = aws_s3_bucket.web.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "web" {
  bucket = aws_s3_bucket.web.id

  rule {
    id     = "limpiar-versiones-antiguas"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days = 30
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  depends_on = [aws_s3_bucket_versioning.web]
}

data "aws_iam_policy_document" "web" {
  statement {
    sid       = "SoloCloudFrontPuedeLeer"
    effect    = "Allow"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.web.arn}/*"]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.main.arn]
    }
  }

  statement {
    sid     = "DenegarSinTLS"
    effect  = "Deny"
    actions = ["s3:*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    resources = [aws_s3_bucket.web.arn, "${aws_s3_bucket.web.arn}/*"]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "web" {
  bucket = aws_s3_bucket.web.id
  policy = data.aws_iam_policy_document.web.json

  depends_on = [aws_s3_bucket_public_access_block.web]
}

# --- Archivos de la web ------------------------------------------------------
locals {
  tipos_de_contenido = {
    html = "text/html; charset=utf-8"
    css  = "text/css"
    js   = "application/javascript"
    json = "application/json"
    png  = "image/png"
    jpg  = "image/jpeg"
    svg  = "image/svg+xml"
    ico  = "image/x-icon"
    txt  = "text/plain"
  }
}

resource "aws_s3_object" "web" {
  #checkov:skip=CKV_AWS_186:Los archivos de la web son públicos a través de CloudFront; se cifran con SSE-S3.
  for_each = fileset(var.web_source_dir, "**")

  bucket       = aws_s3_bucket.web.id
  key          = each.value
  source       = "${var.web_source_dir}/${each.value}"
  etag         = filemd5("${var.web_source_dir}/${each.value}")
  content_type = lookup(local.tipos_de_contenido, reverse(split(".", each.value))[0], "application/octet-stream")
}
