variable "region" {
  description = "AWS region for resources deployment"
  type        = string
  default     = "ap-southeast-1"
}

variable "az" {
  description = "List of availabilty zones in the selected region"
  type        = list(string)
  default     = ["ap-southeast-1a"]
}
