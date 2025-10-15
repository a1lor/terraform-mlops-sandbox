output "http_ip" {
  value = aws_instance.http.public_ip
}

output "script_ip" {
  value = aws_instance.script.public_ip
}

output "data_ip" {
  value = aws_instance.data.public_ip
}
