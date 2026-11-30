resource "local_file" "my_inventory" {
  filename = "inventory.ini"
  content = templatefile("inventory.ini.tftpl", {
    s3_bucket = "value"
	region = var.region
  })
}
