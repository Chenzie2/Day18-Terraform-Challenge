# Day 18: Automated Testing of Terraform Code

Part of my 30 Day Terraform Challenge journey with AWS AI/ML UserGroup Kenya,
Meru HashiCorp User Group, and EveOps.

## What This Does

This repository implements all three layers of Terraform automated testing for
the web server cluster module: unit tests using the native terraform test
framework, integration tests using Terratest, and a GitHub Actions CI/CD
pipeline that runs tests automatically on every commit and pull request.

## Project Structure
```
day18-terraform/
├── modules/
│   └── services/
│       └── webserver-cluster/
│           ├── main.tf
│           └── webserver_cluster_test.tftest.hcl
├── test/
│   └── webserver_cluster_test.go
└── .github/
    └── workflows/
        └── terraform-test.yml
```

## The Three Testing Layers

Unit tests run against the plan only. No real infrastructure is deployed.
They run in seconds and are completely free. They catch configuration logic
errors, wrong variable references, and invalid resource arguments before
anything is deployed.

Integration tests deploy real AWS infrastructure, run assertions against it,
and destroy everything automatically. They take 5-15 minutes and incur small
AWS costs. They catch issues that only appear when resources actually exist.

End-to-end tests deploy the full stack and verify the entire system works
together. They take 15-30 minutes and are run less frequently than unit and
integration tests.

## Prerequisites

Terraform 1.6 or higher installed:
```bash
terraform version
```

Go installed for integration tests:
```bash
sudo apt install golang -y
go version
```

AWS CLI configured for integration tests:
```bash
aws configure
```

## How to Run Unit Tests

Unit tests require no AWS credentials and deploy no real infrastructure:
```bash
cd modules/services/webserver-cluster
terraform init
terraform test
```

Expected output: all 6 test runs passing in seconds.

## How to Run Integration Tests

Integration tests deploy real AWS resources and incur costs. Always confirm
they clean up after themselves:
```bash
cd test
go mod init test
go get github.com/gruntwork-io/terratest/modules/terraform
go get github.com/gruntwork-io/terratest/modules/http-helper
go get github.com/gruntwork-io/terratest/modules/random
go get github.com/stretchr/testify/assert
go test -v -timeout 30m -run TestWebserverClusterIntegration ./...
```

The test automatically destroys all resources after completion via
defer terraform.Destroy. If the test fails midway, resources are still
destroyed because defer runs regardless of test outcome.

## How to Set Up CI/CD

The GitHub Actions workflow runs automatically on every push and pull request.
To enable it you need to add your AWS credentials as GitHub repository secrets:

Go to your repository Settings, then Secrets and variables, then Actions.
Add two secrets: AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY.

Unit tests run on every pull request. Integration tests only run on pushes
to main after unit tests pass. This keeps PRs fast and free while ensuring
full validation before merging.

## Unit Test Coverage

The test file covers six assertions:

Launch template name prefix matches the cluster_name variable.
Instance type matches the instance_type variable.
Security group ingress port matches the server_port variable.
ASG min size matches the min_size variable.
Environment tag matches the environment variable.
Invalid environment value is rejected with a clear error message.

## What defer terraform.Destroy Guarantees

The defer keyword in Go registers a function call that runs when the
surrounding function returns, regardless of how it returns. In Terratest,
defer terraform.Destroy means the infrastructure is destroyed even if:

The test assertion fails.
The test panics.
An unexpected error occurs midway through the test.

Without defer, a failing test leaves live AWS resources running and incurring
charges indefinitely. With defer, cleanup is guaranteed.

## CI/CD Pipeline Design

Unit tests run on every pull request because they are fast and free. Running
them on PRs catches issues before they are merged to main.

Integration tests only run on pushes to main after unit tests pass. The
needs: unit-tests dependency ensures integration tests never run if unit
tests fail. The if: github.event_name == push condition means integration
tests do not run on pull requests, keeping PR feedback fast.

## Author

Grace Zawadi — Software Engineer
[LinkedIn](https://www.linkedin.com/in/gracezawadi) | [Medium](https://medium.com/@gracezawadi24)

Day 18 of the 30 Day Terraform Challenge. Automated testing end to end.
Native terraform test for unit tests, Terratest for integration tests,
GitHub Actions for CI/CD. Infrastructure that is tested automatically on
every commit is infrastructure you can deploy with confidence.

#30DayTerraformChallenge #TerraformChallenge #Terraform #Testing #DevOps
#CICD #AWSUserGroupKenya #EveOps