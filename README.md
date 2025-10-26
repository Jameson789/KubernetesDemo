# 🧱 Kubernetes + Minikube Local Setup Guide

This repository contains a simple React app deployed on a local Kubernetes cluster using Minikube.  
It demonstrates how to build, containerize, and run a frontend web app inside a full Kubernetes environment — all from your own machine.

---

## Overview

### What is Kubernetes?

Kubernetes (often abbreviated *K8s*) is an open-source container orchestration platform.  
It automates deploying, scaling, and managing containerized applications.

At its core, Kubernetes is an API server that you interact with using commands (kubectl) or configuration files (.yaml).  
You describe your app’s desired state (for example, “I want one Deployment running this container”), and Kubernetes continuously works to make that true.

**Key concepts:**
- Pods: The smallest deployable unit — usually one container (like your app).
- Deployment: Ensures a specified number of Pods are always running.
- Service: Gives Pods a stable network identity and access point.
- Ingress: (optional) Handles external HTTP/S access and routing.
- API Server: The central hub that receives and stores all cluster state.

Everything in Kubernetes (including Pods, Deployments, and Services) is just data stored and managed through this API.

---

### What is Minikube?

Minikube is a tool that runs a lightweight Kubernetes cluster locally on your computer.  
It spins up a single-node cluster in a small virtual machine or container — perfect for learning, testing, and local development.

When you start Minikube:
- It launches a VM (or container) containing a full Kubernetes control plane.
- Inside that VM, the Kubernetes API server and other components run.
- You can interact with it using kubectl just like a real cluster.

When you stop Minikube, that VM (and its API server) are shut down, but your cluster data stays saved.

---

## Installation Steps

### 1. Install Docker
Docker is required because Minikube uses it to run your containers.

Mac installation:
- brew install --cask docker  
- open /Applications/Docker.app  

Verify Docker:  
- docker version

---

### 2. Install Minikube
Install via Homebrew on macOS (Apple Silicon or Intel):  
- brew install minikube  

Verify:  
- minikube version

---

### 3. Install kubectl
kubectl is the Kubernetes command-line tool for managing clusters.  

- brew install kubectl  
- kubectl version --client

---

### 4. Start Minikube
This creates and boots up your local Kubernetes cluster.  

- minikube start  

Check the status at any time:  
- minikube status

---

## Building and Deploying Your App

### 1. Point Docker to Minikube’s internal Docker daemon
This ensures images are built inside the Minikube VM, where Kubernetes can access them directly. If the docker info command returns: Docker Root Dir: /var/lib/docker, it's running correctly!

- eval $(minikube docker-env)  
- docker info | grep "Docker Root Dir"

---

### 2. Build your Docker image
From your project root:  
- docker build -t react-spa:v1 .

Your Dockerfile should handle building the React app and serving it via NGINX.

---

### 3. Apply your Kubernetes configuration
All manifests are stored in the k8s/ folder:

k8s/  
├── deployment.yaml  
├── service.yaml  

Apply them:  
- kubectl apply -f k8s/  

Watch pods start:  
- kubectl get pods -w

---

### 4. Access your app
Easiest method:  
- minikube service react-spa --url  

This command:  
- Finds the Service named react-spa  
- Forwards it to your local machine  
- Prints the URL where it’s available (and can open it automatically)

If using a LoadBalancer service:  
- minikube tunnel  

This creates a network tunnel that gives your service an external IP.

---

## Updating Your App

When you make changes to your code:

1. Rebuild the image (inside Minikube):  
   docker build -t react-spa:v2 .

2. Tell Kubernetes to use the new image:  
   kubectl set image deployment/react-spa web=react-spa:v2  

   or restart pods if reusing the same tag:  
   kubectl rollout restart deployment/react-spa

3. Verify rollout:  
   kubectl rollout status deployment/react-spa

4. Refresh the browser!

---

## Stopping and Cleaning Up

To stop Minikube (pauses the cluster):  
- minikube stop

To delete the entire cluster (remove all resources and the VM):  
- minikube delete

---

## Summary

| Command | Purpose |
|----------|----------|
| minikube start | Boots the local Kubernetes cluster |
| eval $(minikube docker-env) | Builds Docker images inside the Minikube VM |
| docker build -t <name>:<tag> . | Builds your image |
| kubectl apply -f k8s/ | Deploys app configuration to Kubernetes |
| minikube service <name> --url | Opens your app in a browser |
| kubectl get pods | Lists running pods |
| kubectl rollout restart deployment/<name> | Reloads deployment with updated image |
| minikube stop | Stops the cluster (API server halts) |
| minikube delete | Removes the cluster completely |

---

## Resources

- Kubernetes Documentation: https://kubernetes.io/docs/home/  
- Minikube Quickstart: https://minikube.sigs.k8s.io/docs/start/  
- kubectl Cheat Sheet: https://kubernetes.io/docs/reference/kubectl/cheatsheet/

---

Author: Jameson Farmer  
Last updated: October 2025
