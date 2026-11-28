output "hello_file" {
  description = "Path of the generated file."
  value       = local_file.hello.filename
}
