// Deploy an Azure Container Apps managed environment into an existing VNet/subnet
// The target subnet must be delegated to Microsoft.App/managedEnvironments (this template assumes that delegation exists).

@description('Location for the Container Apps environment')
param location string = resourceGroup().location

@description('Name for the Container Apps managed environment')
param environmentName string = 'containerapps-env'

@description('Virtual network name that contains the container apps subnet')
param vnetName string

@description('Subnet name to use for Container Apps (must be delegated to Microsoft.App/managedEnvironments)')
param containerAppsSubnetName string = 'containerAppsSubnet'

param identityId string

// Resolve the subnet resource id from the provided vNet name + subnet name
var containerAppsSubnetId = resourceId('Microsoft.Network/virtualNetworks/subnets', vnetName, containerAppsSubnetName)

resource containerAppsEnv 'Microsoft.App/managedEnvironments@2025-01-01' = {
  name: environmentName
  location: location
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    workloadProfiles: [
      {
        name: 'Consumption'
        workloadProfileType: 'Consumption'
      }
    ]

    infrastructureResourceGroup: 'containers-cae'

    vnetConfiguration: {
      infrastructureSubnetId: containerAppsSubnetId
      internal: true
    }
  }
}

output containerAppsEnvironmentId string = containerAppsEnv.id
output containerAppsEnvironmentName string = containerAppsEnv.name
output principalId string = containerAppsEnv.identity.principalId

module containerAppsPrivateDnsModule 'containerapps-private-dns.bicep' = {
  name: 'containerAppsPrivateDnsModule'
  params: {
    containerAppsDefaultDomain: containerAppsEnv.properties.defaultDomain
    containerAppsIpAddress: containerAppsEnv.properties.staticIp
    vnetResourceId: resourceId('Microsoft.Network/virtualNetworks', vnetName)
  }
}

param registryServer string

resource helloWorldApp 'Microsoft.App/containerApps@2023-05-01' = {
  name: 'aca-app-001'
  location: location

  identity: {
    type: 'UserAssigned, SystemAssigned'

    userAssignedIdentities: {
      '${identityId}': {}
    }
  }

  properties: {
    managedEnvironmentId: containerAppsEnv.id
    configuration: {
      ingress: {
        external: true
        targetPort: 80
      }

      registries: [
        {
          server: registryServer
          //identity: 'system'
          identity: identityId
        }
      ]
    }

    template: {
      containers: [
        {
          name: 'hello-world'
          image: 'mcr.microsoft.com/azuredocs/containerapps-helloworld:latest'
        }
      ]
      scale: {
        minReplicas: 1
        maxReplicas: 1
      }
    }
  }
}

resource helloWorldApiApp 'Microsoft.App/containerApps@2023-05-01' = {
  name: 'aca-api-001'
  location: location

  identity: {
    type: 'UserAssigned, SystemAssigned'

    userAssignedIdentities: {
      '${identityId}': {}
    }
  }

  properties: {
    managedEnvironmentId: containerAppsEnv.id
    configuration: {
      ingress: {
        external: true
        targetPort: 80
      }

      registries: [
        {
          server: registryServer
          //identity: 'system'
          identity: identityId
        }
      ]
    }

    template: {
      containers: [
        {
          name: 'hello-world'
          image: 'mcr.microsoft.com/azuredocs/containerapps-helloworld:latest'
        }
      ]
      scale: {
        minReplicas: 1
        maxReplicas: 1
      }
    }
  }
}
