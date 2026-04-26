output "alb_dns_name" { value = aws_lb.app.dns_name }
output "cloudfront_domain_name" { value = aws_cloudfront_distribution.cdn.domain_name }
output "api_gateway_url" { value = aws_apigatewayv2_api.http.api_endpoint }
output "rds_endpoint" { value = aws_db_instance.mysql.endpoint; sensitive = true }
output "cloudtrail_bucket" { value = aws_s3_bucket.cloudtrail.bucket }
output "sqs_queue_url" { value = aws_sqs_queue.app_events.url }
output "sns_topic_arn" { value = aws_sns_topic.alerts.arn }
