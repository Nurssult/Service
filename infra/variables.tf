variable "image" {
  description = "The Docker image of my M3 service."
  type        = string
  default     = "ghcr.io/nurssult/service:ea83bded87059ba0be1081b3951c02149c5eae41"
}

variable "internal_port" {
  description = "The port my service listens on inside the container - the contract's PORT"
  type        = number
  default     = 8080
}

variable "host_port" {
  description = "The port on my laptop: http://localhost:<host_port>/healthz"
  type        = number
  default     = 8080
}

variable "restart_policy" {
  description = "What Docker does when my service exits: no, on-failure, always or unless-stopped"
  type        = string
  default     = "no"
}
