terraform {
  # Cloudflare R2
  backend "s3" {
    bucket       = "magi-agent"
    key          = "melchor/terraform.tfstate"
    endpoints    = { s3 = "https://495c14a5d325195d6ae467a3e6dcfc01.r2.cloudflarestorage.com" }
    region       = "auto"
    use_lockfile = true

    use_path_style              = true
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
  }
}
