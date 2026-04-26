resource "aws_ecs_cluster" "main" { name = "${local.name}-cluster" }
resource "aws_cloudwatch_log_group" "ecs" { name = "/ecs/${local.name}"; retention_in_days = 14 }

resource "aws_ecs_task_definition" "app" {
  family                   = "${local.name}-app"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 512
  memory                   = 1024
  execution_role_arn       = aws_iam_role.ecs_task_execution.arn

  container_definitions = jsonencode([{ name = "web", image = var.container_image, essential = true, portMappings = [{ containerPort = var.container_port, hostPort = var.container_port }], logConfiguration = { logDriver = "awslogs", options = { awslogs-group = aws_cloudwatch_log_group.ecs.name, awslogs-region = var.aws_region, awslogs-stream-prefix = "web" } } }])
}

resource "aws_ecs_service" "app" {
  name            = "${local.name}-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.app.arn
  desired_count   = 2
  launch_type     = "FARGATE"

  network_configuration { subnets = aws_subnet.private[*].id; security_groups = [aws_security_group.ecs.id]; assign_public_ip = false }
  load_balancer { target_group_arn = aws_lb_target_group.app.arn; container_name = "web"; container_port = var.container_port }
  depends_on = [aws_lb_listener.http]
}

resource "aws_appautoscaling_target" "ecs" {
  max_capacity       = 4
  min_capacity       = 2
  resource_id        = "service/${aws_ecs_cluster.main.name}/${aws_ecs_service.app.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

resource "aws_appautoscaling_policy" "cpu" {
  name               = "${local.name}-cpu-autoscaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.ecs.resource_id
  scalable_dimension = aws_appautoscaling_target.ecs.scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs.service_namespace
  target_tracking_scaling_policy_configuration { target_value = 60; predefined_metric_specification { predefined_metric_type = "ECSServiceAverageCPUUtilization" } }
}
