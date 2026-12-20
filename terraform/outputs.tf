output "instance_id" {
  value       = aws_instance.eid_rush.id
  description = "EC2 Instance ID for the Eid Rush server"
}

output "public_ip" {
  value       = aws_instance.eid_rush.public_ip
  description = "Public IP of the Eid Rush EC2 instance"
}

output "security_group_id" {
  value       = aws_security_group.eid_rush_sg.id
  description = "Security Group ID attached to the Eid Rush server"
}
