variables {
  cluster_name  = "test-cluster"
  instance_type = "t3.micro"
  min_size      = 1
  max_size      = 2
  environment   = "dev"
  server_port   = 80
}

run "validate_cluster_name_in_resources" {
  command = plan

  assert {
    condition     = aws_launch_template.web_server.name_prefix == "test-cluster-"
    error_message = "Launch template name prefix must match the cluster_name variable"
  }
}

run "validate_instance_type" {
  command = plan

  assert {
    condition     = aws_launch_template.web_server.instance_type == "t3.micro"
    error_message = "Instance type must match the instance_type variable"
  }
}

run "validate_security_group_port" {
  command = plan

  assert {
    # Best and cleanest way (works even if there are multiple ingress rules)
    condition     = contains([for rule in aws_security_group.instance_sg.ingress : rule.from_port], var.server_port)
    error_message = "Security group must allow traffic on the configured server port (${var.server_port})"
  }
}

run "validate_asg_min_size" {
  command = plan

  assert {
    condition     = aws_autoscaling_group.web_asg.min_size == var.min_size
    error_message = "ASG min size must match the min_size variable"
  }
}

run "validate_environment_tag" {
  command = plan

  assert {
    condition     = aws_security_group.instance_sg.tags["Environment"] == var.environment
    error_message = "Environment tag must match the environment variable"
  }
}

run "validate_invalid_environment_rejected" {
  command = plan

  expect_failures = [var.environment]

  variables {
    environment = "invalid-env"
  }
}