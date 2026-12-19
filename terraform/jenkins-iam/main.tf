
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

resource "aws_iam_user" "jenkins_deploy" {
  name = "jenkins-deploy-user"
}

resource "aws_iam_user_policy" "jenkins_ssm_policy" {
  name = "jenkins-ec2-ssm-deployment"
  user = aws_iam_user.jenkins_deploy.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ssm:SendCommand"
        ]
        Resource = [
          "arn:aws:ec2:ap-south-1:533267248880:instance/i-0d63cd05f8b6fbc7c",
          "arn:aws:ssm:ap-south-1::document/AWS-RunShellScript"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "ssm:GetCommandInvocation",
          "ssm:ListCommandInvocations",
          "ssm:ListCommands",
          "ssm:DescribeInstanceInformation"
        ]
        Resource = "*"
      }
    ]
  })
}

output "jenkins_iam_username" {
  value = aws_iam_user.jenkins_deploy.name
}
