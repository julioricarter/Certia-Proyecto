# ---------------------------------------------------------------------------
# Amazon SES: correo remitente de los comprobantes de pago y resúmenes.
# Al crearlo, AWS envía un correo con un enlace de verificación.
# ---------------------------------------------------------------------------
resource "aws_sesv2_email_identity" "remitente" {
  email_identity = var.sender_email
}
