#output "cluster_name" {
#  value = module.eks.cluster_name
#}
#
#output "ecr_url" {
#  value = aws_ecr_repository.app_repo.repository_url
#}
#
#output "subnet_ids" {
#  description = "List of subnet IDs for EKS"
#  value       = [aws_subnet.public_subnet_a.id, aws_subnet.public_subnet_b.id]
#}
#
#output "vpc_id" {
#  description = "VPC ID"
#  value       = aws_vpc.eks_vpc.id
#}
#

output "cluster_name" {
  value = aws_eks_cluster.calc_world.name
}

output "subnet_ids" {
  value = [aws_subnet.public_a.id, aws_subnet.public_b.id]
}

output "vpc_id" {
  value = aws_vpc.eks_vpc.id
}

#output "jenkins_public_ip" {
#  value = aws_instance.jenkins.public_ip
#}

#output "jenkins_public_dns" {
#  value = aws_instance.jenkins.public_dns
#}
#
#output "jenkins_public_ip" {
#  description = "Public IP of Jenkins server"
#  value       = aws_instance.jenkins.public_ip
#}
#
#output "jenkins_url" {
#  description = "Jenkins Web UI URL"
#  value       = "http://${aws_instance.jenkins.public_ip}:8080"
#}