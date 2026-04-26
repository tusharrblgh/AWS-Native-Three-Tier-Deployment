resource "aws_sqs_queue" "app_events" { name = "${local.name}-events-queue" }
resource "aws_sns_topic" "alerts" { name = "${local.name}-alerts" }
