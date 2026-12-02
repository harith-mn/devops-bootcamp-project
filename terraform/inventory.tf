resource "local_file" "my_inventory" {
  filename = "../ansible/inventory.ini"
  content = templatefile("${path.module}/inventory.ini.tftpl", {
    web_1_int_ip        = aws_instance.web_server.private_ip
    monitoring_1_int_ip = aws_instance.monitoring_server.private_ip
  })
}
