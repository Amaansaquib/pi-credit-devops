# RDS Backup configuration (already included in rds.tf)
# Additional backup resources

# Lambda function for custom backups
resource "aws_lambda_function" "db_backup" {
  filename         = "db_backup.zip"
  function_name    = "${var.project_name}-db-backup"
  role            = aws_iam_role.lambda_backup_role.arn
  handler         = "index.handler"
  source_code_hash = data.archive_file.db_backup_zip.output_base64sha256
  runtime         = "python3.9"
  timeout         = 300

  environment {
    variables = {
      DB_INSTANCE_ID = aws_db_instance.main.id
      SNS_TOPIC_ARN  = aws_sns_topic.alerts.arn
    }
  }
}

# Zip file for Lambda function
data "archive_file" "db_backup_zip" {
  type        = "zip"
  output_path = "db_backup.zip"
  
  source {
    content = <<EOF
import boto3
import json
import os
from datetime import datetime

def handler(event, context):
    rds = boto3.client('rds')
    sns = boto3.client('sns')
    
    db_instance_id = os.environ['DB_INSTANCE_ID']
    sns_topic_arn = os.environ['SNS_TOPIC_ARN']
    
    try:
        # Create manual snapshot
        snapshot_id = f"{db_instance_id}-manual-{datetime.now().strftime('%Y%m%d%H%M%S')}"
        
        response = rds.create_db_snapshot(
            DBSnapshotIdentifier=snapshot_id,
            DBInstanceIdentifier=db_instance_id
        )
        
        message = f"Manual DB snapshot created: {snapshot_id}"
        print(message)
        
        # Send notification
        sns.publish(
            TopicArn=sns_topic_arn,
            Message=message,
            Subject="Database Backup Notification"
        )
        
        return {
            'statusCode': 200,
            'body': json.dumps(message)
        }
        
    except Exception as e:
        error_message = f"Database backup failed: {str(e)}"
        print(error_message)
        
        sns.publish(
            TopicArn=sns_topic_arn,
            Message=error_message,
            Subject="Database Backup Error"
        )
        
        return {
            'statusCode': 500,
            'body': json.dumps(error_message)
        }
EOF
    filename = "index.py"
  }
}

# EventBridge rule for scheduled backups
resource "aws_cloudwatch_event_rule" "backup_schedule" {
  name                = "${var.project_name}-backup-schedule"
  description         = "Trigger database backup"
  schedule_expression = "cron(0 2 * * ? *)" # Daily at 2 AM UTC
}

resource "aws_cloudwatch_event_target" "backup_target" {
  rule      = aws_cloudwatch_event_rule.backup_schedule.name
  target_id = "BackupTarget"
  arn       = aws_lambda_function.db_backup.arn
}

resource "aws_lambda_permission" "allow_eventbridge" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.db_backup.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.backup_schedule.arn
}

# IAM role for Lambda function
resource "aws_iam_role" "lambda_backup_role" {
  name = "${var.project_name}-lambda-backup-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "lambda_backup_policy" {
  name = "${var.project_name}-lambda-backup-policy"
  role = aws_iam_role.lambda_backup_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "rds:CreateDBSnapshot",
          "rds:DescribeDBInstances",
          "rds:DescribeDBSnapshots",
          "sns:Publish"
        ]
        Resource = "*"
      }
    ]
  })
}
