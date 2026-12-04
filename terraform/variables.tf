# variable "region" {
#   description = "Cloud region for resources"
#   type        = string
#   default     = "ap-southeast-1"
# }

# variable "az" {
#   description = "List of availabilty zones in the selected region"
#   type        = list(string)
#   default     = ["ap-southeast-1a"]
# }

variable "s3" {
  description = "S3 bucket name"
  type = string
  default = "devops-bootcamp-terraform-harith-mn"
}
