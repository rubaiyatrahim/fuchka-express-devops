variable "aws_region" {
  type        = string
  description = "AWS region for the Eid Rush EC2 server"
  default     = "ap-southeast-1"
}

variable "instance_type" {
  type        = string
  description = "Free-tier eligible EC2 instance type"
  default     = "t3.micro"
}

variable "owner" {
  type        = string
  description = "GitHub username for resource tagging"
  default     = "rubaiyatrahim"
}

variable "zabbix_server_host" {
  type        = string
  description = "Public IP or tunnel hostname of the Zabbix server for auto-registration"
  default     = "192.168.0.35"
}
