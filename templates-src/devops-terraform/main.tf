# Provider-free starter: replace with your cloud provider resources.
resource "local_file" "hello" {
  filename = "${path.module}/hello.txt"
  content  = "Hello from ${var.project_name}\n"
}
