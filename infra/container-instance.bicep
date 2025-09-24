@description('Container instance name')
param containerInstanceName string

@description('Container image to use')
param imageName string
param apiImageName string

@description('Resource ID of the virtual network')
param vnetId string

@description('Subnet name to deploy the container instance into')
param subnetName string

param identityId string

resource containerInstance 'Microsoft.ContainerInstance/containerGroups@2023-05-01' = {
  name: containerInstanceName
  location: resourceGroup().location

  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${identityId}': {}
    }
  }

  properties: {
    containers: [
      {
        name: 'app'
        properties: {
          image: imageName
          ports: [
            {
              port: 80
              protocol: 'TCP'
            }
          ]
          resources: {
            requests: {
              cpu: 1
              memoryInGB: 1
            }
          }
          environmentVariables: [
            {
              name: 'CONTAINER_RUNTIME'
              value: 'CONTAINER_INSTANCE'
            }
            {
              name: 'API_ENDPOINT'
              value: 'http://localhost:8000/api/index.php'
            }
          ]
        }
      }
      {
        name: 'api'
        properties: {
          image: apiImageName
          ports: [
            {
              port: 8000
              protocol: 'TCP'
            }
          ]
          resources: {
            requests: {
              cpu: 1
              memoryInGB: 1
            }
          }

        }
      }
    ]
    osType: 'Linux'
    imageRegistryCredentials: [
      {
        server: split(imageName, '/')[0]
        identity: identityId
      }
    ]
    subnetIds: [
      {
        id: '${vnetId}/subnets/${subnetName}'
      }
    ]
  }
}

output containerInstanceId string = containerInstance.id
