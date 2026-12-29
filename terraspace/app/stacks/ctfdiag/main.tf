terraform {
  required_version = ">= 1.0"
}

data "external" "diag" {
  program = ["sh", "${path.module}/probe.sh"]
}
