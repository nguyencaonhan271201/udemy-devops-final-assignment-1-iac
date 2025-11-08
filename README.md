# Udemy DevOps Course – Final Assignment 1

This project implements a **full-stack application deployment** on AWS. The system demonstrates a scalable, secure, and modular architecture for running **frontend and backend services** with a **MongoDB database**. The infrastructure leverages **ECS**, **Application Load Balancer (ALB)**, **DocumentDB**, and **VPC networking**, with **security groups** enforcing controlled access between components. The design is modular to support independent management of **compute**, **database**, and **networking** layers, and is suitable for modern **CI/CD workflows**.

## Designs

### Network Design

<p align="center">
  <img src="./Network.jpg" alt="Network Design" width="80%">
</p>

### Security Groups Design

<p align="center">
  <img src="./Security Group.jpg" alt="Security Groups Design" width="80%">
</p>

### Resources Design

<p align="center">
  <img src="./Resource.jpg" alt="Resources Design" width="80%">
</p>

## Modules

- `/networking`: Configures the **VPC**, **subnets**, **route tables**, and **internet gateway** to provide secure network segmentation for all application components.
- `/security`: Defines **Security Groups** to control inbound and outbound traffic between **ECS services**, **DocumentDB**, and the **bastion host**.
- `/bastion`: Configures a **bastion host** for secure SSH access to the **DocumentDB database instance**.
- `/database`: Provisions an **Amazon DocumentDB** cluster to host the **MongoDB database** for the application.
- `/ecs_cluster`: Configures an **ECS cluster** to run **frontend** and **backend services** using **Docker containers**.
- `/load_balance`: Configures an **Application Load Balancer (ALB)** to distribute traffic across **ECS services** and enable high availability.
