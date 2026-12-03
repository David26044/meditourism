terraform {
  backend "s3" {
    region       = "us-east-2"
    use_lockfile = true
  }
}
