variable "project_id" { type = string }
variable "region"     { type = string  default = "us-central1" }
variable "labels" {
  type = map(string)
  default = {
    owner       = "owner@example.com"
    cost_center = "CC-0001"
    environment = "dev"
    application = "izipay-finops-app"
  }
}
