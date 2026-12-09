resource "aws_secretsmanager_secret" "main" {
  name                    = local.aws_secret_manager_name
  description             = "Dummy secret to test external secrets in AWS EKS"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "main" {
  secret_id                = aws_secretsmanager_secret.main.id
  secret_string_wo         = var.secrets_manager_value
  secret_string_wo_version = 1
}
