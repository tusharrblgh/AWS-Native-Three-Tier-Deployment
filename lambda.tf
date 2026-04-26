resource "aws_lambda_function" "worker" {
  function_name    = "${local.name}-queue-worker"
  role             = aws_iam_role.lambda.arn
  runtime          = "nodejs20.x"
  handler          = "index.handler"
  filename         = "lambda.zip"
  source_code_hash = filebase64sha256("lambda.zip")
  timeout          = 30
}
resource "aws_lambda_event_source_mapping" "from_sqs" {
  event_source_arn = aws_sqs_queue.app_events.arn
  function_name    = aws_lambda_function.worker.arn
  batch_size       = 5
}
