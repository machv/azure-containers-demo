# Container App Deployment Instructions

## Deploy demo infra

```bash
az group create -n containers -l swedencentral
az deployment group create --resource-group containers --template-file ./infra/main.bicep --parameters ./infra/main.bicepparam --debug
```

## Deploy the Container App

```bash
az containerapp update --resource-group containers --name aca-app-001 --file ./deployment/container-app-app.yaml
az containerapp create --resource-group containers --name aca-app-001 --yaml ./deployment/container-app-app.yaml

az containerapp update --resource-group containers --name aca-api-001 --file ./deployment/container-app-api.yaml
az containerapp create --resource-group containers --name aca-api-001 --yaml ./deployment/container-app-api.yaml
```

## Deploy NGINX to AKS

1. Get AKS credentials:

``` bash
az aks get-credentials --resource-group containers --name aks-containers-001
```

2. Deploy NGINX using kubectl:

```bash
kubectl apply -f ./deployment/aks.yaml
```

3. Get the external IP of the NGINX service:

```bash
kubectl get service nginx-service
```
