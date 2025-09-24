# Hello PHP Docker app

This folder contains a minimal PHP "Hello, World!" application and a Dockerfile to build a container image using the official PHP + Apache image.

Build the image (from the repository root):

```bash
docker build -t demo-api:v1.0.0 .
```

and push to ACR for deployment
