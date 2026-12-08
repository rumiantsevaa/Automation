output "vpc_id" {
  value = module.perma_infra.vpc_id
}

output "public_subnet_ids" {
  value = module.perma_infra.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.perma_infra.private_subnet_ids
}

output "alb_dns_name" {
  value = module.perma_infra.alb_dns_name
}

# ---------------------------------------------------------------------------
# Per-app outputs. Add a matching block whenever you add a module in main.tf.
# ---------------------------------------------------------------------------

output "app1" {
  value = {
    instance_id = module.app1.instance_id
    public_ip   = module.app1.public_ip
    url         = module.app1.app_url
    s3_bucket   = module.app1.s3_bucket_name
  }
}

output "app2" {
  value = {
    instance_id = module.app2.instance_id
    public_ip   = module.app2.public_ip
    url         = module.app2.app_url
    s3_bucket   = module.app2.s3_bucket_name
  }
}

output "app3" {
  value = {
    instance_id = module.app3.instance_id
    public_ip   = module.app3.public_ip
    url         = module.app3.app_url
    s3_bucket   = module.app3.s3_bucket_name
  }
}

output "app4" {
  value = {
    instance_id = module.app4.instance_id
    public_ip   = module.app4.public_ip
    url         = module.app4.app_url
    s3_bucket   = module.app4.s3_bucket_name
  }
}

output "app5-dev" {
  value = {
    instance_id = module.app5-dev.instance_id
    public_ip   = module.app5-dev.public_ip
    url         = module.app5-dev.app_url
    s3_bucket   = module.app5-dev.s3_bucket_name
  }
}

output "app5" {
  value = {
    instance_id = module.app5.instance_id
    public_ip   = module.app5.public_ip
    url         = module.app5.app_url
    s3_bucket   = module.app5.s3_bucket_name
  }
}

output "app6" {
  value = {
    instance_id = module.app6.instance_id
    public_ip   = module.app6.public_ip
    url         = module.app6.app_url
    s3_bucket   = module.app6.s3_bucket_name
  }
}

output "app7" {
  value = {
    instance_id = module.app7.instance_id
    public_ip   = module.app7.public_ip
    url         = module.app7.app_url
    s3_bucket   = module.app7.s3_bucket_name
  }
}

output "app8" {
  value = {
    instance_id = module.app8.instance_id
    public_ip   = module.app8.public_ip
    url         = module.app8.app_url
    s3_bucket   = module.app8.s3_bucket_name
  }
}

output "app9" {
  value = {
    instance_id = module.app9.instance_id
    public_ip   = module.app9.public_ip
    url         = module.app9.app_url
    s3_bucket   = module.app9.s3_bucket_name
  }
}

output "app9-dev" {
  value = {
    instance_id = module.app9-dev.instance_id
    public_ip   = module.app9-dev.public_ip
    url         = module.app9-dev.app_url
    s3_bucket   = module.app9-dev.s3_bucket_name
  }
}

output "app10" {
  value = {
    instance_id = module.app10.instance_id
    public_ip   = module.app10.public_ip
    url         = module.app10.app_url
    s3_bucket   = module.app10.s3_bucket_name
  }
}

output "app11" {
  value = {
    instance_id = module.app11.instance_id
    public_ip   = module.app11.public_ip
    url         = module.app11.app_url
    s3_bucket   = module.app11.s3_bucket_name
  }
}

output "app12" {
  value = {
    instance_id = module.app12.instance_id
    public_ip   = module.app12.public_ip
    url         = module.app12.app_url
    s3_bucket   = module.app12.s3_bucket_name
  }
}

output "app13" {
  value = {
    instance_id = module.app13.instance_id
    public_ip   = module.app13.public_ip
    url         = module.app13.app_url
    s3_bucket   = module.app13.s3_bucket_name
  }
}

output "app13-dev" {
  value = {
    instance_id = module.app13-dev.instance_id
    public_ip   = module.app13-dev.public_ip
    url         = module.app13-dev.app_url
    s3_bucket   = module.app13-dev.s3_bucket_name
  }
}

output "app15-staging" {
  value = {
    instance_id = module.app15-staging.instance_id
    public_ip   = module.app15-staging.public_ip
    url         = module.app15-staging.app_url
    s3_bucket   = module.app15-staging.s3_bucket_name
  }
}

output "app16" {
  value = {
    instance_id = module.app16.instance_id
    public_ip   = module.app16.public_ip
    url         = module.app16.app_url
    s3_bucket   = module.app16.s3_bucket_name
  }
}

output "app17-dev" {
  value = {
    instance_id = module.app17-dev.instance_id
    public_ip   = module.app17-dev.public_ip
    url         = module.app17-dev.app_url
    s3_bucket   = module.app17-dev.s3_bucket_name
  }
}

output "app18" {
  value = {
    instance_id = module.app18.instance_id
    public_ip   = module.app18.public_ip
    url         = module.app18.app_url
    s3_bucket   = module.app18.s3_bucket_name
  }
}

output "app19" {
  value = {
    instance_id = module.app19.instance_id
    public_ip   = module.app19.public_ip
    url         = module.app19.app_url
    s3_bucket   = module.app19.s3_bucket_name
  }
}
