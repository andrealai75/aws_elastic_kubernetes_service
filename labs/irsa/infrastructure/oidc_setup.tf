resource "aws_iam_openid_connect_provider" "main" {
  url = local.oidc_provider_url

  client_id_list = [
    "sts.amazonaws.com",
  ]
}
