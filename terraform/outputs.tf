output "ml_demo_public_ip" {
  value       = aws_instance.ml_cpu.public_ip
  description = "Public IP of the CPU ML instance (wait ~2 min after apply for user-data)."
}

output "health_url" {
  value       = "http://${aws_instance.ml_cpu.public_ip}:8000/health"
  description = "Liveness check for the ML API"
}

output "predict_example" {
  value       = "curl -s -X POST http://${aws_instance.ml_cpu.public_ip}:8000/predict -H \"Content-Type: application/json\" -d \"{\\\"features\\\":[5.1,3.5,1.4,0.2]}\""
  description = "Sample curl for Iris prediction (setosa-like features)"
}

output "ssm_hint" {
  value       = "aws ssm start-session --target ${aws_instance.ml_cpu.id} --region ${var.aws_region}"
  description = "Optional: shell on the instance without SSH key (SSM agent + role attached)"
}
