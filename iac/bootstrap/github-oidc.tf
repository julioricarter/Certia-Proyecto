# ---------------------------------------------------------------------------
# OIDC de GitHub Actions: un rol por ambiente, sin access keys
# ---------------------------------------------------------------------------
resource "aws_iam_openid_connect_provider" "github" {
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1", "1c58a3a8518e8759bf075b76b750d4f2df264fcd"]
}

# Cada rol solo lo puede asumir el workflow que corre en su Environment de GitHub.
# GitHub identifica el repositorio como dueño@id/repositorio@id.
data "aws_iam_policy_document" "github_trust" {
  for_each = toset(var.environments)

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.github_owner}@${var.github_owner_id}/${var.github_repo}@${var.github_repo_id}:environment:${each.key}"]
    }
  }
}

resource "aws_iam_role" "github_deploy" {
  for_each = toset(var.environments)

  name                 = "${var.project_name}-github-deploy-${each.key}"
  description          = "Rol que asume GitHub Actions para desplegar el ambiente ${each.key}."
  assume_role_policy   = data.aws_iam_policy_document.github_trust[each.key].json
  max_session_duration = 7200
}

# Permisos sobre los servicios de AWS, salvo IAM (PowerUserAccess no permite administrar IAM).
resource "aws_iam_role_policy_attachment" "github_deploy_power_user" {
  for_each = aws_iam_role.github_deploy

  role       = each.value.name
  policy_arn = "arn:aws:iam::aws:policy/PowerUserAccess"
}

# IAM limitado: cada ambiente solo administra los roles y políticas con su prefijo (certia-<env>-*).
data "aws_iam_policy_document" "github_deploy_iam" {
  for_each = toset(var.environments)

  statement {
    sid    = "AdministrarIamDelAmbiente"
    effect = "Allow"
    actions = [
      "iam:CreateRole",
      "iam:DeleteRole",
      "iam:GetRole",
      "iam:UpdateRole",
      "iam:UpdateAssumeRolePolicy",
      "iam:TagRole",
      "iam:UntagRole",
      "iam:ListRoleTags",
      "iam:PutRolePolicy",
      "iam:GetRolePolicy",
      "iam:DeleteRolePolicy",
      "iam:ListRolePolicies",
      "iam:AttachRolePolicy",
      "iam:DetachRolePolicy",
      "iam:ListAttachedRolePolicies",
      "iam:ListInstanceProfilesForRole",
      "iam:PassRole",
      "iam:CreatePolicy",
      "iam:DeletePolicy",
      "iam:GetPolicy",
      "iam:GetPolicyVersion",
      "iam:ListPolicyVersions",
      "iam:CreatePolicyVersion",
      "iam:DeletePolicyVersion",
      "iam:TagPolicy",
      "iam:UntagPolicy",
    ]
    resources = [
      "arn:aws:iam::${var.aws_account_id}:role/${var.project_name}-${each.key}-*",
      "arn:aws:iam::${var.aws_account_id}:policy/${var.project_name}-${each.key}-*",
    ]
  }
}

resource "aws_iam_role_policy" "github_deploy_iam" {
  for_each = aws_iam_role.github_deploy

  name   = "${var.project_name}-iam-${each.key}"
  role   = each.value.id
  policy = data.aws_iam_policy_document.github_deploy_iam[each.key].json
}